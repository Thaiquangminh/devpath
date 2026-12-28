using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Days.Response;

/// <param name="Day">Không kèm trắc nghiệm (<c>Day.Quiz</c> để trống), vì trong đó có đáp án.</param>
/// <param name="Quiz">Null nếu bài chưa có trắc nghiệm.</param>
public record DayResponse(Day Day, Progress Progress, Node Node, Node? Next, DayQuizResponse? Quiz);

/// <param name="Best">Phần trăm cao nhất; null nếu chưa làm lần nào.</param>
public record DayQuizResponse(int Count, int? Best, bool Passed);
