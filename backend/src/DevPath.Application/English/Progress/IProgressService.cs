using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Progress;

public interface IProgressService
{
    Task<EnglishSummaryResponse> GetSummaryAsync(DateOnly today, int offsetMinutes);
    Task<ProgressResponse> GetProgressAsync(DateOnly today, int offsetMinutes);
    Task LogAsync(LogRequest request);
}
