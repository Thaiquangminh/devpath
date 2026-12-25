using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Các lần thi thử tiếng Anh (bảng english_tests). Mỗi (người dùng, seed) chỉ nộp được một lần.</summary>
public interface IEnglishTestRepository
{
    /// <returns>False nếu đề này đã nộp rồi.</returns>
    Task<bool> AddAsync(int user, EnglishTestAttempt attempt);
    Task<List<EnglishTestAttempt>> GetAllAsync(int user, int limit = 50);
}
