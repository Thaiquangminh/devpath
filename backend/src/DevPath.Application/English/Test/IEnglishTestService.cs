using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Test;

public interface IEnglishTestService
{
    TestStartResponse Start();
    Task<TestResultResponse> SubmitAsync(TestSubmitRequest request);
    Task<List<TestHistoryItem>> HistoryAsync();
}
