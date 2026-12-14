namespace DevPath.Api.Models.Learning;

public record Attempt(string QuizId, int Score, int Total, bool Passed, DateTime CreatedAt);
