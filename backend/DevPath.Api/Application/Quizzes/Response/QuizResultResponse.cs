namespace DevPath.Api.Application.Quizzes.Response;

public record QuizResultResponse(int Score, int Total, bool Passed, List<AnswerResultResponse> Results);

public record AnswerResultResponse(string Id, int Chosen, int Correct, string Explain);
