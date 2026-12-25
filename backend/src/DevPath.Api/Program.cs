using DevPath.Api.ExceptionHandling;
using DevPath.Api.Extensions;
using DevPath.Api.Filters;
using DevPath.Api.Live;
using DevPath.Api.Serialization;
using DevPath.Application;
using DevPath.Application.Abstractions.Content;
using DevPath.Application.Quizzes;
using DevPath.Infrastructure;
using DevPath.Infrastructure.Content;
using DevPath.Infrastructure.Persistence;
using Microsoft.AspNetCore.ResponseCompression;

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
builder.Services.AddResponseCompression(o =>
{
    o.EnableForHttps = true;
    o.MimeTypes = [.. ResponseCompressionDefaults.MimeTypes, "application/octet-stream"];   // file .data của khung SQL, 6 MB
});
builder.Services.AddApplication(builder.Configuration);
builder.Services.AddInfrastructure(builder.Configuration, builder.Environment.ContentRootPath);
builder.Services.AddCookieLogin();
builder.Services.AddScoped<LiveSocket>();

var app = builder.Build();
await app.Services.GetRequiredService<DatabaseInitializer>().InitAsync();
await app.Services.GetRequiredService<ContentSeeder>().SeedAsync();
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
app.UseWebSockets();   // kết nối /api/live
app.MapControllers();
app.MapSpaFallback();
app.Run();

/// <summary>Để test tích hợp (WebApplicationFactory) tìm được điểm vào.</summary>
public partial class Program;
