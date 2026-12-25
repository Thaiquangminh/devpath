using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Writing;

public interface IWritingService
{
    Task<List<WritingSummaryResponse>> ListAsync();
    WritingPromptResponse Get(string id);
    Task<WritingResultResponse> CheckAsync(string id, WritingCheckRequest request, CancellationToken cancellationToken);
}
