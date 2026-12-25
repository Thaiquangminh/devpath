using DevPath.Application.Topics.Response;

namespace DevPath.Application.Topics;

public interface ITopicService
{
    Task<List<TopicSummaryResponse>> GetAllAsync();
    Task<TopicDetailResponse> GetAsync(string topicId);
}
