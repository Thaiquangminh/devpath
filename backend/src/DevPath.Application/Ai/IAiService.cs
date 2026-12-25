using DevPath.Application.Ai.Request;
using DevPath.Application.Ai.Response;

namespace DevPath.Application.Ai;

public interface IAiService
{
    AiStatusResponse GetStatus();
    Task<AskResponse> AskAsync(AskRequest request, CancellationToken cancellationToken);
    /// <summary>Như AskAsync nhưng trả từng đoạn chữ.</summary>
    IAsyncEnumerable<string> AskStreamAsync(AskRequest request, CancellationToken cancellationToken);
    Task<GradeResponse> GradeAsync(GradeRequest request, CancellationToken cancellationToken);
    Task<CardDraftResponse> DraftCardAsync(CardDraftRequest request, CancellationToken cancellationToken);
}
