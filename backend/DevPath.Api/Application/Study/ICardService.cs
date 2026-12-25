using DevPath.Api.Application.Study.Request;
using DevPath.Api.Application.Study.Response;

namespace DevPath.Api.Application.Study;

public interface ICardService
{
    Task<CardListResponse> GetAsync(DateOnly today);
    Task<CardSummaryResponse> GetSummaryAsync(DateOnly today);
    Task<CardResponse> AddAsync(AddCardRequest request);
    Task<CardReviewResponse> ReviewAsync(long id, ReviewCardRequest request);
    Task DeleteAsync(long id);
}
