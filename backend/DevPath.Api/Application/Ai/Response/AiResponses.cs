namespace DevPath.Api.Application.Ai.Response;

public record AiStatusResponse(bool Enabled, string Model);

public record AskResponse(string Answer);

/// <param name="Score">0–100; null nếu trợ lý không chấm được thành điểm.</param>
public record GradeResponse(int? Score, string Verdict, List<string> Good, List<string> Missing, string Advice);

public record CardDraftResponse(string Front, string Back);
