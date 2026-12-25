using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using DevPath.Api.Application.English.Test;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Thi thử tiếng Anh: từ vựng, ngữ pháp, đọc hiểu, nghe.</summary>
[ApiController]
[Route("api/english/test")]
public class EnglishTestController(IEnglishTestService service) : ControllerBase
{
    [HttpPost("start")]
    public TestStartResponse Start() => service.Start();

    [HttpPost("submit")]
    public Task<TestResultResponse> Submit(TestSubmitRequest request) => service.SubmitAsync(request);

    [HttpGet("history")]
    public Task<List<TestHistoryItem>> History() => service.HistoryAsync();
}
