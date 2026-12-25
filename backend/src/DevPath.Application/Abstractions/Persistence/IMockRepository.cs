using DevPath.Domain.Study;

namespace DevPath.Application.Abstractions.Persistence;

public interface IMockRepository
{
    /// <summary>Lưu một lần thi thử. Trả về false nếu đề (seed) này đã được nộp rồi.</summary>
    Task<bool> AddAsync(int user, string topic, int seed, int score, int total, int seconds, string byWeekJson);
    Task<List<MockAttempt>> GetRecentAsync(int user, string topic, int limit);
}
