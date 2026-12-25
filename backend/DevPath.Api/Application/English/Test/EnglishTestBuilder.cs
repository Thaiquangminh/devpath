using DevPath.Api.Data.English;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.English.Test;

public record BuiltQuestion(string Id, string Text, List<string> Options, int Correct, string Explain, string? Audio);
public record BuiltPart(string Kind, string Title, string? Passage, List<BuiltQuestion> Questions);

/// <summary>
/// Dựng đề thi thử tiếng Anh gồm 4 phần: từ vựng, ngữ pháp, đọc hiểu, nghe. Cùng seed luôn ra cùng một đề
/// (miễn nội dung trong content/english không đổi) nên server không cần lưu đề.
/// </summary>
public static class EnglishTestBuilder
{
    public const int Minutes = 20, VocabCount = 8, GrammarCount = 8, ListeningCount = 4;

    public static List<BuiltPart> Build(IEnglishCatalog catalog, int seed)
    {
        var random = new Random(seed);
        var parts = new List<BuiltPart> { Vocab(catalog, random), Grammar(catalog, random), Reading(catalog, random), Listening(catalog, random) };
        return parts.Where(p => p.Questions.Count > 0).ToList();
    }

    /// <summary>Nửa số câu: cho từ, chọn nghĩa. Nửa còn lại: cho nghĩa, chọn từ. Đáp án nhiễu ưu tiên cùng từ loại.</summary>
    private static BuiltPart Vocab(IEnglishCatalog catalog, Random random)
    {
        var words = catalog.Decks.SelectMany(d => d.Words).GroupBy(w => w.Word.ToLowerInvariant()).Select(g => g.First()).ToList();
        var questions = new List<BuiltQuestion>();
        if (words.Count >= 4)
        {
            var picked = words.OrderBy(_ => random.Next()).Take(VocabCount).ToList();
            for (var i = 0; i < picked.Count; i++)
            {
                var w = picked[i];
                var reverse = i % 2 == 1;
                var others = words.Where(x => x.Word != w.Word && x.Meaning != w.Meaning)
                    .Select(x => (x, k: (x.Pos == w.Pos ? 0 : 1, random.Next()))).OrderBy(t => t.k).Select(t => t.x)
                    .DistinctBy(x => x.Meaning).Take(3).ToList();
                var correct = reverse ? w.Word : w.Meaning;
                var (options, index) = ShuffledQuestion.Shuffle([correct, .. others.Select(o => reverse ? o.Word : o.Meaning)], 0, random);
                var text = reverse ? $"Từ nào có nghĩa “{w.Meaning}”?" : $"“{w.Word}” ({w.Pos}) nghĩa là gì?";
                questions.Add(new($"v{i + 1}", text, options, index, $"{w.Word}: {w.Meaning}. Ví dụ: {w.Example}", null));
            }
        }
        return new("vocab", "Từ vựng", null, questions);
    }

    private static BuiltPart Grammar(IEnglishCatalog catalog, Random random)
    {
        var pool = catalog.Grammar.SelectMany(u => u.Exercises).Where(e => e.Type == "choice" && e.Options is { Count: >= 2 }).ToList();
        var questions = pool.OrderBy(_ => random.Next()).Take(GrammarCount).Select((e, i) =>
        {
            var (options, index) = ShuffledQuestion.Shuffle(e.Options!, e.Correct, random);
            return new BuiltQuestion($"g{i + 1}", e.Text, options, index, e.Explain, null);
        }).ToList();
        return new("grammar", "Ngữ pháp", null, questions);
    }

    private static BuiltPart Reading(IEnglishCatalog catalog, Random random)
    {
        if (catalog.Passages.Count == 0) return new("reading", "Đọc hiểu", null, []);
        var p = catalog.Passages[random.Next(catalog.Passages.Count)];
        return new("reading", $"Đọc hiểu: {p.Title}", p.Text,
            p.Questions.Select((q, i) => new BuiltQuestion($"r{i + 1}", q.Text, q.Options, q.Correct, q.Explain, null)).ToList());
    }

    /// <summary>Nghe một câu, chọn từ còn thiếu. Đáp án nhiễu là những từ trông và nghe gần giống (cùng chữ đầu, cùng đuôi, dài tương đương).</summary>
    private static BuiltPart Listening(IEnglishCatalog catalog, Random random)
    {
        var sentences = catalog.Dictation.SelectMany(s => s.Sentences).Distinct().ToList();
        var vocabulary = sentences.SelectMany(s => s.Split(' ')).Select(Clean).Where(w => w.Length >= 3)
            .GroupBy(w => w.ToLowerInvariant()).Select(g => g.First()).ToList();
        var questions = new List<BuiltQuestion>();
        foreach (var sentence in sentences.OrderBy(_ => random.Next()))
        {
            if (questions.Count == ListeningCount) break;
            var tokens = sentence.Split(' ');
            // Bỏ từ có gạch nối hay số ở giữa (self-discipline): không khoét thành chỗ trống được
            var candidates = Enumerable.Range(1, Math.Max(0, tokens.Length - 1)).Where(i => Clean(tokens[i]) is { Length: >= 4 } word && tokens[i].Contains(word)).ToList();
            if (candidates.Count == 0) continue;
            var at = candidates[random.Next(candidates.Count)];
            var target = Clean(tokens[at]);
            var distractors = vocabulary.Where(w => !w.Equals(target, StringComparison.OrdinalIgnoreCase) && Math.Abs(w.Length - target.Length) <= 2)
                .Select(w => (w, k: (-Similarity(w, target), random.Next()))).OrderBy(t => t.k).Select(t => t.w).Take(3).ToList();
            if (distractors.Count < 3) continue;
            var gapped = string.Join(' ', tokens.Select((t, i) => i == at ? t.Replace(target, "_____") : t));
            var (options, index) = ShuffledQuestion.Shuffle([target, .. distractors], 0, random);
            questions.Add(new($"l{questions.Count + 1}", $"Nghe rồi chọn từ còn thiếu: {gapped}", options, index, $"Câu đầy đủ: “{sentence}”", sentence));
        }
        return new("listening", "Nghe", null, questions);
    }

    private static int Similarity(string a, string b)
    {
        a = a.ToLowerInvariant(); b = b.ToLowerInvariant();
        var score = 0;
        if (a[0] == b[0]) score += 2;
        if (a.Length >= 2 && b.Length >= 2 && a[^2..] == b[^2..]) score += 2;
        if (Math.Abs(a.Length - b.Length) <= 1) score += 1;
        return score;
    }

    private static string Clean(string token) => new(token.Where(c => char.IsLetter(c) || c == '\'').ToArray());
}
