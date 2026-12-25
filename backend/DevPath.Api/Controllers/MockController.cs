using DevPath.Api.Application.Mock;
using DevPath.Api.Application.Mock.Request;
using DevPath.Api.Application.Mock.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/topics/{topicId}/mock")]
public class MockController(IMockService service) : ControllerBase
{
    [HttpGet]
    public Task<MockOptionsResponse> Options(string topicId) => service.GetOptionsAsync(topicId);

    [HttpPost("start")]
    public Task<MockStartResponse> Start(string topicId, StartMockRequest request) => service.StartAsync(topicId, request);

    [HttpPost("submit")]
    public Task<MockResultResponse> Submit(string topicId, SubmitMockRequest request) => service.SubmitAsync(topicId, request);
}
