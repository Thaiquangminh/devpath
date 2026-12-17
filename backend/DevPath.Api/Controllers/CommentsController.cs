using DevPath.Api.Application.Comments;
using DevPath.Api.Application.Comments.Request;
using DevPath.Api.Application.Comments.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api")]
public class CommentsController(ICommentService service) : ControllerBase
{
    [HttpGet("topics/{topicId}/days/{day:int}/comments")]
    public Task<List<CommentResponse>> Get(string topicId, int day) => service.GetAsync(topicId, day);

    [HttpPost("topics/{topicId}/days/{day:int}/comments")]
    public Task<CommentResponse> Add(string topicId, int day, CommentRequest request) => service.AddAsync(topicId, day, request.Body);

    [HttpDelete("comments/{id:long}")]
    public async Task<IActionResult> Delete(long id)
    {
        await service.DeleteAsync(id);
        return NoContent();
    }
}
