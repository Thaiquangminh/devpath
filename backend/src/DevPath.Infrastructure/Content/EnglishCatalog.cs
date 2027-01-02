using System.Text.Json;
using DevPath.Application.Abstractions.Content;
using DevPath.Domain.English;
using Microsoft.Extensions.Logging;

namespace DevPath.Infrastructure.Content;

public sealed class EnglishCatalog : IEnglishCatalog
{
    private static readonly JsonSerializerOptions Options = new() { PropertyNameCaseInsensitive = true };

    public IReadOnlyList<Deck> Decks { get; }
    public IReadOnlyList<Passage> Passages { get; }
    public IReadOnlyList<GrammarUnit> Grammar { get; }
    public IReadOnlyList<DictationSet> Dictation { get; }
    public IReadOnlyList<WritingPrompt> Writing { get; }
    public IReadOnlyList<ToeicTest> Toeic { get; }
    public IReadOnlyList<IeltsTest> Ielts { get; }

    public EnglishCatalog(ContentFolder folder, ILogger<EnglishCatalog> log)
    {
        var root = Path.Combine(folder.Path, "english");
        Decks = Load<Deck>(Path.Combine(root, "vocab.json"), log);
        Passages = Load<Passage>(Path.Combine(root, "reading.json"), log);
        Grammar = Load<GrammarUnit>(Path.Combine(root, "grammar.json"), log);
        Dictation = Load<DictationSet>(Path.Combine(root, "dictation.json"), log);
        Writing = Load<WritingPrompt>(Path.Combine(root, "writing.json"), log);
        Toeic = LoadTests<ToeicTest>(Path.Combine(root, "toeic"), t => t.Id, Problem, log);
        Ielts = LoadTests<IeltsTest>(Path.Combine(root, "ielts"), t => t.Id, Problem, log);
    }

    /// <summary>Mỗi đề một file; đề sai thì bỏ qua và ghi lỗi, không chặn server.</summary>
    private static List<T> LoadTests<T>(string dir, Func<T, string> id, Func<T, string?> check, ILogger log) where T : class
    {
        if (!Directory.Exists(dir)) return [];
        var tests = new List<T>();
        foreach (var path in Directory.GetFiles(dir, "*.json").Order(StringComparer.Ordinal))
        {
            try
            {
                var test = JsonSerializer.Deserialize<T>(File.ReadAllText(path), Options);
                var problem = test is null ? "file rỗng" : check(test);
                if (problem is null && tests.All(t => id(t) != id(test!))) tests.Add(test!);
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

    /// <summary>Kiểm tra đề IELTS: đủ phần, số câu không trùng trong mỗi bài thi, đáp án hợp lệ.</summary>
    private static string? Problem(IeltsTest test)
    {
        if (string.IsNullOrWhiteSpace(test.Id) || test.Listening is not { Count: > 0 } || test.Reading is not { Count: > 0 }
            || test.Writing is null || test.Speaking is not { Part1: not null, Part2: not null, Part3: not null }) return "thiếu id hoặc thiếu phần thi";
        if (test.Listening.Any(p => p.Lines is not { Count: > 0 })) return "phần nghe thiếu lời thoại";
        if (test.Reading.Any(p => p.Paragraphs is not { Count: > 0 })) return "bài đọc trống";
        foreach (var paper in new[] { test.Listening.SelectMany(p => p.Groups ?? []), test.Reading.SelectMany(p => p.Groups ?? []) })
        {
            var nums = new HashSet<int>();
            foreach (var g in paper)
            {
                if (g.Questions is not { Count: > 0 }) return $"nhóm \"{g.Instruction}\" không có câu";
                foreach (var q in g.Questions)
                {
                    if (!nums.Add(q.Num)) return $"trùng câu {q.Num}";
                    if (q.Accept is not { Count: > 0 } || ((q.Options ?? g.Options) is { } options && !options.Contains(q.Accept[0]))) return $"câu {q.Num} sai đáp án";
                }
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
