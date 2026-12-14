using DevPath.Api.Application.Library;
using DevPath.Api.Application.Library.Response;
using DevPath.Api.Exceptions;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/library")]
public class LibraryController(ILibraryService service) : ControllerBase
{
    [HttpGet]
    public Task<List<LibraryTopicResponse>> GetAll() => service.GetAllAsync();

    [HttpPost("upload")]
    [RequestSizeLimit(20 * 1024 * 1024)]
    public Task<UploadResponse> Upload([FromForm] List<IFormFile> files, [FromForm] string? topicId)
    {
        RequireAppHeader();
        return service.UploadAsync(files, topicId);
    }

    [HttpGet("{topicId}/download")]
    public async Task<IActionResult> Download(string topicId)
    {
        var (content, type, name) = await service.ExportAsync(topicId);
        return File(content, type, name);
    }

    [HttpDelete("{topicId}")]
    public async Task<IActionResult> Delete(string topicId)
    {
        RequireAppHeader();
        await service.DeleteAsync(topicId);
        return NoContent();
    }

    // App không có đăng nhập. Bắt buộc header riêng để trang web khác không gửi lệnh ghi vào localhost được
    // (trình duyệt sẽ chặn ở bước preflight vì server không bật CORS).
    private void RequireAppHeader()
    {
        if (Request.Headers["X-DevPath"] != "1") throw new BadRequestException("Yêu cầu không hợp lệ.");
    }
}
