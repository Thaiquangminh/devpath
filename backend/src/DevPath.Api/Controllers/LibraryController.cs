using DevPath.Api.Auth;
using DevPath.Application.Library;
using DevPath.Application.Library.Response;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/library")]
public class LibraryController(ILibraryService service) : ControllerBase
{
    [HttpGet]
    public Task<List<LibraryTopicResponse>> GetAll() => service.GetAllAsync();

    [HttpPost("upload")]
    [Authorize(Roles = AuthNames.Admin)]
    [RequestSizeLimit(20 * 1024 * 1024)]
    public Task<UploadResponse> Upload([FromForm] List<IFormFile> files, [FromForm] string? topicId) =>
        service.UploadAsync(files.Select(f => new UploadFile(f.FileName, f.OpenReadStream)).ToList(), topicId);

    /// <summary>Tải cả chủ đề. File có đáp án test và cả bài đang khóa nên chỉ dành cho quản trị viên.</summary>
    [HttpGet("{topicId}/download")]
    [Authorize(Roles = AuthNames.Admin)]
    public async Task<IActionResult> Download(string topicId)
    {
        var (content, type, name) = await service.ExportAsync(topicId);
        return File(content, type, name);
    }

    [HttpDelete("{topicId}")]
    [Authorize(Roles = AuthNames.Admin)]
    public async Task<IActionResult> Delete(string topicId)
    {
        await service.DeleteAsync(topicId);
        return NoContent();
    }
}
