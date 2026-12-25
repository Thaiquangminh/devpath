using DevPath.Domain.Learning;

namespace DevPath.Application.Topics.Response;

public record TopicSummaryResponse(string Id, string Title, string Description, string Status, int Total, int Done, int Weeks, Node? Next);
