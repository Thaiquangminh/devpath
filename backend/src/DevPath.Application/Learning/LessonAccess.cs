using DevPath.Application.Abstractions.Content;
using DevPath.Application.Common.Exceptions;
using DevPath.Domain.Catalog;

namespace DevPath.Application.Learning;

public static class LessonAccess
{
    /// <summary>Chủ đề và bài học nếu người học đã mở được bài đó; chưa mở thì ném LockedException, không có thì NotFoundException.</summary>
    public static async Task<(Topic Topic, Day Day)> RequireOpenAsync(this ILearningStateService learning, ITopicCatalog catalog, string topicId, int number)
    {
        var topic = catalog.GetReady(topicId);
        var day = topic.Weeks.SelectMany(w => w.Days).FirstOrDefault(d => d.Number == number) ?? throw new NotFoundException();
        var node = (await learning.GetAsync(topic)).Nodes.FirstOrDefault(n => n.Id == $"day-{number}") ?? throw new NotFoundException();
        if (node.Status == "locked") throw new LockedException();
        return (topic, day);
    }
}
