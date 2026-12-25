using System.IO.Compression;
using System.Text;
using System.Text.RegularExpressions;
using DevPath.Api.Exceptions;

namespace DevPath.Api.Application.Library;

/// <summary>Đọc file người dùng gửi lên (zip hoặc .md/.sql lẻ) thành (đường dẫn → nội dung).</summary>
public static partial class UploadReader
{
    private const int MaxFiles = 3000;
    private const long MaxTotalBytes = 30 * 1024 * 1024;

    [GeneratedRegex(@"^(topic\.md|week-\d{2}/(week|quiz|big-exam|final-exam)\.md|week-\d{2}/day-\d{3}(\.(big|notebook)\.(task|answer)\.sql|\.md))$")]
    private static partial Regex ContentPath();

    public static bool IsContentPath(string path) => ContentPath().IsMatch(path);

    public record Result(string? FolderName, Dictionary<string, string> Files);

    public static async Task<Result> ReadAsync(IReadOnlyList<IFormFile> uploads)
    {
        if (uploads.Count == 0) throw new BadRequestException("Chưa chọn file nào.");
        var raw = new Dictionary<string, string>();
        long total = 0;

        async Task Add(string path, Stream stream)
        {
            // Đọc có giới hạn, không tin kích thước ghi trong zip
            using var buffer = new MemoryStream();
            var chunk = new byte[81920];
            int n;
            while ((n = await stream.ReadAsync(chunk)) > 0)
            {
                total += n;
                if (total > MaxTotalBytes) throw new BadRequestException("Nội dung quá lớn (tối đa 30 MB).");
                buffer.Write(chunk, 0, n);
            }
            if (raw.Count >= MaxFiles) throw new BadRequestException($"Quá nhiều file (tối đa {MaxFiles}).");
            // PostgreSQL không lưu được ký tự \0
            try { if (!raw.TryAdd(path, new UTF8Encoding(false, true).GetString(buffer.ToArray()).TrimStart('\uFEFF').Replace("\0", ""))) throw Duplicate(path); }
            catch (DecoderFallbackException) { throw new BadRequestException($"{path}: file phải lưu dạng UTF-8."); }
        }

        foreach (var upload in uploads)
        {
            if (upload.FileName.EndsWith(".zip", StringComparison.OrdinalIgnoreCase))
            {
                try
                {
                    using var zip = new ZipArchive(upload.OpenReadStream(), ZipArchiveMode.Read);
                    foreach (var entry in zip.Entries)
                    {
                        var path = entry.FullName.Replace('\\', '/');
                        if (path.EndsWith('/') || path.StartsWith("__MACOSX/") || entry.Name.StartsWith('.')) continue;
                        if (!path.EndsWith(".md") && !path.EndsWith(".sql")) continue;
                        await using var s = entry.Open();
                        await Add(path, s);
                    }
                }
                catch (Exception e) when (e is InvalidDataException or ArgumentException or IOException) { throw new BadRequestException($"{upload.FileName}: không phải file zip hợp lệ."); }
            }
            else
            {
                await using var s = upload.OpenReadStream();
                await Add(Path.GetFileName(upload.FileName), s);
            }
        }

        // Zip thường bọc trong một thư mục: lấy thư mục chứa topic.md làm gốc
        var root = raw.Keys.Where(p => p == "topic.md" || p.EndsWith("/topic.md")).OrderBy(p => p.Length)
            .Select(p => p[..^"topic.md".Length]).FirstOrDefault();
        if (root is null)
        {
            var week = raw.Keys.Select(p => Regex.Match(p, @"^(.*?)week-\d{2}/")).FirstOrDefault(m => m.Success);
            root = week?.Groups[1].Value ?? "";
        }
        if (raw.Keys.Count(p => p == "topic.md" || p.EndsWith("/topic.md")) > 1)
            throw new BadRequestException("Mỗi lần chỉ upload một chủ đề (zip có nhiều file topic.md).");

        var files = new Dictionary<string, string>();
        foreach (var (path, body) in raw)
        {
            var inside = path.StartsWith(root, StringComparison.Ordinal) ? path[root.Length..] : path;
            if (!files.TryAdd(inside, body)) throw Duplicate(inside);
        }
        var folder = root.TrimEnd('/').Split('/').Last();
        return new Result(folder.Length == 0 ? null : folder, files);
    }

    private static BadRequestException Duplicate(string path) => new($"{path}: có hai file cùng đường dẫn.");
}
