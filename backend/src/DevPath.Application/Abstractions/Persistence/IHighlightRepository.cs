using DevPath.Domain.Study;

namespace DevPath.Application.Abstractions.Persistence;

public interface IHighlightRepository
{
    Task<List<Highlight>> GetDayAsync(int user, string topic, int day);
    Task<List<Highlight>> GetAllAsync(int user);
    Task<int> CountDayAsync(int user, string topic, int day);
    Task<Highlight> AddAsync(int user, string topic, int day, string quote, int occurrence, string color);
    Task DeleteAsync(int user, long id);
}
