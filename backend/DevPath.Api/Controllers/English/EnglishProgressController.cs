using DevPath.Api.Application.English.Progress;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Tổng kết, tiến bộ và nhật ký cho hoạt động chấm ở trình duyệt.</summary>
[ApiController]
[Route("api/english")]
public class EnglishProgressController(IProgressService service) : ControllerBase
{
    [HttpGet("summary")]
    public Task<EnglishSummaryResponse> Summary([FromQuery] DateOnly today, [FromQuery] int offset) => service.GetSummaryAsync(today, offset);

    [HttpGet("progress")]
    public Task<ProgressResponse> Progress([FromQuery] DateOnly today, [FromQuery] int offset) => service.GetProgressAsync(today, offset);

    [HttpPost("log")]
    public async Task<IActionResult> Log(LogRequest request)
    {
        await service.LogAsync(request);
        return NoContent();
    }
}
