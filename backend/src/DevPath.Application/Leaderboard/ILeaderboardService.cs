using DevPath.Application.Leaderboard.Response;

namespace DevPath.Application.Leaderboard;

public interface ILeaderboardService
{
    /// <param name="period">week (từ thứ Hai), month hoặc all.</param>
    /// <param name="subject">tech, english hoặc rỗng (cả hai).</param>
    /// <param name="offsetMinutes">Như Date.getTimezoneOffset(), để tuần và tháng bắt đầu theo giờ người xem.</param>
    Task<LeaderboardResponse> GetAsync(string? period, string? subject, int offsetMinutes);
}
