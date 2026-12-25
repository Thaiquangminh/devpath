using System.Text.Json;
using DevPath.Application.Common.Exceptions;

namespace DevPath.Api.Extensions;

public static class NdjsonExtensions
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);

    /// <summary>
    /// Gửi chữ về trình duyệt ngay khi có, mỗi dòng một JSON: <c>{"text":"…"}</c>, cuối cùng là <c>{"done":true}</c> hoặc <c>{"error":"…"}</c>.
    /// Đoạn đầu được chờ trước khi gửi header, nên lỗi lúc bắt đầu (hết lượt, bài khóa…) vẫn trả đúng mã HTTP.
    /// </summary>
    public static async Task WriteChunksAsync(this HttpResponse response, IAsyncEnumerable<string> chunks, CancellationToken ct)
    {
        await using var e = chunks.GetAsyncEnumerator(ct);
        var more = await e.MoveNextAsync();
        response.ContentType = "application/x-ndjson; charset=utf-8";
        response.Headers.CacheControl = "no-cache, no-transform";
        response.Headers["X-Accel-Buffering"] = "no";   // nginx: đừng gom lại rồi mới gửi
        try
        {
            while (more)
            {
                await LineAsync(new { text = e.Current });
                more = await e.MoveNextAsync();
            }
            await LineAsync(new { done = true });
        }
        catch (BaseException x) { await LineAsync(new { error = x.Message }); }
        catch (OperationCanceledException) when (ct.IsCancellationRequested) { /* người học đã đóng khung hỏi */ }

        async Task LineAsync(object value)
        {
            await response.WriteAsync(JsonSerializer.Serialize(value, Web) + "\n", ct);
            await response.Body.FlushAsync(ct);
        }
    }
}
