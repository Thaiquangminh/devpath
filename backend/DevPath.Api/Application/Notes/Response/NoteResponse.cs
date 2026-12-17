namespace DevPath.Api.Application.Notes.Response;

public record NoteResponse(string TopicId, string TopicTitle, int Week, int Day, string Title, string Note, bool Bookmarked, DateTime UpdatedAt);
