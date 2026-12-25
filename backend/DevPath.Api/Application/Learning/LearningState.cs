using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Learning;

/// <summary>Trạng thái học của một chủ đề: các chặng, các lần thi và tiến độ từng ngày.</summary>
public record LearningState(List<Node> Nodes, List<Attempt> Attempts, Dictionary<int, Progress> Progress)
{
    /// <summary>Các tuần đã học xong mọi bài.</summary>
    public HashSet<int> LearnedWeeks() => Nodes.Where(n => n.Type == "day").GroupBy(n => n.Week)
        .Where(g => g.All(n => n.Status == "done")).Select(g => g.Key).ToHashSet();

    /// <summary>Số của lần thi kế tiếp: lớn nhất + 1, không đếm số dòng (bản sao lưu có thể thiếu một lần ở giữa).</summary>
    public int NextAttempt(string quizId) => Attempts.Where(a => a.QuizId == quizId).Select(a => a.AttemptNo).DefaultIfEmpty(0).Max() + 1;
}
