using DevPath.Api.Application.Days.Request;
using DevPath.Api.Application.Days.Response;

namespace DevPath.Api.Application.Days;

public interface IDayService
{
    Task<DayResponse> GetAsync(string topicId, int number);
    Task SaveProgressAsync(string topicId, int number, ProgressUpdateRequest request);
}
