using DevPath.Api.Application.Topics;
using DevPath.Api.Application.Topics.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/topics")]
public class TopicsController(ITopicService service) : ControllerBase
{
    [HttpGet]
    public Task<List<TopicSummaryResponse>> GetAll() => service.GetAllAsync();

    [HttpGet("{topicId}")]
    public Task<TopicDetailResponse> Get(string topicId) => service.GetAsync(topicId);
}
