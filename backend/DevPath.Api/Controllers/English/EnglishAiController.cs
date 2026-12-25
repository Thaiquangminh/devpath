using DevPath.Api.Application.English.Ai;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Trợ lý tiếng Anh: tra từ, hội thoại theo tình huống, tổng kết buổi nói.</summary>
[ApiController]
[Route("api/english")]
public class EnglishAiController(IEnglishAiService ai) : ControllerBase
{
    [HttpGet("scenarios")]
    public List<ScenarioResponse> Scenarios() => ai.GetScenarios();

    [HttpPost("define")]
    public Task<DefineResponse> Define(DefineRequest request, CancellationToken ct) => ai.DefineAsync(request, ct);

    [HttpPost("chat")]
    public Task<ChatResponse> Chat(ChatRequest request, CancellationToken ct) => ai.ChatAsync(request, ct);

    [HttpPost("chat/report")]
    public Task<TalkReportResponse> Report(ChatRequest request, CancellationToken ct) => ai.ReportAsync(request, ct);
}
