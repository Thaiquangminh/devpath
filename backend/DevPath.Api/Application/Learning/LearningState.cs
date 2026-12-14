using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Learning;

/// <summary>Trạng thái học của một chủ đề: các chặng, các lần thi và tiến độ từng ngày.</summary>
public record LearningState(List<Node> Nodes, List<Attempt> Attempts, Dictionary<int, Progress> Progress);
