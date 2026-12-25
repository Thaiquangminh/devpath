using DevPath.Application.Abstractions.Persistence;
using Microsoft.Extensions.Logging;

namespace DevPath.Infrastructure.Content;

/// <summary>Lần chạy đầu (database chưa có bài nào) thì nạp các chủ đề có sẵn trong thư mục content/.</summary>
public sealed class ContentSeeder(IContentRepository repository, ContentFolder folder, ILogger<ContentSeeder> logger)
{
    public async Task SeedAsync()
    {
        var root = folder.Path;
        if (!Directory.Exists(root) || (await repository.GetAllAsync()).Count > 0) return;
        foreach (var dir in Directory.GetDirectories(root).Where(d => File.Exists(Path.Combine(d, "topic.md"))))
        {
            var files = Directory.EnumerateFiles(dir, "*", SearchOption.AllDirectories)
                .Where(f => f.EndsWith(".md") || f.EndsWith(".sql"))
                .ToDictionary(f => Path.GetRelativePath(dir, f).Replace('\\', '/'), File.ReadAllText);
            await repository.SaveAsync(Path.GetFileName(dir), files);
            logger.LogInformation("Đã nạp chủ đề {Topic}: {Count} file", Path.GetFileName(dir), files.Count);
        }
    }
}
