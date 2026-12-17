using System.Text.Json;
using DevPath.Api.Models.Backup;
using DevPath.Api.Models.Learning;
using Npgsql;

namespace DevPath.Api.Data.Repository;

public sealed class UserDataRepository(NpgsqlDataSource source) : IUserDataRepository
{
    public async Task<List<Activity>> GetActivityAsync(int user)
    {
        await using var cmd = source.CreateCommand("SELECT topic_id, kind, ref, created_at FROM activity WHERE user_id = $1 ORDER BY created_at");
        cmd.Parameters.AddWithValue(user);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Activity>();
        while (await r.ReadAsync()) result.Add(new Activity(r.GetString(0), r.GetString(1), r.GetString(2), r.GetDateTime(3)));
        return result;
    }

    public async Task<BackupData> ExportAsync(int user)
    {
        await using var batch = source.CreateBatch();
        batch.BatchCommands.Add(Command("SELECT topic_id, day, theory_done, practice_done, note, bookmarked, updated_at FROM progress WHERE user_id = $1 ORDER BY topic_id, day", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, quiz_id, attempt_no, score, total, passed, answers::text, created_at FROM quiz_attempts WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, kind, ref, created_at FROM activity WHERE user_id = $1 ORDER BY id", user));
        await using var r = await batch.ExecuteReaderAsync();

        var progress = new List<BackupProgress>();
        while (await r.ReadAsync())
            progress.Add(new(r.GetString(0), r.GetInt32(1), r.GetBoolean(2), r.GetBoolean(3), r.GetString(4), r.GetBoolean(5), r.GetDateTime(6)));
        await r.NextResultAsync();
        var attempts = new List<BackupAttempt>();
        while (await r.ReadAsync())
            attempts.Add(new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetInt32(3), r.GetInt32(4), r.GetBoolean(5),
                JsonSerializer.Deserialize<Dictionary<string, int>>(r.GetString(6)) ?? new(), r.GetDateTime(7)));
        await r.NextResultAsync();
        var activity = new List<BackupActivity>();
        while (await r.ReadAsync()) activity.Add(new(r.GetString(0), r.GetString(1), r.GetString(2), r.GetDateTime(3)));
        return new BackupData("devpath", 1, DateTime.UtcNow, progress, attempts, activity);
    }

    public async Task ImportAsync(int user, BackupData data)
    {
        await using var connection = await source.OpenConnectionAsync();
        await using var transaction = await connection.BeginTransactionAsync();
        // Mỗi bảng một câu INSERT ... unnest(mảng): gửi cả bảng trong một lượt
        await using var batch = new NpgsqlBatch(connection, transaction);
        foreach (var table in new[] { "progress", "quiz_attempts", "activity" })
            batch.BatchCommands.Add(Command($"DELETE FROM {table} WHERE user_id = $1", user));
        batch.BatchCommands.Add(Command("""
            INSERT INTO progress (user_id, topic_id, day, theory_done, practice_done, note, bookmarked, updated_at)
            SELECT $8, * FROM unnest($1::text[], $2::int[], $3::bool[], $4::bool[], $5::text[], $6::bool[], $7::timestamptz[])
            """, data.Progress.Select(p => p.TopicId).ToArray(), data.Progress.Select(p => p.Day).ToArray(),
            data.Progress.Select(p => p.Theory).ToArray(), data.Progress.Select(p => p.Practice).ToArray(),
            data.Progress.Select(p => p.Note).ToArray(), data.Progress.Select(p => p.Bookmarked).ToArray(),
            data.Progress.Select(p => Utc(p.UpdatedAt)).ToArray(), user));
        batch.BatchCommands.Add(Command("""
            INSERT INTO quiz_attempts (user_id, topic_id, quiz_id, attempt_no, score, total, passed, answers, created_at)
            SELECT $9, t, q, n, s, c, p, a::jsonb, d FROM unnest($1::text[], $2::text[], $3::int[], $4::int[], $5::int[], $6::bool[], $7::text[], $8::timestamptz[])
                AS x(t, q, n, s, c, p, a, d)
            """, data.Attempts.Select(a => a.TopicId).ToArray(), data.Attempts.Select(a => a.QuizId).ToArray(),
            data.Attempts.Select(a => a.AttemptNo).ToArray(), data.Attempts.Select(a => a.Score).ToArray(),
            data.Attempts.Select(a => a.Total).ToArray(), data.Attempts.Select(a => a.Passed).ToArray(),
            data.Attempts.Select(a => JsonSerializer.Serialize(a.Answers)).ToArray(), data.Attempts.Select(a => Utc(a.CreatedAt)).ToArray(), user));
        batch.BatchCommands.Add(Command("""
            INSERT INTO activity (user_id, topic_id, kind, ref, created_at)
            SELECT $5, * FROM unnest($1::text[], $2::text[], $3::text[], $4::timestamptz[])
            """, data.Activity.Select(a => a.TopicId).ToArray(), data.Activity.Select(a => a.Kind).ToArray(),
            data.Activity.Select(a => a.Ref).ToArray(), data.Activity.Select(a => Utc(a.CreatedAt)).ToArray(), user));
        await batch.ExecuteNonQueryAsync();
        await transaction.CommitAsync();
    }

    public async Task ResetTopicAsync(int user, string topicId)
    {
        await using var batch = source.CreateBatch();
        foreach (var table in new[] { "progress", "quiz_attempts", "activity", "review_cards" })
            batch.BatchCommands.Add(Command($"DELETE FROM {table} WHERE user_id = $1 AND topic_id = $2", user, topicId));
        await batch.ExecuteNonQueryAsync();   // một lô chạy trong một giao dịch ngầm
    }

    // timestamptz chỉ nhận DateTime dạng UTC
    private static DateTime Utc(DateTime d) => d.Kind switch
    {
        DateTimeKind.Utc => d,
        DateTimeKind.Local => d.ToUniversalTime(),
        _ => DateTime.SpecifyKind(d, DateTimeKind.Utc),
    };

    private static NpgsqlBatchCommand Command(string sql, params object[] values)
    {
        var command = new NpgsqlBatchCommand(sql);
        foreach (var v in values) command.Parameters.Add(new NpgsqlParameter { Value = v });
        return command;
    }
}
