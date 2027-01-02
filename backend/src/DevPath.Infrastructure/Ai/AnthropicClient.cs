using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Ai;
using DevPath.Application.Common.Exceptions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DevPath.Infrastructure.Ai;

public sealed class AnthropicClient(HttpClient http, IOptions<AnthropicOptions> options, ILogger<AnthropicClient> log)
    : HttpAiClient(http, log, "Anthropic")
{
    /// <summary>
    /// Các mô hình Claude 5 tự suy nghĩ trước khi trả lời và phần đó tính vào max_tokens. Không chừa chỗ thì câu trả lời bị cắt hoặc rỗng.
    /// Độ dài câu trả lời do lời dặn trong prompt quyết định, trần này chỉ để chặn trường hợp bất thường.
    /// </summary>
    private const int ThinkingRoom = 4096;
    private const string Refused = "Trợ lý từ chối trả lời nội dung này. Hãy thử hỏi cách khác.";

    private readonly AnthropicOptions _options = options.Value;

    public override bool Enabled => _options.ApiKey.Length > 0;
    public override string Model => _options.Model;

    protected override HttpRequestMessage BuildRequest(string system, IReadOnlyList<AiTurn> turns, int maxTokens, bool stream)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, $"{_options.BaseUrl.TrimEnd('/')}/v1/messages")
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
        return request;
    }

    protected override string ReadReply(string json)
    {
        using var doc = JsonDocument.Parse(json);
        if (doc.RootElement.TryGetProperty("stop_reason", out var stop) && stop.GetString() == "refusal") throw new UpstreamException(Refused);
        var answer = new StringBuilder();
        foreach (var block in doc.RootElement.GetProperty("content").EnumerateArray())
            if (block.TryGetProperty("type", out var type) && type.GetString() == "text") answer.Append(block.GetProperty("text").GetString());
        return answer.ToString();
    }

    /// <summary>Phần chữ trong một sự kiện; null với các sự kiện khác (ping, phần suy nghĩ, bắt đầu, kết thúc).</summary>
    protected override string? ReadChunk(string data)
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
                Log.LogWarning("Anthropic báo lỗi giữa chừng: {Body}", Short(data));
                throw new UpstreamException("Câu trả lời bị ngắt giữa chừng. Hãy thử lại.");
            default: return null;
        }
    }

    protected override string ErrorMessage(int status) => status is 429 or 529
        ? "Trợ lý đang quá tải. Hãy thử lại sau ít phút."
        : "Trợ lý chưa trả lời được. Hãy thử lại sau.";
}
