using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;

namespace DevPath.Api.Application.Quizzes;

public interface IQuizService
{
    Task<QuizResponse> GetAsync(string topicId, string quizId);
    Task<QuizResultResponse> SubmitAsync(string topicId, string quizId, SubmitQuizRequest request);
}
