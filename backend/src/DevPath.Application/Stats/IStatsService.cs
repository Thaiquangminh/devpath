using DevPath.Application.Stats.Response;

namespace DevPath.Application.Stats;

public interface IStatsService
{
    /// <param name="offsetMinutes">Như Date.getTimezoneOffset() của trình duyệt (UTC trừ giờ địa phương), để tính "hôm nay" theo giờ người dùng.</param>
    Task<StatsResponse> GetAsync(int offsetMinutes);
}
