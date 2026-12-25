using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using DevPath.Api.Exceptions;
using Microsoft.Extensions.Options;

namespace DevPath.Api.Application.Ai;

/// <summary>Gọi Gemini qua REST, trả về cùng kiểu với AnthropicClient để các dịch vụ AI không cần biết dùng mô hình nào.</summary>
public sealed class GeminiClient(HttpClient http, IOptions<GeminiOptions> options, ILogger<GeminiClient> log) : IAnthropicClient
{
    private readonly GeminiOptions _options = options.Value;

    public bool Enabled => _options.ApiKey.Length > 0;
    public string Model => _options.Model;

    public async Task<string> CompleteAsync(string system, string user, int maxTokens, CancellationToken cancellationToken)
    {
        if (!Enabled) throw new UnavailableException("Trợ lý chưa được bật. Đặt khóa API ở server (biến môi trường Gemini__ApiKey hoặc Anthropic__ApiKey).");
        using var request = new HttpRequestMessage(HttpMethod.Post, $"{_options.BaseUrl.TrimEnd('/')}/v1beta/models/{_options.Model}:generateContent")
        {
            Content = JsonContent.Create(new
            {
                systemInstruction = new { parts = new[] { new { text = system } } },
                contents = new[] { new { role = "user", parts = new[] { new { text = user } } } },
                // Chừa thêm chỗ cho token "suy nghĩ" của mô hình, nếu không câu trả lời có thể bị cắt
                generationConfig = new { maxOutputTokens = maxTokens + 1024 },
            }),
        };
        request.Headers.Add("x-goog-api-key", _options.ApiKey);

        string text;
        try
        {
            using var response = await http.SendAsync(request, cancellationToken);
            text = await response.Content.ReadAsStringAsync(cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                log.LogWarning("Gemini trả về {Status}: {Body}", (int)response.StatusCode, text.Length > 300 ? text[..300] : text);
                var code = (int)response.StatusCode;
                throw new UpstreamException(code switch
                {
                    429 => "Trợ lý đang quá tải hoặc hết lượt miễn phí. Hãy thử lại sau ít phút.",
                    400 or 401 or 403 => $"Gemini từ chối yêu cầu (mã {code}). Kiểm tra khóa Gemini__ApiKey còn hiệu lực và đã bật Gemini API.",
                    404 => $"Gemini không có mô hình \"{_options.Model}\". Đặt Gemini__Model là gemini-3.5-flash-lite hoặc gemini-3.8-flash.",
                    _ => $"Gemini chưa trả lời được (mã {code}). Hãy thử lại sau.",
                });
            }
        }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException && !cancellationToken.IsCancellationRequested)
        {
            log.LogWarning(e, "Không gọi được Gemini");
            throw new UpstreamException("Không kết nối được tới trợ lý. Hãy thử lại sau.");
        }

        try
        {
            using var doc = JsonDocument.Parse(text);
            var answer = new StringBuilder();
            foreach (var part in doc.RootElement.GetProperty("candidates")[0].GetProperty("content").GetProperty("parts").EnumerateArray())
                if (part.TryGetProperty("text", out var t)) answer.Append(t.GetString());
            return answer.ToString().Trim();
        }
        catch (Exception e) when (e is JsonException or KeyNotFoundException or InvalidOperationException or IndexOutOfRangeException)
        {
            throw new UpstreamException("Trợ lý trả về dữ liệu không đọc được.");
        }
    }
}
