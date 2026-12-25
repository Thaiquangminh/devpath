using System.Security.Claims;
using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Auth.Request;
using DevPath.Api.Application.Auth.Response;
using DevPath.Api.Models.Auth;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController(IAuthService service) : ControllerBase
{
    [HttpGet("me")]
    [AllowAnonymous]
    public Task<AuthStateResponse> Me() =>
        service.StateAsync(int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : null);

    [HttpPost("register")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<UserResponse> Register(RegisterRequest request)
    {
        var user = await service.RegisterAsync(request);
        await SignInAsync(user, remember: true);
        return service.ToResponse(user);
    }

    [HttpPost("login")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<UserResponse> Login(LoginRequest request)
    {
        var user = await service.LoginAsync(request);
        await SignInAsync(user, request.Remember);
        return service.ToResponse(user);
    }

    [HttpPost("logout")]
    [AllowAnonymous]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return NoContent();
    }

    [HttpPut("profile")]
    public async Task<UserResponse> Profile(ProfileRequest request) => service.ToResponse(await service.UpdateProfileAsync(request));

    /// <summary>Đổi mật khẩu: các phiên khác bị đăng xuất, phiên này được cấp cookie mới.</summary>
    [HttpPut("password")]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<UserResponse> Password(PasswordRequest request)
    {
        var user = await service.ChangePasswordAsync(request);
        // Giữ lựa chọn "ghi nhớ" lúc đăng nhập
        var session = await HttpContext.AuthenticateAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        await SignInAsync(user, session.Properties?.IsPersistent ?? false);
        return service.ToResponse(user);
    }

    [HttpDelete("account")]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<IActionResult> Delete(DeleteAccountRequest request)
    {
        await service.DeleteAccountAsync(request);
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return NoContent();
    }

    private Task SignInAsync(User user, bool remember)
    {
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, user.Id.ToString()),
            new(ClaimTypes.Name, user.Username),
            new(AuthNames.Stamp, user.SessionStamp.ToString()),
        };
        if (user.IsAdmin) claims.Add(new Claim(ClaimTypes.Role, AuthNames.Admin));
        var principal = new ClaimsPrincipal(new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme));
        return HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, principal,
            new AuthenticationProperties { IsPersistent = remember });
    }
}
