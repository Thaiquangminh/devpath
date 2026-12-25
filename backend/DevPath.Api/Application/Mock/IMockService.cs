using DevPath.Api.Application.Mock.Request;
using DevPath.Api.Application.Mock.Response;

namespace DevPath.Api.Application.Mock;

public interface IMockService
{
    Task<MockOptionsResponse> GetOptionsAsync(string topicId);
    Task<MockStartResponse> StartAsync(string topicId, StartMockRequest request);
    Task<MockResultResponse> SubmitAsync(string topicId, SubmitMockRequest request);
}
