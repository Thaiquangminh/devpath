using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Social.Response;
using DevPath.Domain.Social;

namespace DevPath.Application.Social;

/// <summary>Tìm người, theo dõi, chặn. Không bao giờ trả tên đăng nhập của người khác.</summary>
public sealed class PeopleService(ISocialRepository social, IUserRepository users, LiveHub hub, ICurrentUser user) : IPeopleService
{
    private const int MaxFound = 30, MaxListed = 500, MaxQuery = 50;

    public async Task<List<PersonResponse>> ListAsync(PeopleList list, string? query)
    {
        var text = (query ?? "").Replace("\0", "").Trim();   // PostgreSQL không nhận \0
        if (text.Length > MaxQuery) text = text[..MaxQuery];
        return (await social.ListAsync(user.Id, list, text, list == PeopleList.Discover ? MaxFound : MaxListed)).Select(ToResponse).ToList();
    }

    public async Task<PersonResponse> GetAsync(int id) => ToResponse(await FindAsync(id));

    public async Task<PersonResponse> FollowAsync(int id)
    {
        var person = await FindAsync(id);
        if (person.Blocked) throw new ForbiddenException("Bạn đang chặn người này. Bỏ chặn rồi mới theo dõi được.");
        if (person.BlockedMe) throw new ForbiddenException("Không theo dõi được người này.");
        if (await social.FollowAsync(user.Id, id) && await users.GetAsync(user.Id) is { } me)
            hub.Send(id, new LiveEvent("follow", new { id = me.Id, name = me.DisplayName }));
        return await GetAsync(id);
    }

    public Task<PersonResponse> UnfollowAsync(int id) => ChangeAsync(id, social.UnfollowAsync);
    public Task<PersonResponse> BlockAsync(int id) => ChangeAsync(id, social.BlockAsync);
    public Task<PersonResponse> UnblockAsync(int id) => ChangeAsync(id, social.UnblockAsync);

    private async Task<PersonResponse> ChangeAsync(int id, Func<int, int, Task> change)
    {
        await FindAsync(id);
        await change(user.Id, id);
        return await GetAsync(id);
    }

    private async Task<Person> FindAsync(int id)
    {
        if (id == user.Id) throw new BadRequestException("Đây là tài khoản của bạn.");
        return await social.FindAsync(user.Id, id) ?? throw new NotFoundException();
    }

    private PersonResponse ToResponse(Person p)
    {
        var open = !p.Blocked && !p.BlockedMe;
        return new(p.Id, p.DisplayName, p.Bio, p.Avatar, p.Following, p.FollowsMe, p.Blocked, open, open && hub.IsOnline(p.Id), p.Followers);
    }
}
