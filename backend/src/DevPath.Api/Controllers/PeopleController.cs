using DevPath.Api.Auth;
using DevPath.Application.Social;
using DevPath.Application.Social.Response;
using DevPath.Domain.Social;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/people")]
public class PeopleController(IPeopleService service) : ControllerBase
{
    [HttpGet]
    public Task<List<PersonResponse>> Discover(string? q) => service.ListAsync(PeopleList.Discover, q);

    [HttpGet("following")]
    public Task<List<PersonResponse>> Following() => service.ListAsync(PeopleList.Following, null);

    [HttpGet("followers")]
    public Task<List<PersonResponse>> Followers() => service.ListAsync(PeopleList.Followers, null);

    [HttpGet("blocked")]
    public Task<List<PersonResponse>> Blocked() => service.ListAsync(PeopleList.Blocked, null);

    [HttpGet("{id:int}")]
    public Task<PersonResponse> Get(int id) => service.GetAsync(id);

    [HttpPut("{id:int}/follow")]
    [EnableRateLimiting(AuthNames.SocialLimit)]
    public Task<PersonResponse> Follow(int id) => service.FollowAsync(id);

    [HttpDelete("{id:int}/follow")]
    public Task<PersonResponse> Unfollow(int id) => service.UnfollowAsync(id);

    [HttpPut("{id:int}/block")]
    public Task<PersonResponse> Block(int id) => service.BlockAsync(id);

    [HttpDelete("{id:int}/block")]
    public Task<PersonResponse> Unblock(int id) => service.UnblockAsync(id);
}
