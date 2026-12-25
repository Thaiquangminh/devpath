using DevPath.Domain.Learning;

namespace DevPath.Application.Abstractions.Persistence;

public interface ILearningDataRepository
{
    /// <summary>
    /// Tiến độ và các lần thi của một người theo mã chủ đề, lấy trong một lượt tới database.
    /// <paramref name="topic"/> null là mọi chủ đề; chủ đề chưa học gì thì không có trong kết quả.
    /// </summary>
    Task<Dictionary<string, LearningData>> GetAsync(int user, string? topic = null);
}
