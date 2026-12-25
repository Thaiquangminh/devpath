using DevPath.Application.Days.Request;
using DevPath.Application.Days.Response;

namespace DevPath.Application.Days;

public interface IDayService
{
    Task<DayResponse> GetAsync(string topicId, int number);
    Task SaveProgressAsync(string topicId, int number, ProgressUpdateRequest request);
}
