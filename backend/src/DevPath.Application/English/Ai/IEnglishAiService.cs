using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Ai;

public interface IEnglishAiService
{
    List<ScenarioResponse> GetScenarios();
    Task<DefineResponse> DefineAsync(DefineRequest request, CancellationToken cancellationToken);
    Task<ChatResponse> ChatAsync(ChatRequest request, CancellationToken cancellationToken);
    /// <summary>Tổng kết một buổi nói: chấm điểm, nhận xét, gợi ý từ nên học.</summary>
    Task<TalkReportResponse> ReportAsync(ChatRequest request, CancellationToken cancellationToken);
}
