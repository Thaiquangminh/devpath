namespace DevPath.Domain.English;

// ===== Đề thi IELTS Academic (content/english/ielts/*.json) =====

/// <summary>
/// Một câu Listening hoặc Reading. Có lựa chọn (của câu hoặc của nhóm) thì <c>Accept</c> là đúng một lựa chọn;
/// không có thì là câu điền từ, <c>Accept</c> liệt kê các cách viết được tính đúng.
/// </summary>
public record IeltsQuestion(int Num, string Text, List<string>? Options, List<string> Accept, string Explain);

/// <summary>Nhóm câu chung một yêu cầu. <c>Options</c> là danh sách lựa chọn dùng chung (TRUE/FALSE, danh sách tiêu đề…).</summary>
public record IeltsGroup(string Instruction, string? Title, List<string>? Options, List<IeltsQuestion> Questions);

public record IeltsListeningPart(string Id, string Title, string Intro, List<ToeicLine> Lines, List<IeltsGroup> Groups);

public record IeltsPassage(string Id, string Title, List<string> Paragraphs, List<IeltsGroup> Groups);

public record IeltsWritingTask(int Task, string Title, string Prompt, ToeicGraphic? Table, int MinWords, int Minutes, string? Sample = null);

public record IeltsCueCard(string Topic, List<string> Points);

public record IeltsSpeaking(List<string> Part1, IeltsCueCard Part2, List<string> Part3);

public record IeltsTest(string Id, string Title, string Description, List<IeltsListeningPart> Listening, List<IeltsPassage> Reading,
    List<IeltsWritingTask> Writing, IeltsSpeaking Speaking);

// ===== Bài làm của người dùng (bảng ielts_attempts) =====

/// <summary>Một lần làm Listening hoặc Reading. <c>Mode</c>: listening, reading, l1–l4, r1–r3; đáp án đánh theo số câu.</summary>
public record IeltsAttempt(long Id, string TestId, string Mode, int Score, int Total, Dictionary<string, string> Answers, int Seconds, DateTime CreatedAt);
