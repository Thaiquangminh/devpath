namespace DevPath.Application.Social;

public interface IPresenceService
{
    /// <summary>Ghi nhận một trình duyệt vừa mở app và báo cho bạn bè nếu trước đó người này vắng mặt.</summary>
    Task<LiveHub.Connection> EnterAsync(int user);
    Task LeaveAsync(LiveHub.Connection connection);
}
