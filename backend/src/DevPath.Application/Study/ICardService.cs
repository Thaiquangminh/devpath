using DevPath.Application.Study.Request;
using DevPath.Application.Study.Response;

namespace DevPath.Application.Study;

public interface ICardService
{
    Task<CardListResponse> GetAsync(DateOnly today);
    Task<CardSummaryResponse> GetSummaryAsync(DateOnly today);
    Task<CardResponse> AddAsync(AddCardRequest request);
    Task<CardReviewResponse> ReviewAsync(long id, ReviewCardRequest request);
    Task DeleteAsync(long id);
}
