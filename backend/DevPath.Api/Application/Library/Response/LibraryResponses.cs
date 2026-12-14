namespace DevPath.Api.Application.Library.Response;

public record LibraryTopicResponse(string Id, string Title, string Status, int Weeks, int Days, bool Single);

public record UploadResponse(string TopicId, string Title, int Added, int Updated, int Unchanged, int Weeks, int Days, bool Existed);
