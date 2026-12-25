using DevPath.Application.Library.Response;

namespace DevPath.Application.Library;

public interface ILibraryService
{
    Task<List<LibraryTopicResponse>> GetAllAsync();
    Task<UploadResponse> UploadAsync(IReadOnlyList<UploadFile> files, string? topicId);
    Task<(byte[] Content, string ContentType, string FileName)> ExportAsync(string topicId);
    Task DeleteAsync(string topicId);
}
