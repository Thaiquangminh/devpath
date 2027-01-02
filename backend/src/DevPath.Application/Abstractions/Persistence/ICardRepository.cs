using DevPath.Domain.Study;

namespace DevPath.Application.Abstractions.Persistence;

public interface ICardRepository
{
    Task<List<Card>> GetAllAsync(int user);
    Task<int> CountAsync(int user);
    Task<Card> AddAsync(int user, string topic, int day, string front, string back, DateOnly due);
    Task<Card?> FindAsync(int user, long id);
    Task SaveReviewAsync(int user, long id, int box, DateOnly due, string memory);
    Task DeleteAsync(int user, long id);
}
