namespace DevPath.Api.Application.Search.Response;

public record SearchHitResponse(string TopicId, string TopicTitle, int Week, int Day, string Title, string Snippet, bool Locked);
