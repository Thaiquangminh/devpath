using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Persistence;

public interface IEnglishMistakeRepository
{
    /// <summary>Mọi câu từng sai, đến hạn trước xếp trước.</summary>
    Task<List<EnglishMistake>> GetAllAsync(int user);
    Task<EnglishMistake?> FindAsync(int user, MistakeKey key);
    /// <summary>Ghi các câu vừa làm sai: về hộp 0, đến hạn ngay hôm nay.</summary>
    Task SaveWrongAsync(int user, IReadOnlyCollection<MistakeKey> keys, DateOnly today);
    Task SaveReviewAsync(int user, MistakeKey key, int box, DateOnly due, bool correct, string memory);
}
