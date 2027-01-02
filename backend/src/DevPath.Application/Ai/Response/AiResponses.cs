namespace DevPath.Application.Ai.Response;

public record AiStatusResponse(bool Enabled, string Model);

public record AskResponse(string Answer);

/// <param name="Score">0–100; null nếu trợ lý không chấm được thành điểm.</param>
public record GradeResponse(int? Score, string Verdict, List<string> Good, List<string> Missing, string Advice, List<ReviewIssue>? Review = null);

/// <summary>Một góp ý về code trong bài làm, kiểu review PR. Severity: critical, major hoặc minor.</summary>
public record ReviewIssue(string Severity, string Where, string Problem, string Fix);

public record CardDraftResponse(string Front, string Back);
