using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Các lần làm đề IELTS (bảng ielts_attempts).</summary>
public interface IIeltsRepository
{
    /// <summary>Ghi một lần làm. Nộp lại cùng <paramref name="token"/> thì trả về lần đã ghi, <c>Created</c> = false.</summary>
    Task<(long Id, bool Created)> AddAsync(int user, string token, IeltsAttempt attempt);
    Task<IeltsAttempt?> FindAsync(int user, long id);
    /// <summary>Mới nhất trước, không kèm đáp án.</summary>
    Task<List<IeltsAttempt>> GetAllAsync(int user, int limit);
}
