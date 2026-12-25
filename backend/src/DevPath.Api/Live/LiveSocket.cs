using System.Diagnostics;
using System.Net.WebSockets;
using System.Security.Claims;
using System.Text.Json;
using DevPath.Api.Auth;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Social;

namespace DevPath.Api.Live;

/// <summary>
/// Giữ một WebSocket với trình duyệt và chuyển các tin của LiveHub xuống. Chỉ gửi một chiều: mọi lệnh ghi vẫn đi qua API thường
/// (có header chống CSRF, giới hạn lượt), nên trình duyệt gửi gì lên đây thì bị đóng.
/// </summary>
public sealed class LiveSocket(IPresenceService presence, IUserRepository users, IConfiguration configuration, IHostApplicationLifetime lifetime)
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private static readonly TimeSpan SendTimeout = TimeSpan.FromSeconds(10);
    // Trình duyệt coi như đứt nếu 60 giây không nhận được gì (frontend/src/lib/live.ts)
    private readonly TimeSpan pingEvery = TimeSpan.FromSeconds(configuration.GetValue("Live:PingSeconds", 25d));

    public async Task RunAsync(HttpContext context)
    {
        if (!context.WebSockets.IsWebSocketRequest) throw new BadRequestException("Địa chỉ này chỉ dùng cho WebSocket.");
        // WebSocket không bị luật CORS chặn, nên phải tự kiểm tra trang nào đang mở kết nối
        var origin = context.Request.Headers.Origin.ToString();
        if (origin.Length > 0 && !(Uri.TryCreate(origin, UriKind.Absolute, out var uri) && uri.Authority.Equals(context.Request.Host.Value, StringComparison.OrdinalIgnoreCase)))
            throw new ForbiddenException();

        var user = int.Parse(context.User.FindFirstValue(ClaimTypes.NameIdentifier)!);
        var stamp = context.User.FindFirstValue(AuthNames.Stamp);
        var connection = await presence.EnterAsync(user);
        try
        {
            using var socket = await context.WebSockets.AcceptWebSocketAsync();
            using var closed = CancellationTokenSource.CreateLinkedTokenSource(context.RequestAborted, lifetime.ApplicationStopping);
            var listening = ListenAsync(socket, closed);
            try { await PumpAsync(socket, connection, user, stamp, closed.Token); }
            catch (Exception e) when (e is OperationCanceledException or WebSocketException or IOException) { /* trình duyệt đã rời, hoặc server đang tắt */ }
            await CloseAsync(socket);
            closed.Cancel();
            await listening;
        }
        finally { await presence.LeaveAsync(connection); }
    }

    private async Task PumpAsync(WebSocket socket, LiveHub.Connection connection, int user, string? stamp, CancellationToken ct)
    {
        var sinceCheck = Stopwatch.StartNew();
        while (true)
        {
            var left = pingEvery - sinceCheck.Elapsed;
            if (left <= TimeSpan.Zero)
            {
                // Đăng nhập chỉ được kiểm lúc mở kết nối, nên kiểm lại đều đặn: đổi mật khẩu hay xóa tài khoản thì kết nối cũ phải dừng
                if ((await users.GetAsync(user))?.SessionStamp.ToString() != stamp) return;
                await SendAsync(socket, new LiveEvent("ping"), ct);
                sinceCheck.Restart();
                continue;
            }
            using var wait = CancellationTokenSource.CreateLinkedTokenSource(ct);
            wait.CancelAfter(left);
            try
            {
                if (!await connection.Events.WaitToReadAsync(wait.Token)) return;
            }
            catch (OperationCanceledException) when (!ct.IsCancellationRequested) { continue; }
            if (connection.Events.TryRead(out var e)) await SendAsync(socket, e, ct);
        }
    }

    private static async Task SendAsync(WebSocket socket, LiveEvent e, CancellationToken ct)
    {
        using var limit = CancellationTokenSource.CreateLinkedTokenSource(ct);
        limit.CancelAfter(SendTimeout);
        await socket.SendAsync(JsonSerializer.SerializeToUtf8Bytes(e, Web), WebSocketMessageType.Text, true, limit.Token);
    }

    /// <summary>Phải luôn có một lệnh nhận đang chờ thì mới biết trình duyệt đã đóng.</summary>
    private static async Task ListenAsync(WebSocket socket, CancellationTokenSource closed)
    {
        try { await socket.ReceiveAsync(new byte[16], closed.Token); }
        catch (Exception) { /* đứt kiểu nào cũng như nhau: dừng gửi */ }
        closed.Cancel();
    }

    private static async Task CloseAsync(WebSocket socket)
    {
        if (socket.State is not (WebSocketState.Open or WebSocketState.CloseReceived)) return;
        using var limit = new CancellationTokenSource(TimeSpan.FromSeconds(2));
        try { await socket.CloseOutputAsync(WebSocketCloseStatus.NormalClosure, null, limit.Token); }
        catch (Exception e) when (e is OperationCanceledException or WebSocketException or IOException) { /* đã đứt */ }
    }
}
