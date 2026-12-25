using DevPath.Application.Social.Response;
using DevPath.Domain.Social;

namespace DevPath.Application.Social;

public interface IPeopleService
{
    Task<List<PersonResponse>> ListAsync(PeopleList list, string? query);
    Task<PersonResponse> GetAsync(int id);
    Task<PersonResponse> FollowAsync(int id);
    Task<PersonResponse> UnfollowAsync(int id);
    Task<PersonResponse> BlockAsync(int id);
    Task<PersonResponse> UnblockAsync(int id);
}
