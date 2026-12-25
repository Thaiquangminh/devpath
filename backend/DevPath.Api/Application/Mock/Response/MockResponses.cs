using DevPath.Api.Application.Quizzes.Response;
using DevPath.Api.Models.Study;

namespace DevPath.Api.Application.Mock.Response;

public record MockWeekResponse(int Number, string Title, int Questions);

public record MockOptionsResponse(List<MockWeekResponse> Weeks, List<MockAttempt> History);

public record MockStartResponse(int Seed, int Minutes, List<QuestionResponse> Questions);

public record MockWeekScore(int Week, string Title, int Correct, int Total);

public record MockResultResponse(int Score, int Total, int Percent, bool TimedOut, List<MockWeekScore> ByWeek, List<AnswerResultResponse> Results);
