namespace DevPath.Domain.English;

// ===== Nội dung có sẵn (đọc từ content/english/*.json) =====

/// <summary>Từ trong bộ từ vựng có sẵn (vocab.json).</summary>
public record DeckWord(string Word, string Pos, string Meaning, string Example);

/// <summary>Bộ từ có sẵn. <c>Group</c> gom các bộ cùng nhóm (ví dụ "TOEIC: Tài chính") để trang Từ vựng hiện theo nhóm.</summary>
public record Deck(string Id, string Title, string Level, string Description, List<DeckWord> Words, string? Group = null);

public record PassageQuestion(string Id, string Text, List<string> Options, int Correct, string Explain);

/// <summary>Bài đọc (reading.json).</summary>
public record Passage(string Id, string Title, string Level, string Text, List<PassageQuestion> Questions);

public record GrammarRule(string Title, string Text, List<string> Examples);

/// <summary>
/// Bài tập ngữ pháp. <c>Type</c> = "choice": chọn một trong <c>Options</c>, đáp án ở <c>Correct</c>;
/// "gap": gõ vào chỗ trống, chấp nhận mọi cách viết trong <c>Answers</c>.
/// </summary>
public record GrammarExercise(string Id, string Type, string Text, List<string>? Options, int Correct, List<string>? Answers, string Explain);

/// <summary>Chủ điểm ngữ pháp (grammar.json).</summary>
public record GrammarUnit(string Id, string Title, string Level, string Summary, List<GrammarRule> Rules, List<GrammarExercise> Exercises, string? Group = null);

/// <summary>Bộ câu nghe chép và nói theo (dictation.json).</summary>
public record DictationSet(string Id, string Title, string Level, List<string> Sentences);

/// <summary>Đề luyện viết (writing.json). <c>Situation</c> là tình huống bằng tiếng Việt, <c>Task</c> là yêu cầu bằng tiếng Anh, <c>Sample</c> là bài mẫu.</summary>
public record WritingPrompt(string Id, string Title, string Level, string Kind, string Situation, string Task, int MinWords, int MaxWords, List<string> Hints, string Sample);

// ===== Dữ liệu của người dùng =====

/// <summary>Từ trong danh sách học của người dùng, có lịch ôn ngắt quãng.</summary>
public record VocabWord(long Id, string Word, string Pos, string Meaning, string Example, string Source, int? Box, DateOnly Due, DateTime CreatedAt, string? Memory = null);

/// <summary>Nhật ký học tiếng Anh (bảng english_log) đã gộp sẵn. Điểm 0–100.</summary>
/// <param name="Days">Số việc của từng ngày, theo giờ người dùng.</param>
/// <param name="Kinds">Từng loại: tổng số lần và tối đa 10 điểm gần nhất (mới trước).</param>
public record LogDigest(Dictionary<DateOnly, int> Days, Dictionary<string, (int Count, int[] Recent)> Kinds);

/// <summary>Điểm tốt nhất và số lần làm theo (loại, mục).</summary>
public record BestScores(Dictionary<(string Kind, string Ref), (int Best, int Count)> Items)
{
    public int? Score(string kind, string reference) => Items.TryGetValue((kind, reference), out var x) ? x.Best : null;
    public int Count(string kind, string reference) => Items.GetValueOrDefault((kind, reference)).Count;
}

/// <summary>Điểm một phần của bài thi thử.</summary>
public record PartScore(int Score, int Total);

/// <summary>Một lần thi thử tiếng Anh (bảng english_tests).</summary>
public record EnglishTestAttempt(long Id, int Seed, int Score, int Total, PartScore Vocab, PartScore Grammar, PartScore Reading, PartScore Listening, int Seconds, DateTime CreatedAt);

/// <summary>Tên các loại hoạt động ghi vào english_log.</summary>
public static class LogKind
{
    public const string Review = "review", VocabQuiz = "vocab-quiz", Read = "read", Passage = "passage", Talk = "talk",
        Grammar = "grammar", Dictation = "dictation", Shadowing = "shadowing", Test = "test", Toeic = "toeic", Mistake = "mistake", Writing = "writing",
        Ielts = "ielts", IeltsWriting = "ielts-writing", IeltsSpeaking = "ielts-speaking";
}
