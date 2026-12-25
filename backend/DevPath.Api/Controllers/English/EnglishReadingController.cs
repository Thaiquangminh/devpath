using DevPath.Api.Application.English.Reading;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Bài đọc: đọc to và câu hỏi đọc hiểu.</summary>
[ApiController]
[Route("api/english/passages")]
public class EnglishReadingController(IReadingService service) : ControllerBase
{
    [HttpGet]
    public Task<List<PassageSummaryResponse>> List() => service.GetPassagesAsync();

    [HttpGet("{id}")]
    public PassageResponse Get(string id) => service.GetPassage(id);

    [HttpPost("{id}/answers")]
    public Task<PassageResultResponse> Answers(string id, AnswersRequest request) => service.AnswerAsync(id, request);

    [HttpPost("{id}/read")]
    public async Task<IActionResult> Read(string id, ReadingLogRequest request)
    {
        await service.LogReadingAsync(id, request);
        return NoContent();
    }
}
