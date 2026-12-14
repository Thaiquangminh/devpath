using DevPath.Api.Application.Topics.Response;

namespace DevPath.Api.Application.Topics;

public interface ITopicService
{
    Task<List<TopicSummaryResponse>> GetAllAsync();
    Task<TopicDetailResponse> GetAsync(string topicId);
}
