using DevPath.Application.Interview;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

/// <summary>Phỏng vấn thử với AI. Không lưu ở server: mỗi lần gọi gửi kèm cả buổi phỏng vấn.</summary>
[ApiController]
[Route("api/interview")]
public class InterviewController(IInterviewService service) : ControllerBase
{
    [HttpGet]
    public InterviewOptionsResponse Options() => service.GetOptions();

    [HttpPost("turn")]
    public Task<InterviewReplyResponse> Turn(InterviewRequest request, CancellationToken ct) => service.TurnAsync(request, ct);

    [HttpPost("report")]
    public Task<InterviewReportResponse> Report(InterviewRequest request, CancellationToken ct) => service.ReportAsync(request, ct);
}
