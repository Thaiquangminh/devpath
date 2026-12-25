using System.Net.Http.Json;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Common.Exceptions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DevPath.Infrastructure.Ai;

/// <summary>Gọi Gemini qua REST, trả về cùng kiểu với AnthropicClient để các dịch vụ AI không cần biết dùng mô hình nào.</summary>
public sealed class GeminiClient(HttpClient http, IOptions<GeminiOptions> options, ILogger<GeminiClient> log) : IAiClient
{
    private readonly GeminiOptions _options = options.Value;

    public bool Enabled => _options.ApiKey.Length > 0;
    public string Model => _options.Model;

    public async Task<string> CompleteAsync(string system, string user, int maxTokens, CancellationToken cancellationToken)
    {
        string text;
        try
        {
            using var response = await SendAsync(system, [new AiTurn(true, user)], maxTokens, false, cancellationToken);
            text = await response.Content.ReadAsStringAsync(cancellationToken);
        }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException && !cancellationToken.IsCancellationRequested)
        {
            throw Unreachable(e);
        }
        try { return ReadText(text, true).Trim(); }
        catch (Exception e) when (e is JsonException or KeyNotFoundException or InvalidOperationException or IndexOutOfRangeException)
        {
            throw new UpstreamException("Trợ lý trả về dữ liệu không đọc được.");
        }
    }

    public async IAsyncEnumerable<string> StreamAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, [EnumeratorCancellation] CancellationToken cancellationToken)
    {
        HttpResponseMessage response;
        try { response = await SendAsync(system, turns, maxTokens, true, cancellationToken); }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException && !cancellationToken.IsCancellationRequested) { throw Unreachable(e); }
        using (response)
        {
            await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
            await foreach (var data in ServerSentEvents.ReadAsync(stream, cancellationToken))
                if (ReadText(data, false) is { Length: > 0 } text) yield return text;
        }
    }

    /// <summary>Phần chữ của một gói trả lời, bỏ phần suy nghĩ. Khi nhận từng đoạn, gói cuối thường chỉ có lý do dừng, không có chữ.</summary>
    /// <param name="required">Thiếu nội dung thì ném lỗi thay vì trả rỗng.</param>
    private static string ReadText(string json, bool required)
    {
        using var doc = JsonDocument.Parse(json);
        JsonElement parts;
        if (required) parts = doc.RootElement.GetProperty("candidates")[0].GetProperty("content").GetProperty("parts");
        else if (!doc.RootElement.TryGetProperty("candidates", out var list) || list.GetArrayLength() == 0
            || !list[0].TryGetProperty("content", out var content) || !content.TryGetProperty("parts", out parts)) return "";
        var answer = new StringBuilder();
        foreach (var part in parts.EnumerateArray())
            if (part.TryGetProperty("text", out var t) && !(part.TryGetProperty("thought", out var thought) && thought.ValueKind == JsonValueKind.True)) answer.Append(t.GetString());
        return answer.ToString();
    }

    private async Task<HttpResponseMessage> SendAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, bool stream, CancellationToken cancellationToken)
    {
        if (!Enabled) throw new UnavailableException("Trợ lý chưa được bật. Đặt khóa API ở server (biến môi trường Gemini__ApiKey hoặc Anthropic__ApiKey).");
        var method = stream ? "streamGenerateContent?alt=sse" : "generateContent";
        using var request = new HttpRequestMessage(HttpMethod.Post, $"{_options.BaseUrl.TrimEnd('/')}/v1beta/models/{_options.Model}:{method}")
        {
            Content = JsonContent.Create(new
            {
                systemInstruction = new { parts = new[] { new { text = system } } },
                contents = turns.Select(t => new { role = t.FromUser ? "user" : "model", parts = new[] { new { text = t.Text } } }),
                // Chừa thêm chỗ cho token "suy nghĩ" của mô hình, nếu không câu trả lời có thể bị cắt
                generationConfig = new { maxOutputTokens = maxTokens + 1024 },
            }),
        };
        request.Headers.Add("x-goog-api-key", _options.ApiKey);
        var response = await http.SendAsync(request, stream ? HttpCompletionOption.ResponseHeadersRead : HttpCompletionOption.ResponseContentRead, cancellationToken);
        if (response.IsSuccessStatusCode) return response;
        using (response)
        {
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            var code = (int)response.StatusCode;
            log.LogWarning("Gemini trả về {Status}: {Body}", code, body.Length > 300 ? body[..300] : body);
            throw new UpstreamException(code switch
            {
                429 => "Trợ lý đang quá tải hoặc hết lượt miễn phí. Hãy thử lại sau ít phút.",
                400 or 401 or 403 => $"Gemini từ chối yêu cầu (mã {code}). Kiểm tra khóa Gemini__ApiKey còn hiệu lực và đã bật Gemini API.",
                404 => $"Gemini không có mô hình \"{_options.Model}\". Đặt Gemini__Model là gemini-3.5-flash-lite hoặc gemini-3.8-flash.",
                _ => $"Gemini chưa trả lời được (mã {code}). Hãy thử lại sau.",
            });
        }
    }

    private UpstreamException Unreachable(Exception e)
    {
        log.LogWarning(e, "Không gọi được Gemini");
        return new UpstreamException("Không kết nối được tới trợ lý. Hãy thử lại sau.");
    }
}
