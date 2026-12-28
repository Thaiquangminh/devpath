using System.Security.Claims;
using System.Threading.RateLimiting;
using DevPath.Api.Auth;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.DataProtection.KeyManagement;
using Microsoft.Extensions.Options;
using Npgsql;

namespace DevPath.Api.Extensions;

public static class AuthenticationExtensions
{
    /// <summary>Đăng nhập bằng cookie, mặc định mọi API đều cần đăng nhập, giới hạn số lần thử theo IP.</summary>
    public static IServiceCollection AddCookieLogin(this IServiceCollection services)
    {
        // Khóa ký cookie lưu trong database: khởi động lại hay chạy Docker đều không bị đăng xuất
        services.AddDataProtection().SetApplicationName("DevPath");
        services.AddSingleton<IConfigureOptions<KeyManagementOptions>>(sp => new ConfigureOptions<KeyManagementOptions>(o =>
            o.XmlRepository = new DatabaseKeyRepository(sp.GetRequiredService<NpgsqlDataSource>())));

        services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme).AddCookie(o =>
        {
            o.Cookie.Name = "devpath";
            o.Cookie.HttpOnly = true;
            o.Cookie.SameSite = SameSiteMode.Strict;
            o.ExpireTimeSpan = TimeSpan.FromDays(30);
            o.SlidingExpiration = true;
            // API trả mã lỗi thay vì chuyển hướng sang trang đăng nhập
            o.Events.OnRedirectToLogin = c => { c.Response.StatusCode = StatusCodes.Status401Unauthorized; return Task.CompletedTask; };
            o.Events.OnRedirectToAccessDenied = c => { c.Response.StatusCode = StatusCodes.Status403Forbidden; return Task.CompletedTask; };
            // Mỗi request kiểm tra lại: tài khoản đã bị xóa hoặc đã đổi mật khẩu thì phiên cũ hết hiệu lực
            o.Events.OnValidatePrincipal = async c =>
            {
                var principal = c.Principal!;
                var users = c.HttpContext.RequestServices.GetRequiredService<IUserRepository>();
                var user = int.TryParse(principal.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? await users.GetAsync(id) : null;
                if (user is null || principal.FindFirstValue(AuthNames.Stamp) != user.SessionStamp.ToString())
                {
                    c.RejectPrincipal();
                    await c.HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
                    return;
                }
                if (user.IsAdmin != principal.IsInRole(AuthNames.Admin))   // vừa được cấp hoặc bị thu quyền admin trong DB
                {
                    var identity = new ClaimsIdentity(principal.Claims.Where(x => x.Type != ClaimTypes.Role), principal.Identity!.AuthenticationType);
                    if (user.IsAdmin) identity.AddClaim(new Claim(ClaimTypes.Role, AuthNames.Admin));
                    c.ReplacePrincipal(new ClaimsPrincipal(identity));
                    c.ShouldRenew = true;
                }
            };
        });
        // Mặc định mọi API đều cần đăng nhập; chỗ nào không cần thì ghi [AllowAnonymous]
        services.AddAuthorizationBuilder()
            .SetFallbackPolicy(new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build());

        // Đăng nhập, đăng ký, đổi/xóa mật khẩu: tối đa 20 lần mỗi phút cho mỗi địa chỉ IP (mọi người dùng cùng máy chung một IP)
        services.AddRateLimiter(o =>
        {
            o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
            o.AddPolicy(AuthNames.RateLimit, c => RateLimitPartition.GetFixedWindowLimiter(c.Connection.RemoteIpAddress?.ToString() ?? "",
                _ => new FixedWindowRateLimiterOptions { PermitLimit = 20, Window = TimeSpan.FromMinutes(1) }));
            o.AddPolicy(AuthNames.SocialLimit, c => RateLimitPartition.GetFixedWindowLimiter(c.User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "",
                _ => new FixedWindowRateLimiterOptions { PermitLimit = 120, Window = TimeSpan.FromMinutes(1) }));
        });
        services.AddHttpContextAccessor();
        services.AddScoped<ICurrentUser, CurrentUser>();
        return services;
    }
}
