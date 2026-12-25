using System.Diagnostics;

namespace DevPath.Tests.Support;

/// <summary>Test cần PostgreSQL thật. Tự bỏ qua khi máy không có Docker và cũng không đặt DEVPATH_TEST_DB.</summary>
public class DbFactAttribute : FactAttribute
{
    public DbFactAttribute()
    {
        if (!TestDatabase.Available) Skip = "Cần Docker đang chạy, hoặc biến DEVPATH_TEST_DB trỏ tới một database dành cho test.";
    }
}

/// <summary>
/// Lỗi đã biết, mô tả ở docs/review.md theo mã. Test ghi hành vi ĐÚNG nên hiện sẽ đỏ, vì vậy mặc định bỏ qua.
/// Chạy cả nhóm này: DEVPATH_KNOWN_BUGS=1. Sửa xong lỗi nào thì đổi [KnownBug] thành [Fact] hoặc [DbFact].
/// </summary>
public sealed class KnownBugAttribute : FactAttribute
{
    public KnownBugAttribute(string id, bool database = false)
    {
        if (Environment.GetEnvironmentVariable("DEVPATH_KNOWN_BUGS") != "1") Skip = $"Lỗi đã biết {id}, xem docs/review.md";
        else if (database && !TestDatabase.Available) Skip = "Cần PostgreSQL cho test.";
    }
}

/// <summary>Database chỉ dùng cho test: container Postgres tạm (xóa khi xong) hoặc chuỗi kết nối trong DEVPATH_TEST_DB.</summary>
public sealed class TestDatabase : IAsyncDisposable
{
    private static readonly string? External = Environment.GetEnvironmentVariable("DEVPATH_TEST_DB");
    public static bool Available { get; } = !string.IsNullOrEmpty(External) || Docker("version", "--format", "{{.Server.Version}}").Ok;

    private string? container;
    public string ConnectionString { get; private set; } = "";

    public static async Task<TestDatabase> StartAsync()
    {
        var db = new TestDatabase();
        if (!string.IsNullOrEmpty(External))
        {
            // Chặn chạy nhầm vào database thật: test xóa sạch schema public
            if (new Npgsql.NpgsqlConnectionStringBuilder(External).Database?.Contains("test") != true)
                throw new InvalidOperationException("DEVPATH_TEST_DB phải trỏ tới database có chữ 'test' trong tên, vì test sẽ xóa sạch database đó.");
            db.ConnectionString = External;
        }
        else
        {
            var run = Docker("run", "-d", "--rm", "--label", "miu-tests", "--tmpfs", "/var/lib/postgresql/data",
                "-e", "POSTGRES_PASSWORD=test", "-e", "POSTGRES_DB=miu_test", "-p", "127.0.0.1::5432", "postgres:16");
            if (!run.Ok) throw new InvalidOperationException($"Không bật được Postgres cho test: {run.Output}");
            db.container = run.Output.Trim().Split('\n')[^1];
            var port = Docker("port", db.container, "5432/tcp").Output.Trim().Split('\n')[0].Split(':')[^1];
            db.ConnectionString = $"Host=127.0.0.1;Port={port};Database=miu_test;Username=postgres;Password=test";
        }

        for (var i = 0; ; i++)
        {
            try
            {
                await using var source = Npgsql.NpgsqlDataSource.Create(db.ConnectionString);
                await using var cmd = source.CreateCommand("DROP SCHEMA public CASCADE; CREATE SCHEMA public;");
                await cmd.ExecuteNonQueryAsync();
                return db;
            }
            catch (Exception) when (i < 60) { await Task.Delay(500); }
            catch { await db.DisposeAsync(); throw; }
        }
    }

    public ValueTask DisposeAsync()
    {
        if (container is not null) Docker("rm", "-f", container);
        return ValueTask.CompletedTask;
    }

    private static (bool Ok, string Output) Docker(params string[] args)
    {
        try
        {
            using var p = Process.Start(new ProcessStartInfo("docker", args) { RedirectStandardOutput = true, RedirectStandardError = true })!;
            var error = p.StandardError.ReadToEndAsync();
            var output = p.StandardOutput.ReadToEnd();
            p.WaitForExit();
            return (p.ExitCode == 0, p.ExitCode == 0 ? output : error.Result);
        }
        catch (Exception e) { return (false, e.Message); }
    }
}

/// <summary>Như <see cref="DbFactAttribute"/> nhưng chạy với nhiều bộ dữ liệu.</summary>
public sealed class DbTheoryAttribute : TheoryAttribute
{
    public DbTheoryAttribute()
    {
        if (!TestDatabase.Available) Skip = "Cần Docker đang chạy, hoặc biến DEVPATH_TEST_DB trỏ tới một database dành cho test.";
    }
}
