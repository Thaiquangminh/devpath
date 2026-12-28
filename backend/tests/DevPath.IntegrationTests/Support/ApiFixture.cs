using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Abstractions.Email;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;

namespace DevPath.Tests.Support;

[CollectionDefinition(Name)]
public sealed class ApiCollection : ICollectionFixture<ApiFixture>
{
    public const string Name = "api";
}

/// <summary>
/// Chạy cả ứng dụng (routing, cookie, filter, SQL) với database test và chủ đề mẫu. Thư mục gốc là thư mục tạm,
/// nên không đọc appsettings.Local.json, và trợ lý AI là bản giả: test không bao giờ gọi ra ngoài.
/// </summary>
public sealed class ApiFixture : IAsyncLifetime
{
    private readonly string root = Directory.CreateTempSubdirectory("miu-tests-").FullName;
    private TestDatabase? database;
    private WebApplicationFactory<Program>? factory;
    public string ConnectionString => database!.ConnectionString;
    private int nextUser;

    public FakeAi Ai { get; } = new();
    public FakeOutbox Mail { get; } = new();
    /// <summary>Người đăng ký đầu tiên, được cấp quyền quản trị bằng SQL như ngoài đời.</summary>
    public Client Admin { get; private set; } = null!;
    /// <summary>Quyền của người đầu tiên ngay sau khi đăng ký, trước khi sửa DB.</summary>
    public bool FirstUserWasAdmin { get; private set; }

    public async Task InitializeAsync()
    {
        if (!TestDatabase.Available) return;   // mọi [DbFact] đều bị bỏ qua
        database = await TestDatabase.StartAsync();
        foreach (var (path, body) in Sample.Files())
        {
            var file = Path.Combine(root, "content", Sample.TopicId, path);
            Directory.CreateDirectory(Path.GetDirectoryName(file)!);
            await File.WriteAllTextAsync(file, body);
        }
        foreach (var (path, body) in Sample.English())
        {
            var file = Path.Combine(root, "content", "english", path);
            Directory.CreateDirectory(Path.GetDirectoryName(file)!);
            await File.WriteAllTextAsync(file, body);
        }
        Directory.CreateDirectory(Path.Combine(root, "wwwroot"));
        await File.WriteAllTextAsync(Path.Combine(root, "wwwroot", "index.html"), "<html><script>var a=1</script></html>");
        factory = new WebApplicationFactory<Program>().WithWebHostBuilder(b =>
        {
            b.UseContentRoot(root);
            b.UseSetting("ConnectionStrings:Default", database.ConnectionString);
            b.UseSetting("ContentDir", Path.Combine(root, "content"));
            b.ConfigureTestServices(s =>
            {
                s.AddSingleton(NpgsqlDataSource.Create(database.ConnectionString));   // chắc chắn không chạm database khác
                s.AddSingleton<IAiClient>(Ai);
                s.AddSingleton<IEmailOutbox>(Mail);
                s.AddSingleton<IStartupFilter, FakeIpFilter>();
            });
        });
        Admin = await RegisterAsync();
        FirstUserWasAdmin = (bool)(await Admin.Get("/api/auth/me"))["user"]!["isAdmin"]!;
        await SetAdminAsync(Admin, true);
    }

    public T Service<T>() where T : notnull => factory!.Services.GetRequiredService<T>();

    public async Task DisposeAsync()
    {
        if (factory is not null) await factory.DisposeAsync();
        if (database is not null) await database.DisposeAsync();
        Directory.Delete(root, true);
    }

    /// <summary>Thêm một server trên cùng database nhưng khác cấu hình.</summary>
    public WebApplicationFactory<Program> WithSettings(params (string Key, string Value)[] settings) =>
        factory!.WithWebHostBuilder(b => { foreach (var (key, value) in settings) b.UseSetting(key, value); });

    /// <summary>Cấp hoặc thu quyền quản trị: chỉ có một cách là sửa DB.</summary>
    public Task SetAdminAsync(Client client, bool value) =>
        Sql($"UPDATE users SET is_admin = {(value ? "true" : "false")} WHERE username = '{client.Username}'");

    /// <summary>Chạy SQL thẳng vào database test.</summary>
    public async Task<object?> Sql(string sql)
    {
        await using var cmd = Service<NpgsqlDataSource>().CreateCommand(sql);
        return await cmd.ExecuteScalarAsync();
    }

    /// <summary>Trình duyệt mới, chưa đăng nhập. Mỗi client một IP riêng để giới hạn đăng nhập không ảnh hưởng test khác.</summary>
    public Client Anonymous(WebApplicationFactory<Program>? server = null)
    {
        var http = (server ?? factory!).CreateClient(new WebApplicationFactoryClientOptions { AllowAutoRedirect = false });
        var n = Interlocked.Increment(ref nextUser);
        http.DefaultRequestHeaders.Add("X-Test-Ip", $"10.0.{n / 250}.{n % 250 + 1}");
        http.DefaultRequestHeaders.Add("X-DevPath", "1");
        return new Client(http, $"nguoi{n}");
    }

    public async Task<Client> RegisterAsync()
    {
        var client = Anonymous();
        await client.Ok(HttpMethod.Post, "/api/auth/register", new { username = client.Username, displayName = client.Username, password = Client.Password });
        return client;
    }

    private sealed class FakeIpFilter : IStartupFilter
    {
        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.Use((c, n) =>
            {
                if (IPAddress.TryParse(c.Request.Headers["X-Test-Ip"], out var ip)) c.Connection.RemoteIpAddress = ip;
                return n(c);
            });
            next(app);
        };
    }
}

/// <summary>Hộp thư đi giả: giữ thư lại để test đọc link.</summary>
public sealed class FakeOutbox : IEmailOutbox
{
    private readonly System.Collections.Concurrent.ConcurrentQueue<EmailMessage> sent = new();
    public bool Enabled { get; set; } = true;
    public void Send(EmailMessage message) => sent.Enqueue(message);
    public List<EmailMessage> To(string email) => sent.Where(m => m.To == email).ToList();
    /// <summary>Mã trong thư mới nhất có link <paramref name="path"/>.</summary>
    public string Token(string email, string path) =>
        System.Text.RegularExpressions.Regex.Match(To(email).Last(m => m.Text.Contains($"/{path}#")).Text, $"/{path}#([0-9a-f]+)").Groups[1].Value;
}

public sealed class FakeAi : IAiClient
{
    public string Reply { get; set; } = "{}";
    public string LastPrompt { get; private set; } = "";
    public bool Enabled => true;
    public string Model => "giả";
    public Task<string> CompleteAsync(string system, string user, int maxTokens, CancellationToken cancellationToken) 
    {
        LastPrompt = user;
        return Task.FromResult(Reply);
    }

    /// <summary>Các lượt đã gửi ở lần gọi StreamAsync gần nhất.</summary>
    public IReadOnlyList<AiTurn> LastTurns { get; private set; } = [];
    /// <summary>Khác null: ném lỗi này sau khi đã gửi được <see cref="Reply"/>.</summary>
    public Exception? BreakAfterReply { get; set; }

    /// <summary>Trả <see cref="Reply"/> thành từng từ. Reply rỗng thì không gửi đoạn nào.</summary>
    public async IAsyncEnumerable<string> StreamAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, [System.Runtime.CompilerServices.EnumeratorCancellation] CancellationToken cancellationToken)
    {
        LastTurns = turns;
        LastPrompt = turns[^1].Text;
        await Task.Yield();
        foreach (var word in Reply.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select((w, i) => i == 0 ? w : $" {w}")) yield return word;
        if (BreakAfterReply is { } e) throw e;
    }
}

/// <summary>Một người dùng (giữ cookie) gọi API.</summary>
public sealed class Client(HttpClient http, string username)
{
    public const string Password = "mat-khau-test";
    public string Username => username;
    public HttpClient Http => http;
    public static string Today => DateTime.UtcNow.ToString("yyyy-MM-dd");
    private const string Topic = $"/api/topics/{Sample.TopicId}";

    public Task<HttpResponseMessage> Send(HttpMethod method, string url, object? body = null) =>
        http.SendAsync(new HttpRequestMessage(method, url) { Content = body is null ? null : JsonContent.Create(body) });

    public async Task<HttpStatusCode> Status(HttpMethod method, string url, object? body = null) => (await Send(method, url, body)).StatusCode;

    public async Task<JsonNode?> Ok(HttpMethod method, string url, object? body = null)
    {
        var response = await Send(method, url, body);
        var text = await response.Content.ReadAsStringAsync();
        Assert.True(response.IsSuccessStatusCode, $"{method} {url} → {(int)response.StatusCode} {text}");
        return text.Length == 0 ? null : JsonNode.Parse(text);
    }

    public async Task<JsonNode> Get(string url) => (await Ok(HttpMethod.Get, url))!;

    public Task FinishDay(int day) => Ok(HttpMethod.Put, $"{Topic}/days/{day}/progress", new { theory = true, practice = true });

    /// <summary>Lấy đề rồi nộp với đúng <paramref name="right"/> câu.</summary>
    public async Task<JsonNode> TakeQuiz(string quizId, int right)
    {
        var quiz = await Get($"{Topic}/quizzes/{quizId}");
        return (await Ok(HttpMethod.Post, $"{Topic}/quizzes/{quizId}", new { attemptNo = (int)quiz["attemptNo"]!, answers = Answers(quiz, right) }))!;
    }

    public static Dictionary<string, int> Answers(JsonNode quiz, int right) => quiz["questions"]!.AsArray()
        .Select((q, i) => ((string)q!["id"]!, q["options"]!.AsArray().ToList().FindIndex(o => ((string)o!).StartsWith("Đúng") == i < right)))
        .ToDictionary(x => x.Item1, x => x.Item2);
}
