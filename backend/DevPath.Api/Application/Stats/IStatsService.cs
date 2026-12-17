using DevPath.Api.Application.Stats.Response;

namespace DevPath.Api.Application.Stats;

public interface IStatsService
{
    /// <param name="offsetMinutes">Như Date.getTimezoneOffset() của trình duyệt (UTC trừ giờ địa phương), để tính "hôm nay" theo giờ người dùng.</param>
    Task<StatsResponse> GetAsync(int offsetMinutes);

    /// <summary>Xếp hạng mọi tài khoản theo số việc trong 7 ngày gần nhất, rồi theo chuỗi ngày học.</summary>
    Task<List<LeaderboardEntryResponse>> GetLeaderboardAsync(int offsetMinutes);
}
