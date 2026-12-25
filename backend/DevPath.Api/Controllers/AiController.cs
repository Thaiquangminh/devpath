using DevPath.Api.Application.Ai;
using DevPath.Api.Application.Ai.Request;
using DevPath.Api.Application.Ai.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

/// <summary>Trợ lý học tập dùng Claude. Cần khóa API Anthropic ở server; không có khóa thì /status báo tắt và các lệnh còn lại trả 503.</summary>
[ApiController]
[Route("api/ai")]
public class AiController(IAiService service) : ControllerBase
{
    [HttpGet("status")]
    public AiStatusResponse Status() => service.GetStatus();

    [HttpPost("ask")]
    public Task<AskResponse> Ask(AskRequest request, CancellationToken ct) => service.AskAsync(request, ct);

    [HttpPost("grade")]
    public Task<GradeResponse> Grade(GradeRequest request, CancellationToken ct) => service.GradeAsync(request, ct);

    [HttpPost("card")]
    public Task<CardDraftResponse> Card(CardDraftRequest request, CancellationToken ct) => service.DraftCardAsync(request, ct);
}
