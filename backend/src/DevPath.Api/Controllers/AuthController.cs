using System.Security.Claims;
using DevPath.Api.Auth;
using DevPath.Application.Auth;
using DevPath.Application.Auth.Request;
using DevPath.Application.Auth.Response;
using DevPath.Application.Common.Exceptions;
using DevPath.Domain.Auth;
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
    private const int MaxAvatarBytes = 1024 * 1024;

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

    /// <summary>Đăng xuất mọi thiết bị khác; thiết bị này được cấp cookie mới.</summary>
    [HttpPost("logout-others")]
    public async Task<IActionResult> LogoutOthers()
    {
        await RenewAsync(await service.LogoutEverywhereAsync());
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
        await RenewAsync(user);
        return service.ToResponse(user);
    }

    /// <summary>Đổi hoặc gỡ email. Email mới nhận link xác minh.</summary>
    [HttpPut("email")]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<UserResponse> Email(EmailRequest request) => service.ToResponse(await service.ChangeEmailAsync(request));

    [HttpPost("email/resend")]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<IActionResult> ResendVerification() { await service.ResendVerificationAsync(); return NoContent(); }

    /// <summary>Mở link trong email ở máy nào cũng được, nên không cần đăng nhập.</summary>
    [HttpPost("email/verify")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<IActionResult> VerifyEmail(TokenRequest request) { await service.VerifyEmailAsync(request); return NoContent(); }

    [HttpPost("password/forgot")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<IActionResult> ForgotPassword(ForgotPasswordRequest request) { await service.ForgotPasswordAsync(request); return NoContent(); }

    [HttpPost("password/reset")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<IActionResult> ResetPassword(ResetPasswordRequest request) { await service.ResetPasswordAsync(request); return NoContent(); }

    [HttpPut("avatar")]
    [RequestSizeLimit(MaxAvatarBytes + 8 * 1024)]
    public async Task<UserResponse> SetAvatar([FromForm] IFormFile? file)
    {
        if (file is null) throw new BadRequestException("Hãy chọn một ảnh.");
        if (file.Length > MaxAvatarBytes) throw new BadRequestException("Ảnh quá lớn (tối đa 1 MB).");
        using var buffer = new MemoryStream();
        await file.CopyToAsync(buffer);
        return service.ToResponse(await service.SetAvatarAsync(buffer.ToArray()));
    }

    [HttpDelete("avatar")]
    public async Task<UserResponse> RemoveAvatar() => service.ToResponse(await service.RemoveAvatarAsync());

    /// <summary>Ảnh đại diện của một người. Địa chỉ kèm ?v= số phiên bản, nên trình duyệt được nhớ lâu.</summary>
    [HttpGet("/api/users/{id:int}/avatar")]
    public async Task<IActionResult> Avatar(int id)
    {
        var (type, data) = await service.GetAvatarAsync(id);
        Response.Headers.CacheControl = "private, max-age=31536000, immutable";
        return File(data, type);
    }

    [HttpDelete("account")]
    [EnableRateLimiting(AuthNames.RateLimit)]
    public async Task<IActionResult> Delete(DeleteAccountRequest request)
    {
        await service.DeleteAccountAsync(request);
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return NoContent();
    }

    /// <summary>Cấp cookie mới cho thiết bị này, giữ lựa chọn "ghi nhớ" lúc đăng nhập.</summary>
    private async Task RenewAsync(User user)
    {
        var session = await HttpContext.AuthenticateAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        await SignInAsync(user, session.Properties?.IsPersistent ?? false);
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
