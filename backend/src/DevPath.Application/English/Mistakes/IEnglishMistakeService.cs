using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Mistakes;

public interface IEnglishMistakeService
{
    Task<EnglishMistakesResponse> GetAsync(DateOnly today);
    Task<int> CountDueAsync(DateOnly today);
    Task<object> ReviewAsync(ReviewMistakeRequest request);
}
