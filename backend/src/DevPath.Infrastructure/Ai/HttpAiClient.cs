using System.Runtime.CompilerServices;
using System.Text.Json;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Common.Exceptions;
using Microsoft.Extensions.Logging;

namespace DevPath.Infrastructure.Ai;

/// <summary>
/// Phần chung của các trợ lý gọi qua HTTP: gửi, báo lỗi, đọc từng đoạn.
/// Lớp con chỉ lo dạng yêu cầu và dạng trả lời của từng nhà cung cấp.
/// </summary>
public abstract class HttpAiClient(HttpClient http, ILogger log, string name) : IAiClient
{
    public abstract bool Enabled { get; }
    public abstract string Model { get; }

    protected ILogger Log => log;

    protected abstract HttpRequestMessage BuildRequest(string system, IReadOnlyList<AiTurn> turns, int maxTokens, bool stream);
    /// <summary>Lấy chữ trong câu trả lời đầy đủ.</summary>
    protected abstract string ReadReply(string json);
    /// <summary>Lấy chữ trong một sự kiện khi trả từng đoạn; null hoặc rỗng nếu sự kiện không có chữ.</summary>
    protected abstract string? ReadChunk(string data);
    /// <summary>Lời báo cho người học khi nhà cung cấp trả mã lỗi.</summary>
    protected abstract string ErrorMessage(int status);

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

        try { return ReadReply(text).Trim(); }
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
                if (ReadChunk(data) is { Length: > 0 } text) yield return text;
        }
    }

    private async Task<HttpResponseMessage> SendAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, bool stream, CancellationToken cancellationToken)
    {
        if (!Enabled) throw new UnavailableException("Trợ lý chưa được bật. Đặt khóa API ở server (biến môi trường Gemini__ApiKey hoặc Anthropic__ApiKey).");
        using var request = BuildRequest(system, turns, maxTokens, stream);
        var response = await http.SendAsync(request, stream ? HttpCompletionOption.ResponseHeadersRead : HttpCompletionOption.ResponseContentRead, cancellationToken);
        if (response.IsSuccessStatusCode) return response;
        using (response)
        {
            // Không ghi nội dung yêu cầu (chứa bài làm của người học), chỉ ghi mã lỗi
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            log.LogWarning("{Provider} trả về {Status}: {Body}", name, (int)response.StatusCode, Short(body));
            throw new UpstreamException(ErrorMessage((int)response.StatusCode));
        }
    }

    protected static string Short(string text) => text.Length > 300 ? text[..300] : text;

    private UpstreamException Unreachable(Exception e)
    {
        log.LogWarning(e, "Không gọi được {Provider}", name);
        return new UpstreamException("Không kết nối được tới trợ lý. Hãy thử lại sau.");
    }
}
