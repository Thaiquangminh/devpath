namespace DevPath.Api.Models.English;

// ===== Đề thi TOEIC (content/english/toeic/*.json) =====

/// <summary>Một câu nói trong phần nghe. <c>S</c> là người nói: M, W (giọng nam, nữ), M2, W2 khi hội thoại có ba người.</summary>
public record ToeicLine(string S, string T);

/// <summary>
/// Một văn bản của phần đọc (email, thông báo, quảng cáo…). <c>Body</c> có thể chứa chỗ trống <c>[[131]]</c> (Part 6)
/// hoặc vị trí chèn câu <c>[1]</c>–<c>[4]</c> (Part 7).
/// </summary>
public record ToeicText(string Kind, string? Title, string Body);

/// <summary>Bảng đi kèm câu hỏi "Look at the graphic" ở Part 3–4.</summary>
public record ToeicGraphic(string Title, List<string> Columns, List<List<string>> Rows);

/// <summary>Một câu hỏi. Part 1–2 thì đáp án được đọc to; Part 2 có cả câu hỏi đọc to trong <c>Text</c>.</summary>
public record ToeicQuestion(int Num, string? Text, List<string> Options, int Answer, string Explain);

/// <summary>
/// Nhóm câu dùng chung một đoạn nghe hoặc đọc. Part 1: <c>Scene</c> mô tả bức ảnh; Part 2: mỗi nhóm một câu;
/// Part 3–4: <c>Lines</c> là lời thoại; Part 6–7: <c>Texts</c> là văn bản.
/// </summary>
public record ToeicGroup(string Id, int Part, string? Intro, string? Scene, List<ToeicLine>? Lines, List<ToeicText>? Texts,
    ToeicGraphic? Graphic, List<ToeicQuestion> Questions);

/// <summary>Đề đầy đủ 200 câu: Listening 1–100 (Part 1–4), Reading 101–200 (Part 5–7).</summary>
public record ToeicTest(string Id, string Title, string Description, List<ToeicGroup> Groups);

// ===== Bài làm của người dùng (bảng toeic_attempts) =====

public record ToeicPartScore(int Part, int Score, int Total);

/// <summary>
/// Một lần làm đề. <c>Listening</c>/<c>Reading</c> là số câu đúng của cả phần, chỉ có khi lần làm gồm đủ phần đó
/// (thi đầy đủ, chỉ nghe, chỉ đọc); luyện từng Part thì null. Điểm quy đổi tính lại khi đọc ra.
/// </summary>
public record ToeicAttempt(long Id, string TestId, string Mode, int Score, int Total, int? Listening, int? Reading,
    List<ToeicPartScore> Parts, Dictionary<string, int> Answers, int Seconds, DateTime CreatedAt);
