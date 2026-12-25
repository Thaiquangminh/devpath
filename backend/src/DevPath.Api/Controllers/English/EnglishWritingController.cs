using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.English.Writing;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Luyện viết: danh sách đề, một đề, chấm bài bằng AI.</summary>
[ApiController]
[Route("api/english/writing")]
public class EnglishWritingController(IWritingService service) : ControllerBase
{
    [HttpGet]
    public Task<List<WritingSummaryResponse>> List() => service.ListAsync();

    [HttpGet("{id}")]
    public WritingPromptResponse Get(string id) => service.Get(id);

    [HttpPost("{id}/check")]
    public Task<WritingResultResponse> Check(string id, WritingCheckRequest request, CancellationToken ct) => service.CheckAsync(id, request, ct);
}
