using DevPath.Domain.English;

namespace DevPath.Application.English.Response;

public record IeltsSummaryResponse(string Id, string Title, string Description, int Attempts, double? BestListening, double? BestReading, List<IeltsDrillResponse> Drills);

/// <summary>Một lượt luyện theo dạng: các câu dạng <c>Kind</c> của một phần, làm bằng chế độ <c>Mode</c>.</summary>
public record IeltsDrillResponse(string Mode, string Title, string Kind, int Questions);

public record IeltsQuestionResponse(int Num, string Text, List<string>? Options);

public record IeltsGroupResponse(string Instruction, string? Title, List<string>? Options, List<IeltsQuestionResponse> Questions);

/// <summary>Một phần nghe (<c>Lines</c>) hoặc một bài đọc (<c>Paragraphs</c>).</summary>
public record IeltsSectionResponse(string Id, string Title, string? Intro, List<ToeicLine>? Lines, List<string>? Paragraphs, List<IeltsGroupResponse> Groups);

public record IeltsExamResponse(string Id, string Title, string Mode, int? Minutes, List<IeltsSectionResponse> Sections);

public record IeltsPapersResponse(string Id, string Title, List<IeltsWritingTask> Writing, IeltsSpeaking Speaking);

public record IeltsAnswer(int Num, string Text, string Chosen, string Correct, bool Right, string Explain);

public record IeltsResultResponse(long Id, string TestId, string Title, string Mode, int Score, int Total, double? Band,
    List<IeltsAnswer> Answers, List<IeltsSectionResponse> Sections, int Seconds, DateTime CreatedAt);

public record IeltsHistoryItem(long Id, string TestId, string Title, string Mode, int Score, int Total, double? Band, int Seconds, DateTime CreatedAt);

public record IeltsCriterion(string Id, string Name, double Band, string Comment);

public record IeltsFeedbackResponse(double Band, int Words, List<IeltsCriterion> Criteria, string Summary, List<WritingFix> Fixes, string Improved);
