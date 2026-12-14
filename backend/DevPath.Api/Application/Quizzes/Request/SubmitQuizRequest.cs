namespace DevPath.Api.Application.Quizzes.Request;

public record SubmitQuizRequest(int AttemptNo, Dictionary<string, int>? Answers);
