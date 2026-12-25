using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Library;
using DevPath.Domain.Catalog;
using Microsoft.Extensions.Logging;

namespace DevPath.Infrastructure.Content;

/// <summary>Bài học nằm trong database; bản đã phân tích được giữ trong bộ nhớ và nạp lại sau mỗi lần upload.</summary>
public sealed class TopicCatalog(IContentRepository repository, ILogger<TopicCatalog> logger) : ITopicCatalog
{
    private volatile IReadOnlyList<Topic> _topics = [];

    public IReadOnlyList<Topic> All => _topics;

    public Topic GetReady(string id) =>
        _topics.FirstOrDefault(t => t.Id == id && t.Status == "ready") ?? throw new NotFoundException();

    public async Task ReloadAsync()
    {
        var topics = new List<Topic>();
        foreach (var (id, files) in await repository.GetAllAsync())
        {
            try { topics.Add(ContentLoader.LoadTopic(id, files)); }
            catch (FormatException e) { logger.LogError("Bỏ qua chủ đề {Topic}: {Error}", id, e.Message); }
        }
        _topics = topics.OrderBy(t => t.Order).ThenBy(t => t.Title).ToList();
    }
}
