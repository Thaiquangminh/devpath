using DevPath.Application.Study.Request;
using DevPath.Application.Study.Response;

namespace DevPath.Application.Study;

public interface IHighlightService
{
    Task<List<HighlightResponse>> GetDayAsync(string topicId, int day);
    Task<List<HighlightItemResponse>> GetAllAsync();
    Task<HighlightResponse> AddAsync(string topicId, int day, AddHighlightRequest request);
    Task DeleteAsync(long id);
}
