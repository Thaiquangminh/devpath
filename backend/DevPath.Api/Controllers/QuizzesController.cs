using DevPath.Api.Application.Quizzes;
using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/topics/{topicId}/quizzes/{quizId}")]
public class QuizzesController(IQuizService service) : ControllerBase
{
    [HttpGet]
    public Task<QuizResponse> Get(string topicId, string quizId) => service.GetAsync(topicId, quizId);

    [HttpPost]
    public Task<QuizResultResponse> Submit(string topicId, string quizId, SubmitQuizRequest request) =>
        service.SubmitAsync(topicId, quizId, request);
}
