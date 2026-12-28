using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Quizzes.Response;

public record QuizResponse(string Title, int AttemptNo, bool TestOut, int PassPercent, bool Done, Exam? Exam,
    List<QuestionResponse> Questions, List<Attempt> History);

/// <summary>Không chứa đáp án đúng: chỉ trả sau khi nộp.</summary>
public record QuestionResponse(string Id, string Text, List<string> Options, string Body = "");
