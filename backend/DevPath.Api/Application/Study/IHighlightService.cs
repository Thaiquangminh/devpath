using DevPath.Api.Application.Study.Request;
using DevPath.Api.Application.Study.Response;

namespace DevPath.Api.Application.Study;

public interface IHighlightService
{
    Task<List<HighlightResponse>> GetDayAsync(string topicId, int day);
    Task<List<HighlightItemResponse>> GetAllAsync();
    Task<HighlightResponse> AddAsync(string topicId, int day, AddHighlightRequest request);
    Task DeleteAsync(long id);
}
