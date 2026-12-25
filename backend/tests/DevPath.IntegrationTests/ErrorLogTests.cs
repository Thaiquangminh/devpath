using System.Collections.Concurrent;
using System.Net;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Tests.Support;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace DevPath.IntegrationTests;

/// <summary>Log chỉ báo lỗi khi có sự cố thật, để sự cố không bị chìm giữa các lần gõ sai mật khẩu.</summary>
[Collection(ApiCollection.Name)]
public class ErrorLogTests(ApiFixture api)
{
    [DbFact]
    public async Task Loi_nghiep_vu_khong_ghi_log_loi_con_loi_la_thi_co()
    {
        var log = new ErrorLog();
        await using var server = api.WithSettings().WithWebHostBuilder(b => b.ConfigureTestServices(s =>
        {
            s.AddSingleton<ILoggerProvider>(log);
            s.AddScoped<IVocabRepository>(_ => throw new InvalidOperationException("kho từ hỏng"));
        }));
        var user = api.Anonymous(server);
        Assert.Equal(HttpStatusCode.Unauthorized, await user.Status(HttpMethod.Post, "/api/auth/login", new { username = "khong-co", password = "sai-mat-khau" }));
        await user.Ok(HttpMethod.Post, "/api/auth/register", new { username = user.Username, displayName = "Log", password = Client.Password });
        Assert.Equal(HttpStatusCode.NotFound, await user.Status(HttpMethod.Get, "/api/topics/khong-co"));
        Assert.Empty(log.Errors);

        Assert.Equal(HttpStatusCode.InternalServerError, await user.Status(HttpMethod.Get, "/api/english/vocab?today=" + DateTime.UtcNow.ToString("yyyy-MM-dd")));
        var error = Assert.Single(log.Errors);
        Assert.Contains("/api/english/vocab", error);
        Assert.Contains("kho từ hỏng", error);
    }

    private sealed class ErrorLog : ILoggerProvider, ILogger
    {
        public ConcurrentQueue<string> Errors { get; } = new();
        public ILogger CreateLogger(string categoryName) => this;
        public IDisposable? BeginScope<TState>(TState state) where TState : notnull => null;
        public bool IsEnabled(LogLevel logLevel) => logLevel >= LogLevel.Error;
        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter)
        {
            if (IsEnabled(logLevel)) Errors.Enqueue($"{formatter(state, exception)} {exception?.Message}");
        }
        public void Dispose() { }
    }
}
