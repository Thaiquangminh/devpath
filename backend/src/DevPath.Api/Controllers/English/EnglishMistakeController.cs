using DevPath.Application.English.Mistakes;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Câu tiếng Anh từng làm sai và lịch ôn.</summary>
[ApiController]
[Route("api/english/mistakes")]
public class EnglishMistakeController(IEnglishMistakeService service) : ControllerBase
{
    [HttpGet]
    public Task<EnglishMistakesResponse> List([FromQuery] DateOnly today) => service.GetAsync(today);

    [HttpPost("review")]
    public Task<object> Review(ReviewMistakeRequest request) => service.ReviewAsync(request);
}
