using DevPath.Application.Abstractions.Persistence;

namespace DevPath.Application.Social;

public sealed class PresenceService(LiveHub hub, ISocialRepository social) : IPresenceService
{
    public async Task<LiveHub.Connection> EnterAsync(int user)
    {
        var (connection, first) = hub.Connect(user);
        try { if (first) await TellAsync(user); }
        catch { hub.Disconnect(connection); throw; }
        return connection;
    }

    public async Task LeaveAsync(LiveHub.Connection connection)
    {
        if (hub.Disconnect(connection)) await TellAsync(connection.User);
    }

    private async Task TellAsync(int user)
    {
        // Hỏi trạng thái sau khi đã có danh sách: tải lại trang là rời rồi vào ngay, hai lần báo có thể chạy chồng nhau
        var watchers = await social.WatchersAsync(user);
        var e = new LiveEvent("presence", new { id = user, online = hub.IsOnline(user) });
        foreach (var id in watchers) hub.Send(id, e);
    }
}
