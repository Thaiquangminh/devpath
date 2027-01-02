using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Common.Exceptions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DevPath.Infrastructure.Ai;

/// <summary>Gọi Gemini qua REST, trả về cùng kiểu với AnthropicClient để các dịch vụ AI không cần biết dùng mô hình nào.</summary>
public sealed class GeminiClient(HttpClient http, IOptions<GeminiOptions> options, ILogger<GeminiClient> log)
    : HttpAiClient(http, log, "Gemini")
{
    private readonly GeminiOptions _options = options.Value;

    public override bool Enabled => _options.ApiKey.Length > 0;
    public override string Model => _options.Model;

    protected override HttpRequestMessage BuildRequest(string system, IReadOnlyList<AiTurn> turns, int maxTokens, bool stream)
    {
        var method = stream ? "streamGenerateContent?alt=sse" : "generateContent";
        var request = new HttpRequestMessage(HttpMethod.Post, $"{_options.BaseUrl.TrimEnd('/')}/v1beta/models/{_options.Model}:{method}")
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
        return request;
    }

    protected override string ReadReply(string json) => ReadText(json, true);

    protected override string? ReadChunk(string data) => ReadText(data, false);

    protected override string ErrorMessage(int status) => status switch
    {
        429 => "Trợ lý đang quá tải hoặc hết lượt miễn phí. Hãy thử lại sau ít phút.",
        400 or 401 or 403 => $"Gemini từ chối yêu cầu (mã {status}). Kiểm tra khóa Gemini__ApiKey còn hiệu lực và đã bật Gemini API.",
        404 => $"Gemini không có mô hình \"{_options.Model}\". Đặt Gemini__Model là gemini-3.5-flash-lite hoặc gemini-3.8-flash.",
        _ => $"Gemini chưa trả lời được (mã {status}). Hãy thử lại sau.",
    };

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
}
