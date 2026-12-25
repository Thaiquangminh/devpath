namespace DevPath.Api.Application.Study.Request;

public record AddCardRequest(string? TopicId, int Day, string? Front, string? Back, DateOnly Today);

public record ReviewCardRequest(bool Correct, DateOnly Today);

public record AddHighlightRequest(string? Quote, int Occurrence, string? Color);
