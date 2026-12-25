using DevPath.Api.Models.English;

namespace DevPath.Api.Data.Repository;

public interface IVocabRepository
{
    Task<List<VocabWord>> GetAllAsync(int user);
    /// <summary>Tổng số từ và số từ đến hạn ôn.</summary>
    Task<(int Total, int Due)> CountAsync(int user, DateOnly today);
    /// <returns>Null nếu từ đã có trong danh sách.</returns>
    Task<VocabWord?> AddAsync(int user, string word, string pos, string meaning, string example, string origin, DateOnly due);
    /// <summary>Thêm nhiều từ một lượt; từ đã có thì bỏ qua. Trả về số từ thêm được.</summary>
    Task<int> AddManyAsync(int user, IReadOnlyCollection<DeckWord> words, string origin, DateOnly due);
    Task<VocabWord?> FindAsync(int user, long id);
    Task SaveReviewAsync(int user, long id, int box, DateOnly due);
    Task DeleteAsync(int user, long id);
}
