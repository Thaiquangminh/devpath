using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Persistence;

public interface IVocabRepository
{
    Task<List<VocabWord>> GetAllAsync(int user);
    /// <summary>Tổng số từ và số từ đến hạn ôn.</summary>
    Task<(int Total, int Due)> CountAsync(int user, DateOnly today);
    /// <returns>Null nếu từ đã có trong danh sách.</returns>
    Task<VocabWord?> AddAsync(int user, string word, string pos, string meaning, string example, string origin, DateOnly due);
    /// <summary>Thêm nhiều từ một lượt; từ đã có thì bỏ qua. Trả về số từ thêm được.</summary>
    Task<int> AddManyAsync(int user, IReadOnlyCollection<DeckWord> words, string origin, DateOnly due);
    /// <summary>
    /// Từ vừa trả lời sai: có trong danh sách thì về hộp 0, đến hạn hôm nay; chưa có thì thêm vào, miễn danh sách không vượt <paramref name="max"/> từ.
    /// </summary>
    Task SaveWrongAsync(int user, IReadOnlyCollection<DeckWord> words, DateOnly today, int max);
    Task<VocabWord?> FindAsync(int user, long id);
    Task SaveReviewAsync(int user, long id, int box, DateOnly due, string memory);
    Task DeleteAsync(int user, long id);
}
