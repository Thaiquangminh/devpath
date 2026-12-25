using DevPath.Application.Mock.Request;
using DevPath.Application.Mock.Response;

namespace DevPath.Application.Mock;

public interface IMockService
{
    Task<MockOptionsResponse> GetOptionsAsync(string topicId);
    Task<MockStartResponse> StartAsync(string topicId, StartMockRequest request);
    Task<MockResultResponse> SubmitAsync(string topicId, SubmitMockRequest request);
}
