using System.Net.Http.Json;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Ai;
using DevPath.Application.Common.Exceptions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DevPath.Infrastructure.Ai;

public sealed class AnthropicClient(HttpClient http, IOptions<AnthropicOptions> options, ILogger<AnthropicClient> log) : IAiClient
{
    /// <summary>
    /// Các mô hình Claude 5 tự suy nghĩ trước khi trả lời và phần đó tính vào max_tokens. Không chừa chỗ thì câu trả lời bị cắt hoặc rỗng.
    /// Độ dài câu trả lời do lời dặn trong prompt quyết định, trần này chỉ để chặn trường hợp bất thường.
    /// </summary>
    private const int ThinkingRoom = 4096;
    private const string Refused = "Trợ lý từ chối trả lời nội dung này. Hãy thử hỏi cách khác.";

    private readonly AnthropicOptions _options = options.Value;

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

        try
        {
            using var doc = JsonDocument.Parse(text);
            if (doc.RootElement.TryGetProperty("stop_reason", out var stop) && stop.GetString() == "refusal") throw new UpstreamException(Refused);
            var answer = new StringBuilder();
            foreach (var block in doc.RootElement.GetProperty("content").EnumerateArray())
                if (block.TryGetProperty("type", out var type) && type.GetString() == "text") answer.Append(block.GetProperty("text").GetString());
            return answer.ToString().Trim();
        }
        catch (Exception e) when (e is JsonException or KeyNotFoundException or InvalidOperationException)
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
                if (ReadEvent(data) is { Length: > 0 } text) yield return text;
        }
    }

    /// <summary>Phần chữ trong một sự kiện; null với các sự kiện khác (ping, phần suy nghĩ, bắt đầu, kết thúc).</summary>
    private string? ReadEvent(string data)
    {
        using var doc = JsonDocument.Parse(data);
        var root = doc.RootElement;
        switch (root.TryGetProperty("type", out var type) ? type.GetString() : null)
        {
            case "content_block_delta" when root.TryGetProperty("delta", out var delta) && delta.TryGetProperty("type", out var kind) && kind.GetString() == "text_delta":
                return delta.GetProperty("text").GetString();
            case "message_delta" when root.TryGetProperty("delta", out var delta) && delta.TryGetProperty("stop_reason", out var stop):
                if (stop.GetString() == "refusal") throw new UpstreamException(Refused);
                return stop.GetString() == "max_tokens" ? "…" : null;
            case "error":
                log.LogWarning("Anthropic báo lỗi giữa chừng: {Body}", data.Length > 300 ? data[..300] : data);
                throw new UpstreamException("Câu trả lời bị ngắt giữa chừng. Hãy thử lại.");
            default: return null;
        }
    }

    private async Task<HttpResponseMessage> SendAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, bool stream, CancellationToken cancellationToken)
    {
        if (!Enabled) throw new UnavailableException("Trợ lý chưa được bật. Đặt khóa API ở server (biến môi trường Gemini__ApiKey hoặc Anthropic__ApiKey).");
        using var request = new HttpRequestMessage(HttpMethod.Post, $"{_options.BaseUrl.TrimEnd('/')}/v1/messages")
        {
            Content = JsonContent.Create(new
            {
                model = _options.Model,
                max_tokens = maxTokens + ThinkingRoom,
                system,
                stream,
                messages = turns.Select(t => new { role = t.FromUser ? "user" : "assistant", content = t.Text }),
            }),
        };
        request.Headers.Add("x-api-key", _options.ApiKey);
        request.Headers.Add("anthropic-version", "2023-06-01");
        var response = await http.SendAsync(request, stream ? HttpCompletionOption.ResponseHeadersRead : HttpCompletionOption.ResponseContentRead, cancellationToken);
        if (response.IsSuccessStatusCode) return response;
        using (response)
        {
            // Không ghi nội dung yêu cầu (chứa bài làm của người học), chỉ ghi mã lỗi
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            log.LogWarning("Anthropic trả về {Status}: {Body}", (int)response.StatusCode, body.Length > 300 ? body[..300] : body);
            throw new UpstreamException((int)response.StatusCode is 429 or 529
                ? "Trợ lý đang quá tải. Hãy thử lại sau ít phút."
                : "Trợ lý chưa trả lời được. Hãy thử lại sau.");
        }
    }

    private UpstreamException Unreachable(Exception e)
    {
        log.LogWarning(e, "Không gọi được Anthropic");
        return new UpstreamException("Không kết nối được tới trợ lý. Hãy thử lại sau.");
    }
}
