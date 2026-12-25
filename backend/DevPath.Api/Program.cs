using System.Security.Claims;
using System.Threading.RateLimiting;
using DevPath.Api.Application;
using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Quizzes;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.DatabaseContext;
using DevPath.Api.Exceptions;
using DevPath.Api.Extensions;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.DataProtection.KeyManagement;
using Microsoft.Extensions.Options;
using Npgsql;

var builder = WebApplication.CreateBuilder(args);
// File riêng trên máy để dán khóa API (không đưa lên git): xem .gitignore
builder.Configuration.AddJsonFile("appsettings.Local.json", optional: true, reloadOnChange: false);

// Mọi lệnh ghi phải có header X-DevPath (chống trang web khác gửi lệnh thay người dùng)
builder.Services.AddControllers(o => o.Filters.Add<RequireAppHeaderAttribute>())
    .AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new CleanStringConverter()));
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<BaseExceptionHandler>();
// BaseExceptionHandler tự ghi log lỗi lạ; tắt log mặc định vì nó coi cả lỗi nghiệp vụ (403, 409…) là sự cố
builder.Logging.AddFilter("Microsoft.AspNetCore.Diagnostics.ExceptionHandlerMiddleware", LogLevel.None);
builder.Services.AddResponseCompression(o => o.EnableForHttps = true);
builder.Services.AddHttpContextAccessor();
builder.Services.AddDevPathServices(builder.Configuration);

// Khóa ký cookie lưu trong database: khởi động lại hay chạy Docker đều không bị đăng xuất
builder.Services.AddDataProtection().SetApplicationName("DevPath");
builder.Services.AddSingleton<IConfigureOptions<KeyManagementOptions>>(sp => new ConfigureOptions<KeyManagementOptions>(o =>
    o.XmlRepository = new DatabaseKeyRepository(sp.GetRequiredService<NpgsqlDataSource>())));

builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme).AddCookie(o =>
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
        if (user.IsAdmin != principal.IsInRole(AuthNames.Admin))   // vừa được nhận quyền admin
        {
            var identity = new ClaimsIdentity(principal.Claims.Where(x => x.Type != ClaimTypes.Role), principal.Identity!.AuthenticationType);
            if (user.IsAdmin) identity.AddClaim(new Claim(ClaimTypes.Role, AuthNames.Admin));
            c.ReplacePrincipal(new ClaimsPrincipal(identity));
            c.ShouldRenew = true;
        }
    };
});
// Mặc định mọi API đều cần đăng nhập; chỗ nào không cần thì ghi [AllowAnonymous]
builder.Services.AddAuthorizationBuilder()
    .SetFallbackPolicy(new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build());

// Đăng nhập, đăng ký, đổi/xóa mật khẩu: tối đa 20 lần mỗi phút cho mỗi địa chỉ IP (mọi người dùng cùng máy chung một IP)
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.AddPolicy(AuthNames.RateLimit, c => RateLimitPartition.GetFixedWindowLimiter(c.Connection.RemoteIpAddress?.ToString() ?? "",
        _ => new FixedWindowRateLimiterOptions { PermitLimit = 20, Window = TimeSpan.FromMinutes(1) }));
});

var app = builder.Build();
await app.Services.GetRequiredService<DatabaseInitializer>().InitAsync();
var seedDir = Path.GetFullPath(builder.Configuration["ContentDir"] ?? "../../content", builder.Environment.ContentRootPath);
await app.Services.GetRequiredService<ContentSeeder>().SeedAsync(seedDir);
await app.Services.GetRequiredService<ITopicCatalog>().ReloadAsync();
await app.Services.GetRequiredService<QuestionIdUpgrade>().RunAsync();

app.UseSecurityHeaders();
app.UseExceptionHandler();
app.UseResponseCompression();
app.UseSpaFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapControllers();
app.MapSpaFallback();
app.Run();
