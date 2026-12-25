using DevPath.Domain.Catalog;

namespace DevPath.Application.Abstractions.Content;

public interface ITopicCatalog
{
    IReadOnlyList<Topic> All { get; }

    /// <summary>Chủ đề đã mở (status ready); ném NotFoundException nếu không có.</summary>
    Topic GetReady(string id);

    /// <summary>Đọc lại toàn bộ bài học từ database.</summary>
    Task ReloadAsync();
}
