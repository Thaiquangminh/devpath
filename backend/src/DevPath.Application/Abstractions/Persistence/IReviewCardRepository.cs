using DevPath.Domain.Learning;

namespace DevPath.Application.Abstractions.Persistence;

public interface IReviewCardRepository
{
    /// <summary>Lịch ôn câu hỏi của một người; <paramref name="topic"/> null là mọi chủ đề.</summary>
    Task<List<ReviewCard>> GetAsync(int user, string? topic = null);

    Task SaveAsync(int user, string topic, string question, int box, DateOnly due, bool correct, string memory);

    /// <summary>Đưa các câu vừa làm sai về hộp 0, đến hạn ngay <paramref name="today"/>.</summary>
    Task SaveWrongAsync(int user, string topic, IReadOnlyCollection<string> questions, DateOnly today);
}
