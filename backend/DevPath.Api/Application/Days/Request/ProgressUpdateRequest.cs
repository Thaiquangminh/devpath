namespace DevPath.Api.Application.Days.Request;

public record ProgressUpdateRequest(bool? Theory, bool? Practice, string? Note, bool? Bookmarked = null);
