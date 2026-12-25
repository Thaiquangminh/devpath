using DevPath.Api.Auth;
using DevPath.Application.Social;
using DevPath.Application.Social.Request;
using DevPath.Application.Social.Response;
using DevPath.Domain.Social;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/chats")]
public class ChatsController(IChatService service) : ControllerBase
{
    [HttpGet]
    public Task<List<ChatResponse>> Get() => service.ChatsAsync();

    [HttpGet("unread")]
    public Task<UnreadResponse> Unread() => service.UnreadAsync();

    [HttpGet("{peer:int}/messages")]
    public Task<List<ChatMessage>> Messages(int peer, long? before, long? after) => service.MessagesAsync(peer, before, after);

    [HttpPost("{peer:int}/messages")]
    [EnableRateLimiting(AuthNames.SocialLimit)]
    public Task<ChatMessage> Send(int peer, MessageRequest request) => service.SendAsync(peer, request.Body);

    [HttpPut("{peer:int}/read")]
    public async Task<IActionResult> Read(int peer, ReadRequest request) { await service.ReadAsync(peer, request.UpTo); return NoContent(); }

    [HttpPost("{peer:int}/typing")]
    [EnableRateLimiting(AuthNames.SocialLimit)]
    public async Task<IActionResult> Typing(int peer) { await service.TypingAsync(peer); return NoContent(); }
}
