using DevPath.Application.Quizzes.Response;
using DevPath.Domain.Study;

namespace DevPath.Application.Mock.Response;

public record MockWeekResponse(int Number, string Title, int Questions);

public record MockOptionsResponse(List<MockWeekResponse> Weeks, List<MockAttempt> History);

public record MockStartResponse(int Seed, int Minutes, List<QuestionResponse> Questions);

public record MockWeekScore(int Week, string Title, int Correct, int Total);

public record MockResultResponse(int Score, int Total, int Percent, bool TimedOut, List<MockWeekScore> ByWeek, List<AnswerResultResponse> Results);
