using DevPath.Domain.Catalog;

namespace DevPath.Application.Learning;

public interface ILearningStateService
{
    Task<LearningState> GetAsync(Topic topic);

    /// <summary>Trạng thái mọi chủ đề đã mở (theo mã chủ đề), lấy trong một lượt tới database.</summary>
    Task<Dictionary<string, LearningState>> GetAllAsync();
}
