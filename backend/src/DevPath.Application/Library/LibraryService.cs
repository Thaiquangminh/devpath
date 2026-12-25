using System.IO.Compression;
using System.Text;
using System.Text.RegularExpressions;
using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Library.Response;
using DevPath.Application.Quizzes;
using DevPath.Domain.Catalog;

namespace DevPath.Application.Library;

public sealed partial class LibraryService(IContentRepository repository, ITopicCatalog catalog, QuestionIdUpgrade upgrade) : ILibraryService
{
    [GeneratedRegex("^[a-z0-9][a-z0-9-]{0,60}$")]
    private static partial Regex TopicId();

    public async Task<List<LibraryTopicResponse>> GetAllAsync()
    {
        var counts = await repository.CountAsync();
        return catalog.All.Select(t => new LibraryTopicResponse(t.Id, t.Title, t.Status, t.Weeks.Count,
            t.Weeks.Sum(w => w.Days.Count), counts.GetValueOrDefault(t.Id).Single)).ToList();
    }

    public async Task<UploadResponse> UploadAsync(IReadOnlyList<UploadFile> uploads, string? topicId)
    {
        var (folder, incoming) = await UploadReader.ReadAsync(uploads);
        // Một file .md bắt đầu bằng "# Tên" là cả một chủ đề
        if (incoming.Count == 1 && uploads[0].FileName.EndsWith(".md", StringComparison.OrdinalIgnoreCase)
            && SingleFile.Matches(incoming.Values.First()))
            return await UploadSingleAsync(incoming.Values.First());
        var id = !string.IsNullOrWhiteSpace(topicId) ? topicId.Trim() : folder
                 ?? throw new BadRequestException("Hãy chọn chủ đề, hoặc upload zip có thư mục mang tên chủ đề.");
        if (!TopicId().IsMatch(id))
            throw new BadRequestException($"Mã chủ đề '{id}' không hợp lệ: chỉ dùng chữ thường không dấu, số và dấu gạch ngang.");

        var existing = await repository.GetAsync(id);
        if (existing.ContainsKey(SingleFile.SourceName))
            throw new BadRequestException("Chủ đề này được tạo từ một file .md. Hãy sửa và upload lại chính file đó.");
        var changes = new Dictionary<string, string>();
        foreach (var (path, body) in incoming)
        {
            var target = Resolve(path, existing);
            changes[target] = body;
        }
        if (changes.Count == 0) throw new BadRequestException("Không tìm thấy file bài học (.md, .sql) nào.");

        // Kiểm tra cả chủ đề sau khi gộp; sai thì không lưu gì
        var merged = new Dictionary<string, string>(existing);
        foreach (var (path, body) in changes) merged[path] = body;
        Topic topic;
        try { topic = ContentLoader.LoadTopic(id, merged); }
        catch (FormatException e) { throw new BadRequestException(e.Message); }

        var added = changes.Keys.Count(p => !existing.ContainsKey(p));
        var updated = changes.Count(c => existing.TryGetValue(c.Key, out var old) && old != c.Value);
        await repository.SaveAsync(id, changes);
        await ReloadAsync();
        return new UploadResponse(id, topic.Title, added, updated, changes.Count - added - updated,
            topic.Weeks.Count, topic.Weeks.Sum(w => w.Days.Count), existing.Count > 0);
    }

    // File một-chủ-đề thay thế toàn bộ nội dung cũ của chủ đề đó (tiến độ học giữ nguyên).
    private async Task<UploadResponse> UploadSingleAsync(string text)
    {
        var (id, files) = SingleFile.Convert(text);
        var existing = await repository.GetAsync(id);
        if (existing.Count > 0 && !existing.ContainsKey(SingleFile.SourceName))
            throw new BadRequestException("Đã có chủ đề trùng tên. Hãy đổi tên ở dòng '# ...' đầu file.");

        Topic topic;
        try { topic = ContentLoader.LoadTopic(id, files); }
        catch (FormatException e) { throw new BadRequestException(e.Message); }

        if (catalog.All.Any(t => t.Id != id && string.Equals(t.Title, topic.Title, StringComparison.OrdinalIgnoreCase)))
            throw new BadRequestException("Đã có chủ đề trùng tên. Hãy đổi tên ở dòng '# ...' đầu file.");

        await repository.SaveAsync(id, files, replace: true);
        await ReloadAsync();
        var days = topic.Weeks.Sum(w => w.Days.Count);
        return new UploadResponse(id, topic.Title, 0, 0, 0, topic.Weeks.Count, days, existing.Count > 0);
    }

    public async Task<(byte[] Content, string ContentType, string FileName)> ExportAsync(string topicId)
    {
        var files = await repository.GetAsync(topicId);
        if (files.Count == 0) throw new NotFoundException();
        if (files.TryGetValue(SingleFile.SourceName, out var source))
            return (Encoding.UTF8.GetBytes(source), "text/markdown; charset=utf-8", $"{topicId}.md");

        using var buffer = new MemoryStream();
        using (var zip = new ZipArchive(buffer, ZipArchiveMode.Create, leaveOpen: true))
        {
            foreach (var (path, body) in files.OrderBy(f => f.Key, StringComparer.Ordinal))
            {
                await using var writer = new StreamWriter(zip.CreateEntry($"{topicId}/{path}").Open(), new UTF8Encoding(false));
                await writer.WriteAsync(body);
            }
        }
        return (buffer.ToArray(), "application/zip", $"{topicId}.zip");
    }

    public async Task DeleteAsync(string topicId)
    {
        if (!await repository.DeleteTopicAsync(topicId)) throw new NotFoundException();
        await catalog.ReloadAsync();
    }

    // Bài vừa đưa lên có thể là chủ đề mà lịch sử học của bản cũ đang chờ
    private async Task ReloadAsync()
    {
        await catalog.ReloadAsync();
        await upgrade.RunAsync();
    }

    // File lẻ "day-005.md" được ghép vào đúng tuần đang chứa nó.
    private static string Resolve(string path, Dictionary<string, string> existing)
    {
        if (UploadReader.IsContentPath(path)) return path;
        if (!path.Contains('/'))
        {
            var matches = existing.Keys.Where(p => p.EndsWith("/" + path)).ToList();
            if (matches.Count == 1) return matches[0];
            if (matches.Count > 1)
                throw new BadRequestException($"{path}: có nhiều tuần cùng tên file này. Hãy upload zip giữ thư mục week-NN.");
        }
        throw new BadRequestException($"{path}: tên hoặc vị trí file không đúng quy ước (ví dụ week-01/day-001.md).");
    }
}
