using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using DevPath.Api.Application.English.Toeic;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Đề TOEIC 200 câu: danh sách đề, lấy đề theo chế độ, nộp bài, lịch sử và xem lại một lần làm.</summary>
[ApiController]
[Route("api/english/toeic")]
public class EnglishToeicController(IToeicService service) : ControllerBase
{
    [HttpGet]
    public Task<List<ToeicSummaryResponse>> List() => service.ListAsync();

    [HttpGet("history")]
    public Task<List<ToeicHistoryItem>> History() => service.HistoryAsync();

    [HttpGet("attempts/{id:long}")]
    public Task<ToeicResultResponse> Attempt(long id) => service.AttemptAsync(id);

    /// <param name="mode">full (mặc định), listening, reading hoặc part1–part7.</param>
    [HttpGet("{id}")]
    public ToeicExamResponse Get(string id, [FromQuery] string? mode) => service.Get(id, mode);

    [HttpPost("{id}/submit")]
    public Task<ToeicResultResponse> Submit(string id, ToeicSubmitRequest request) => service.SubmitAsync(id, request);
}
