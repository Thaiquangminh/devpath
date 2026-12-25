using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Reading;

public interface IReadingService
{
    Task<List<PassageSummaryResponse>> GetPassagesAsync();
    PassageResponse GetPassage(string id);
    Task<PassageResultResponse> AnswerAsync(string id, AnswersRequest request);
    Task LogReadingAsync(string id, ReadingLogRequest request);
}
