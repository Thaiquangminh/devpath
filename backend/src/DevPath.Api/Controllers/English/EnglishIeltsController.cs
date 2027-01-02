using DevPath.Application.English.Ielts;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Đề IELTS: danh sách, làm Listening/Reading, xem lại, đề Writing/Speaking và chấm Writing.</summary>
[ApiController]
[Route("api/english/ielts")]
public class EnglishIeltsController(IIeltsService service) : ControllerBase
{
    [HttpGet]
    public Task<List<IeltsSummaryResponse>> List() => service.ListAsync();

    [HttpGet("history")]
    public Task<List<IeltsHistoryItem>> History() => service.HistoryAsync();

    [HttpGet("attempts/{id:long}")]
    public Task<IeltsResultResponse> Attempt(long id) => service.AttemptAsync(id);

    /// <param name="mode">listening (mặc định), reading, l1–l4 hoặc r1–r3.</param>
    [HttpGet("{id}")]
    public IeltsExamResponse Get(string id, [FromQuery] string? mode) => service.Get(id, mode);

    [HttpGet("{id}/papers")]
    public IeltsPapersResponse Papers(string id) => service.Papers(id);

    [HttpPost("{id}/submit")]
    public Task<IeltsResultResponse> Submit(string id, IeltsSubmitRequest request) => service.SubmitAsync(id, request);

    [HttpPost("{id}/writing/{task:int}")]
    public Task<IeltsFeedbackResponse> Writing(string id, int task, IeltsWritingRequest request, CancellationToken ct) =>
        service.GradeWritingAsync(id, task, request, ct);

    [HttpPost("{id}/speaking")]
    public Task<IeltsFeedbackResponse> Speaking(string id, IeltsSpeakingRequest request, CancellationToken ct) => service.GradeSpeakingAsync(id, request, ct);
}
