using System.Runtime.CompilerServices;
using System.Text.Json;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using Microsoft.Extensions.Options;

namespace DevPath.Application.Ai;

/// <summary>Gọi mô hình thay cho người đang đăng nhập, có tính hạn mức. Mọi tính năng AI đều đi qua đây.</summary>
public sealed class AiCaller(IAiClient client, IOptions<AnthropicOptions> options, AiLimiter limiter, ICurrentUser user)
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

    /// <summary>Tổng thời gian cho một câu trả lời gửi từng đoạn: HttpClient.Timeout chỉ tính tới lúc nhận header.</summary>
    private static readonly TimeSpan StreamLimit = TimeSpan.FromSeconds(90);

    /// <summary>Như <see cref="CallAsync"/> nhưng trả từng đoạn chữ ngay khi mô hình viết ra, và nhận cả các lượt trước.</summary>
    public async IAsyncEnumerable<string> StreamAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, [EnumeratorCancellation] CancellationToken ct)
    {
        RequireEnabled();
        limiter.Take(user.Id, options.Value.PerHour, options.Value.PerDay);
        using var timeout = CancellationTokenSource.CreateLinkedTokenSource(ct);
        timeout.CancelAfter(StreamLimit);
        await using var chunks = client.StreamAsync(system, turns, maxTokens, timeout.Token).GetAsyncEnumerator(timeout.Token);
        var any = false;
        while (true)
        {
            bool more;
            try { more = await chunks.MoveNextAsync(); }
            catch (Exception e) when (e is IOException or HttpRequestException or JsonException or KeyNotFoundException or InvalidOperationException || e is OperationCanceledException && !ct.IsCancellationRequested)
            {
                throw new UpstreamException("Câu trả lời bị ngắt giữa chừng. Hãy thử lại.");
            }
            if (!more) break;
            any = true;
            yield return chunks.Current;
        }
        if (!any) throw new UpstreamException("Trợ lý không có câu trả lời. Hãy thử lại.");
    }
}
