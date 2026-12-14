using DevPath.Api.Application.Library.Response;

namespace DevPath.Api.Application.Library;

public interface ILibraryService
{
    Task<List<LibraryTopicResponse>> GetAllAsync();
    Task<UploadResponse> UploadAsync(IReadOnlyList<IFormFile> files, string? topicId);
    Task<(byte[] Content, string ContentType, string FileName)> ExportAsync(string topicId);
    Task DeleteAsync(string topicId);
}
