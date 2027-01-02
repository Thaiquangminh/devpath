using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Ielts;

public interface IIeltsService
{
    Task<List<IeltsSummaryResponse>> ListAsync();
    IeltsExamResponse Get(string id, string? mode);
    IeltsPapersResponse Papers(string id);
    Task<IeltsResultResponse> SubmitAsync(string id, IeltsSubmitRequest request);
    Task<List<IeltsHistoryItem>> HistoryAsync();
    Task<IeltsResultResponse> AttemptAsync(long id);
    Task<IeltsFeedbackResponse> GradeWritingAsync(string id, int task, IeltsWritingRequest request, CancellationToken ct);
    Task<IeltsFeedbackResponse> GradeSpeakingAsync(string id, IeltsSpeakingRequest request, CancellationToken ct);
}
