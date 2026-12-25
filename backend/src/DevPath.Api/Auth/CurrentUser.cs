using System.Security.Claims;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;

namespace DevPath.Api.Auth;

public sealed class CurrentUser(IHttpContextAccessor accessor) : ICurrentUser
{
    public int Id => int.TryParse(accessor.HttpContext?.User.FindFirstValue(ClaimTypes.NameIdentifier), out var id)
        ? id : throw new UnauthorizedException();

    public bool IsAdmin => accessor.HttpContext?.User.IsInRole(AuthNames.Admin) == true;
}
