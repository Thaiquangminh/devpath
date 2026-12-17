using System.Security.Claims;
using DevPath.Api.Exceptions;

namespace DevPath.Api.Application.Auth;

public sealed class CurrentUser(IHttpContextAccessor accessor) : ICurrentUser
{
    public int Id => int.TryParse(accessor.HttpContext?.User.FindFirstValue(ClaimTypes.NameIdentifier), out var id)
        ? id : throw new UnauthorizedException();

    public bool IsAdmin => accessor.HttpContext?.User.IsInRole(AuthNames.Admin) == true;
}

public static class AuthNames
{
    public const string Admin = "admin";
    public const string Stamp = "devpath:stamp";
    public const string RateLimit = "auth";
}
