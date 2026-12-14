using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Topics.Response;

public record TopicDetailResponse(string Id, string Title, string Description,
    List<WeekResponse> Weeks, Dictionary<string, int> Best);

public record WeekResponse(int Number, string Title, string Focus, List<Node> Nodes);
