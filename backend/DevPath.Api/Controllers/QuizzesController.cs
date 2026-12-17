using DevPath.Api.Application.Quizzes;
using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/topics/{topicId}")]
public class QuizzesController(IQuizService service) : ControllerBase
{
    [HttpGet("quizzes/{quizId}")]
    public Task<QuizResponse> Get(string topicId, string quizId) => service.GetAsync(topicId, quizId);

    [HttpPost("quizzes/{quizId}")]
    public Task<QuizResultResponse> Submit(string topicId, string quizId, SubmitQuizRequest request) =>
        service.SubmitAsync(topicId, quizId, request);

    [HttpGet("review")]
    public Task<List<ReviewQuestionResponse>> Review(string topicId) => service.GetReviewAsync(topicId);

    [HttpPost("review/{questionId}")]
    public Task<ReviewAnswerResponse> AnswerReview(string topicId, string questionId, ReviewAnswerRequest request) =>
        service.AnswerReviewAsync(topicId, questionId, request);
}
