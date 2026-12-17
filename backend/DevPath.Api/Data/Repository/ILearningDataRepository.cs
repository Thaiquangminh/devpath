using DevPath.Api.Models.Learning;

namespace DevPath.Api.Data.Repository;

public interface ILearningDataRepository
{
    /// <summary>Tiến độ và các lần thi của một người ở một chủ đề, lấy trong một lượt tới database.</summary>
    Task<(Dictionary<int, Progress> Progress, List<Attempt> Attempts)> GetAsync(int user, string topic);
}
