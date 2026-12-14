using DevPath.Api.Models.Learning;

namespace DevPath.Api.Data.Repository;

public interface IQuizAttemptRepository
{
    Task<List<Attempt>> GetAsync(string topic);

    /// <summary>Trả về false nếu lần thi này đã được nộp rồi.</summary>
    Task<bool> AddAsync(string topic, string quiz, int attemptNo, int score, int total, bool passed, Dictionary<string, int> answers);
}
