using DevPath.Api.Application.Ai.Request;
using DevPath.Api.Application.Ai.Response;

namespace DevPath.Api.Application.Ai;

public interface IAiService
{
    AiStatusResponse GetStatus();
    Task<AskResponse> AskAsync(AskRequest request, CancellationToken cancellationToken);
    Task<GradeResponse> GradeAsync(GradeRequest request, CancellationToken cancellationToken);
    Task<CardDraftResponse> DraftCardAsync(CardDraftRequest request, CancellationToken cancellationToken);
}
