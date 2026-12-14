using DevPath.Api.Models.Learning;

namespace DevPath.Api.Data.Repository;

public interface IProgressRepository
{
    Task<Dictionary<int, Progress>> GetAsync(string topic);

    /// <summary>Tham số null nghĩa là giữ nguyên giá trị cũ.</summary>
    Task SaveAsync(string topic, int day, bool? theory, bool? practice, string? note);
}
