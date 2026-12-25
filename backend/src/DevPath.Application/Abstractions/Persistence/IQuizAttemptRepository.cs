using DevPath.Domain.Learning;

namespace DevPath.Application.Abstractions.Persistence;

public interface IQuizAttemptRepository
{
    /// <summary>Kết quả từng câu của các lần thi, cũ trước; <paramref name="topic"/> null là mọi chủ đề.</summary>
    Task<List<AttemptResult>> GetResultsAsync(int user, string? topic = null);

    /// <summary>Trả về false nếu lần thi này đã được nộp rồi. Nộp thành công thì ghi vào nhật ký học.</summary>
    Task<bool> AddAsync(int user, string topic, string quiz, int attemptNo, int score, int total, bool passed,
        Dictionary<string, int> answers, List<string> wrong);
}
