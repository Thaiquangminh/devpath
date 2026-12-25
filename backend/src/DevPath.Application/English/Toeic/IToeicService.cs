using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Toeic;

public interface IToeicService
{
    Task<List<ToeicSummaryResponse>> ListAsync();
    /// <summary>Đề cho một chế độ làm bài, không kèm đáp án. Phần nghe có lời thoại để trình duyệt đọc to.</summary>
    ToeicExamResponse Get(string id, string? mode);
    Task<ToeicResultResponse> SubmitAsync(string id, ToeicSubmitRequest request);
    Task<List<ToeicHistoryItem>> HistoryAsync();
    Task<ToeicResultResponse> AttemptAsync(long id);
}
