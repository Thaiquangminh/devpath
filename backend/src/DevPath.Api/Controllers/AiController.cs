using DevPath.Api.Extensions;
using DevPath.Application.Ai;
using DevPath.Application.Ai.Request;
using DevPath.Application.Ai.Response;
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

    /// <summary>Như ask nhưng gửi chữ về dần (NDJSON, xem <see cref="NdjsonExtensions"/>).</summary>
    [HttpPost("ask/stream")]
    public Task AskStream(AskRequest request, CancellationToken ct) => Response.WriteChunksAsync(service.AskStreamAsync(request, ct), ct);

    [HttpPost("grade")]
    public Task<GradeResponse> Grade(GradeRequest request, CancellationToken ct) => service.GradeAsync(request, ct);

    [HttpPost("card")]
    public Task<CardDraftResponse> Card(CardDraftRequest request, CancellationToken ct) => service.DraftCardAsync(request, ct);
}
