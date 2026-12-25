using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using DevPath.Api.Exceptions;
using Microsoft.Extensions.Options;

namespace DevPath.Api.Application.Ai;

public sealed class AnthropicClient(HttpClient http, IOptions<AnthropicOptions> options, ILogger<AnthropicClient> log) : IAnthropicClient
{
    private readonly AnthropicOptions _options = options.Value;

    public bool Enabled => _options.ApiKey.Length > 0;
    public string Model => _options.Model;

    public async Task<string> CompleteAsync(string system, string user, int maxTokens, CancellationToken cancellationToken)
    {
        if (!Enabled) throw new UnavailableException("Trợ lý chưa được bật. Đặt khóa API ở server (biến môi trường Gemini__ApiKey hoặc Anthropic__ApiKey).");
        using var request = new HttpRequestMessage(HttpMethod.Post, $"{_options.BaseUrl.TrimEnd('/')}/v1/messages")
        {
            Content = JsonContent.Create(new
            {
                model = _options.Model,
                max_tokens = maxTokens,
                system,
                messages = new[] { new { role = "user", content = user } },
            }),
        };
        request.Headers.Add("x-api-key", _options.ApiKey);
        request.Headers.Add("anthropic-version", "2023-06-01");

        string text;
        try
        {
            using var response = await http.SendAsync(request, cancellationToken);
            text = await response.Content.ReadAsStringAsync(cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                // Không ghi nội dung yêu cầu (chứa bài làm của người học), chỉ ghi mã lỗi
                log.LogWarning("Anthropic trả về {Status}: {Body}", (int)response.StatusCode, text.Length > 300 ? text[..300] : text);
                throw new UpstreamException(response.StatusCode == System.Net.HttpStatusCode.TooManyRequests
                    ? "Trợ lý đang quá tải. Hãy thử lại sau ít phút."
                    : "Trợ lý chưa trả lời được. Hãy thử lại sau.");
            }
        }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException && !cancellationToken.IsCancellationRequested)
        {
            log.LogWarning(e, "Không gọi được Anthropic");
            throw new UpstreamException("Không kết nối được tới trợ lý. Hãy thử lại sau.");
        }

        try
        {
            using var doc = JsonDocument.Parse(text);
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
}
