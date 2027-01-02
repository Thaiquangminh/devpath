namespace DevPath.Application.Backup;

/// <summary>
/// Toàn bộ dữ liệu học (không gồm bài học): tiến độ, các lần thi, nhật ký học, thẻ, highlight và phần tiếng Anh.
/// Các trường sau Activity là tùy chọn để file sao lưu cũ vẫn khôi phục được (thiếu trường nào thì giữ nguyên dữ liệu đó).
/// </summary>
public record BackupData(string App, int Version, DateTime ExportedAt,
    List<BackupProgress> Progress, List<BackupAttempt> Attempts, List<BackupActivity> Activity,
    List<BackupCard>? Cards = null, List<BackupHighlight>? Highlights = null,
    List<BackupVocab>? Vocab = null, List<BackupEnglishLog>? EnglishLog = null, List<BackupEnglishTest>? EnglishTests = null,
    List<BackupToeicAttempt>? Toeic = null,
    List<BackupReviewCard>? ReviewCards = null, List<BackupMockAttempt>? MockAttempts = null,
    List<BackupEnglishMistake>? EnglishMistakes = null,
    List<BackupIeltsAttempt>? Ielts = null);

public record BackupProgress(string TopicId, int Day, bool Theory, bool Practice, string Note, bool Bookmarked, DateTime UpdatedAt);

/// <param name="Wrong">Id các câu sai. File của bản cũ không có: sau khi khôi phục, server chấm lại từ Answers.</param>
public record BackupAttempt(string TopicId, string QuizId, int AttemptNo, int Score, int Total, bool Passed,
    Dictionary<string, int> Answers, DateTime CreatedAt, List<string>? Wrong = null);

/// <summary>Lịch ôn một câu hỏi. LastCorrect null: ghi bởi bản cũ, chưa biết lần ôn cuối đúng hay sai.</summary>
public record BackupReviewCard(string TopicId, string QuestionId, int Box, DateOnly Due, bool? LastCorrect, DateTime ReviewedAt, string? Memory = null);

public record BackupMockAttempt(string TopicId, int Seed, int Score, int Total, int Seconds, List<BackupMockWeek> ByWeek, DateTime CreatedAt);

/// <summary>Trùng dạng JSON với MockWeekScore đang lưu trong cột by_week.</summary>
public record BackupMockWeek(int Week, string Title, int Correct, int Total);

public record BackupActivity(string TopicId, string Kind, string Ref, DateTime CreatedAt);

/// <summary>Thẻ ghi nhớ và highlight có thể thiếu trong bản sao lưu cũ; thiếu thì khi khôi phục giữ nguyên dữ liệu hiện có.</summary>
public record BackupCard(string TopicId, int Day, string Front, string Back, int? Box, DateOnly Due, DateTime CreatedAt, string? Memory = null);

public record BackupHighlight(string TopicId, int Day, string Quote, int Occurrence, string Color, DateTime CreatedAt);

/// <summary>Từ vựng tiếng Anh của người học, kèm lịch ôn.</summary>
public record BackupVocab(string Word, string Pos, string Meaning, string Example, string Source, int? Box, DateOnly Due, DateTime CreatedAt, string? Memory = null);

public record BackupEnglishLog(string Kind, string Ref, int Score, DateTime CreatedAt);

public record BackupEnglishTest(int Seed, int Score, int Total, int VocabScore, int VocabTotal, int GrammarScore, int GrammarTotal,
    int ReadingScore, int ReadingTotal, int ListeningScore, int ListeningTotal, int Seconds, DateTime CreatedAt);

/// <summary>Câu tiếng Anh từng làm sai và lịch ôn.</summary>
public record BackupEnglishMistake(string Source, string Ref, int Box, DateOnly Due, bool LastCorrect, int WrongCount, DateTime ReviewedAt, string? Memory = null);

/// <summary>Một lần làm đề TOEIC. Listening/Reading là số câu đúng của cả phần (null khi luyện từng Part).</summary>
public record BackupToeicAttempt(string Token, string TestId, string Mode, int Score, int Total, int? Listening, int? Reading,
    List<DevPath.Domain.English.ToeicPartScore> Parts, Dictionary<string, int> Answers, int Seconds, DateTime CreatedAt);

/// <summary>Một lần làm đề IELTS (Listening hoặc Reading), đáp án đánh theo số câu.</summary>
public record BackupIeltsAttempt(string Token, string TestId, string Mode, int Score, int Total, Dictionary<string, string> Answers, int Seconds, DateTime CreatedAt);
