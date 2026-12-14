using DevPath.Api.Exceptions;
using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Data.Catalog;

/// <summary>Nội dung được đọc một lần lúc khởi động và giữ trong bộ nhớ.</summary>
public sealed class TopicCatalog(string contentDir) : ITopicCatalog
{
    public IReadOnlyList<Topic> All { get; } = ContentLoader.Load(contentDir);

    public Topic GetReady(string id) =>
        All.FirstOrDefault(t => t.Id == id && t.Status == "ready") ?? throw new NotFoundException();
}
