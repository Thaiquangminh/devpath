using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;

namespace DevPath.Api.Application.Quizzes;

public interface IQuizService
{
    Task<QuizResponse> GetAsync(string topicId, string quizId);
    Task<QuizResultResponse> SubmitAsync(string topicId, string quizId, SubmitQuizRequest request);

    /// <summary>Câu hỏi để ôn: của các tuần đã học xong hoặc đã từng thi, kèm số lần làm sai.</summary>
    Task<List<ReviewQuestionResponse>> GetReviewAsync(string topicId);

    /// <summary>Ghi kết quả ôn một câu; trả hộp mới và ngày ôn lần sau.</summary>
    Task<ReviewAnswerResponse> AnswerReviewAsync(string topicId, string questionId, ReviewAnswerRequest request);

    /// <summary>Số câu cần ôn hôm nay ở từng chủ đề (chỉ chủ đề có câu).</summary>
    Task<List<ReviewSummaryResponse>> GetReviewSummaryAsync(DateOnly today);

    /// <summary>Mọi câu từng làm sai ở mọi chủ đề, câu đang sai và sai nhiều lần đứng trước.</summary>
    Task<List<MistakeResponse>> GetMistakesAsync();
}
