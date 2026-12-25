using System.Text.Json;
using DevPath.Api.Models.English;

namespace DevPath.Api.Data.English;

/// <summary>Nội dung tiếng Anh có sẵn, nạp một lần từ thư mục content/english (sửa file rồi khởi động lại là có hiệu lực).</summary>
public interface IEnglishCatalog
{
    IReadOnlyList<Deck> Decks { get; }
    IReadOnlyList<Passage> Passages { get; }
    IReadOnlyList<GrammarUnit> Grammar { get; }
    IReadOnlyList<DictationSet> Dictation { get; }
    /// <summary>Các đề TOEIC (thư mục toeic/, mỗi đề một file), xếp theo tên file.</summary>
    IReadOnlyList<ToeicTest> Toeic { get; }
}

public sealed class EnglishCatalog : IEnglishCatalog
{
    private static readonly JsonSerializerOptions Options = new() { PropertyNameCaseInsensitive = true };

    public IReadOnlyList<Deck> Decks { get; }
    public IReadOnlyList<Passage> Passages { get; }
    public IReadOnlyList<GrammarUnit> Grammar { get; }
    public IReadOnlyList<DictationSet> Dictation { get; }
    public IReadOnlyList<ToeicTest> Toeic { get; }

    public EnglishCatalog(IConfiguration configuration, IWebHostEnvironment environment, ILogger<EnglishCatalog> log)
    {
        var root = Path.Combine(Path.GetFullPath(configuration["ContentDir"] ?? "../../content", environment.ContentRootPath), "english");
        Decks = Load<Deck>(Path.Combine(root, "vocab.json"), log);
        Passages = Load<Passage>(Path.Combine(root, "reading.json"), log);
        Grammar = Load<GrammarUnit>(Path.Combine(root, "grammar.json"), log);
        Dictation = Load<DictationSet>(Path.Combine(root, "dictation.json"), log);
        Toeic = LoadToeic(Path.Combine(root, "toeic"), log);
    }

    private static List<ToeicTest> LoadToeic(string dir, ILogger log)
    {
        if (!Directory.Exists(dir)) return [];
        var tests = new List<ToeicTest>();
        foreach (var path in Directory.GetFiles(dir, "*.json").Order(StringComparer.Ordinal))
        {
            try
            {
                var test = JsonSerializer.Deserialize<ToeicTest>(File.ReadAllText(path), Options);
                var problem = test is null ? "file rỗng" : Problem(test);
                if (problem is null && tests.All(t => t.Id != test!.Id)) tests.Add(test!);
                else log.LogError("Bỏ qua đề {Path}: {Problem}", path, problem ?? "trùng id");
            }
            catch (JsonException e) { log.LogError(e, "File {Path} sai định dạng", path); }
        }
        return tests;
    }

    /// <summary>Kiểm tra đề: đánh số câu không trùng, đáp án nằm trong các lựa chọn, Part 1–7 hợp lệ.</summary>
    private static string? Problem(ToeicTest test)
    {
        if (string.IsNullOrWhiteSpace(test.Id) || test.Groups is null || test.Groups.Count == 0) return "thiếu id hoặc câu hỏi";
        var nums = new HashSet<int>();
        foreach (var g in test.Groups)
        {
            if (g.Part is < 1 or > 7 || g.Questions is null || g.Questions.Count == 0) return $"nhóm {g.Id} sai Part hoặc không có câu";
            foreach (var q in g.Questions)
            {
                if (!nums.Add(q.Num)) return $"trùng câu {q.Num}";
                if (q.Options is null || q.Options.Count < 3 || q.Answer < 0 || q.Answer >= q.Options.Count) return $"câu {q.Num} sai đáp án";
            }
        }
        return null;
    }

    private static List<T> Load<T>(string path, ILogger log)
    {
        if (!File.Exists(path)) { log.LogWarning("Không thấy {Path}; phần này của tiếng Anh sẽ trống.", path); return []; }
        try { return JsonSerializer.Deserialize<List<T>>(File.ReadAllText(path), Options) ?? []; }
        catch (JsonException e) { log.LogError(e, "File {Path} sai định dạng", path); return []; }
    }
}
