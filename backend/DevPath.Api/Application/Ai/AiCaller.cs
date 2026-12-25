using DevPath.Api.Application.Auth;
using DevPath.Api.Exceptions;
using Microsoft.Extensions.Options;

namespace DevPath.Api.Application.Ai;

/// <summary>Gọi mô hình thay cho người đang đăng nhập, có tính hạn mức. Mọi tính năng AI đều đi qua đây.</summary>
public sealed class AiCaller(IAnthropicClient client, IOptions<AnthropicOptions> options, AiLimiter limiter, ICurrentUser user)
{
    public bool Enabled => client.Enabled;
    public string Model => client.Model;

    public void RequireEnabled()
    {
        if (!client.Enabled) throw new UnavailableException("Trợ lý chưa được bật. Đặt khóa API ở server (biến môi trường Gemini__ApiKey hoặc Anthropic__ApiKey).");
    }

    public async Task<string> CallAsync(string system, string prompt, int maxTokens, CancellationToken ct)
    {
        RequireEnabled();
        limiter.Take(user.Id, options.Value.PerHour, options.Value.PerDay);
        var text = await client.CompleteAsync(system, prompt, maxTokens, ct);
        return text.Length > 0 ? text : throw new UpstreamException("Trợ lý không có câu trả lời. Hãy thử lại.");
    }
}
