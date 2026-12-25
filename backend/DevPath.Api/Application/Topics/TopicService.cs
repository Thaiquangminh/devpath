using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Topics.Response;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Topics;

public sealed class TopicService(ITopicCatalog catalog, ILearningStateService learning) : ITopicService
{
    public async Task<List<TopicSummaryResponse>> GetAllAsync()
    {
        var states = await learning.GetAllAsync();
        var result = new List<TopicSummaryResponse>();
        foreach (var t in catalog.All)
        {
            var total = 0;
            var done = 0;
            Node? next = null;
            if (states.TryGetValue(t.Id, out var state))
            {
                total = state.Nodes.Count;
                done = state.Nodes.Count(n => n.Status == "done");
                next = state.Nodes.FirstOrDefault(n => n.Status != "done");
            }
            result.Add(new TopicSummaryResponse(t.Id, t.Title, t.Description, t.Status, total, done, t.Weeks.Count, next));
        }
        return result;
    }

    public async Task<TopicDetailResponse> GetAsync(string topicId)
    {
        var topic = catalog.GetReady(topicId);
        var state = await learning.GetAsync(topic);
        var weeks = topic.Weeks
            .Select(w => new WeekResponse(w.Number, w.Title, w.Focus, state.Nodes.Where(n => n.Week == w.Number).ToList()))
            .ToList();
        var best = state.Attempts.GroupBy(a => a.QuizId).ToDictionary(g => g.Key, g => g.Max(a => a.Total == 0 ? 0 : a.Score * 100 / a.Total));
        return new TopicDetailResponse(topic.Id, topic.Title, topic.Description, weeks, best);
    }
}
