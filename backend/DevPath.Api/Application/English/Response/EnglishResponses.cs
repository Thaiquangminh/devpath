using DevPath.Api.Models.English;

namespace DevPath.Api.Application.English.Response;

// Từ vựng
public record VocabResponse(long Id, string Word, string Pos, string Meaning, string Example, string Source, int? Box, DateOnly Due, DateTime CreatedAt);
public record VocabListResponse(List<VocabResponse> Words, int Due);
public record DeckSummaryResponse(string Id, string Title, string Level, string Description, string Group, int Words, int Added);
public record DeckWordResponse(string Word, string Pos, string Meaning, string Example, bool Added);
public record DeckResponse(string Id, string Title, string Level, string Description, string Group, List<DeckWordResponse> Words);

// Bài đọc
public record PassageSummaryResponse(string Id, string Title, string Level, int Words, int Questions, int? BestReading, int? BestQuiz);
public record PassageQuestionResponse(string Id, string Text, List<string> Options);
public record PassageResponse(string Id, string Title, string Level, string Text, List<PassageQuestionResponse> Questions);
public record PassageAnswer(string Id, int Chosen, int Correct, string Explain);
public record PassageResultResponse(int Score, int Total, List<PassageAnswer> Results);

// Ngữ pháp
public record GrammarUnitSummaryResponse(string Id, string Title, string Level, string Summary, int Exercises, int? Best, int Attempts);
public record GrammarRuleResponse(string Title, string Text, List<string> Examples);
public record GrammarExerciseResponse(string Id, string Type, string Text, List<string>? Options);
public record GrammarUnitResponse(string Id, string Title, string Level, string Summary, List<GrammarRuleResponse> Rules, List<GrammarExerciseResponse> Exercises);
public record GrammarAnswer(string Id, bool Correct, string Given, string Expected, string Explain);
public record GrammarResultResponse(int Score, int Total, List<GrammarAnswer> Results);

// Nghe chép và nói theo
public record DictationSummaryResponse(string Id, string Title, string Level, int Sentences, int? BestDictation, int? BestShadowing);
public record DictationSetResponse(string Id, string Title, string Level, List<string> Sentences);

// Thi thử
/// <param name="Audio">Câu để trình duyệt đọc to (phần nghe); null với câu không cần nghe.</param>
public record TestQuestionResponse(string Id, string Text, List<string> Options, string? Audio);
public record TestPartResponse(string Kind, string Title, string? Passage, List<TestQuestionResponse> Questions);
public record TestStartResponse(int Seed, int Minutes, List<TestPartResponse> Parts);
public record TestAnswer(string Id, int Chosen, int Correct, string Explain);
public record TestPartResult(string Kind, string Title, int Score, int Total);
public record TestResultResponse(int Score, int Total, int Percent, List<TestPartResult> Parts, List<TestAnswer> Results);
public record TestHistoryItem(long Id, int Percent, int Score, int Total, List<TestPartResult> Parts, int Seconds, DateTime CreatedAt);

// TOEIC
/// <param name="BestTotal">Điểm cao nhất (thang 990) của các lần thi đầy đủ; null nếu chưa thi đầy đủ.</param>
public record ToeicSummaryResponse(string Id, string Title, string Description, int Questions, int Attempts, int? BestTotal, int? BestListening, int? BestReading, DateTime? LastAt);
public record ToeicQuestionResponse(int Num, string? Text, List<string> Options);
public record ToeicGroupResponse(string Id, int Part, string? Intro, string? Scene, List<ToeicLine>? Lines, List<ToeicText>? Texts, ToeicGraphic? Graphic, List<ToeicQuestionResponse> Questions);
/// <param name="Minutes">Thời gian làm phần này; null khi luyện từng Part (đồng hồ đếm lên, không giới hạn).</param>
public record ToeicSectionResponse(string Kind, int? Minutes, List<ToeicGroupResponse> Groups);
/// <param name="Timed">True khi thi như thật (đầy đủ, chỉ nghe, chỉ đọc): phần nghe phát liền một mạch, phần đọc đếm ngược và tự nộp.</param>
public record ToeicExamResponse(string Id, string Title, string Mode, bool Timed, List<ToeicSectionResponse> Sections);
public record ToeicAnswer(int Num, int Chosen, int Correct, string Explain);
/// <param name="Listening">Số câu đúng phần nghe khi làm đủ phần nghe; null khi luyện từng Part.</param>
/// <param name="ListeningScaled">Điểm ước tính thang 5–495.</param>
public record ToeicResultResponse(long Id, string TestId, string Title, string Mode, int Score, int Total, int? Listening, int? Reading,
    int? ListeningScaled, int? ReadingScaled, int? TotalScaled, List<ToeicPartScore> Parts, List<ToeicAnswer> Answers, int Seconds, DateTime CreatedAt);
public record ToeicHistoryItem(long Id, string TestId, string Title, string Mode, int Score, int Total, int? ListeningScaled, int? ReadingScaled, int? TotalScaled, int Seconds, DateTime CreatedAt);

// Tổng kết và tiến bộ
public record EnglishSummaryResponse(int Words, int Due, int Streak, int TodayActions, Dictionary<string, int> Last30, int AverageReading);
/// <param name="Score">Điểm trung bình 10 lần gần nhất (0–100); null nếu chưa luyện.</param>
public record SkillResponse(string Id, string Name, int? Score, int Count);
public record WordStatsResponse(int Total, int New, int Learning, int Known, List<int> AddedByWeek);
public record TestPoint(DateTime At, int Percent, int Vocab, int Grammar, int Reading, int Listening);
public record ProgressResponse(int Streak, int LongestStreak, int ActiveDays, Dictionary<string, int> Days, List<SkillResponse> Skills, WordStatsResponse Words, List<TestPoint> Tests, Dictionary<string, int> Counts);

// Trợ lý
public record DefineResponse(string Word, string Pos, string Meaning, string Example);
public record Correction(string Said, string Better, string Why);
public record ChatResponse(string Reply, string Vi, List<Correction> Corrections, string Tip);
public record ScenarioResponse(string Id, string Title, string Description);
public record ReportWord(string Word, string Meaning);
/// <summary>Tổng kết buổi nói: điểm 1–10 cho từng mặt, nhận xét bằng tiếng Việt, từ nên học.</summary>
public record TalkReportResponse(int Fluency, int Grammar, int Vocabulary, string Summary, List<string> Strengths, List<string> Improve, List<ReportWord> Words);
