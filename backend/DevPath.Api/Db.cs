using System.Text.Json;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Api;

public record Attempt(string QuizId, int Score, int Total, bool Passed, DateTime CreatedAt);

public sealed class Db(NpgsqlDataSource source)
{
    public async Task InitAsync()
    {
        await using var cmd = source.CreateCommand("""
            CREATE TABLE IF NOT EXISTS progress (
                topic_id      text        NOT NULL,
                day           int         NOT NULL,
                theory_done   boolean     NOT NULL DEFAULT false,
                practice_done boolean     NOT NULL DEFAULT false,
                note          text        NOT NULL DEFAULT '',
                updated_at    timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (topic_id, day)
            );
            CREATE TABLE IF NOT EXISTS quiz_attempts (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                topic_id   text        NOT NULL,
                quiz_id    text        NOT NULL,
                attempt_no int         NOT NULL,
                score      int         NOT NULL,
                total      int         NOT NULL,
                passed     boolean     NOT NULL,
                answers    jsonb       NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (topic_id, quiz_id, attempt_no)
            );
            """);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<Dictionary<int, Progress>> ProgressAsync(string topic)
    {
        await using var cmd = source.CreateCommand("SELECT day, theory_done, practice_done, note FROM progress WHERE topic_id = $1");
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<int, Progress>();
        while (await r.ReadAsync()) result[r.GetInt32(0)] = new Progress(r.GetBoolean(1), r.GetBoolean(2), r.GetString(3));
        return result;
    }

    /// <summary>Tham số null nghĩa là giữ nguyên giá trị cũ.</summary>
    public async Task SaveProgressAsync(string topic, int day, bool? theory, bool? practice, string? note)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO progress (topic_id, day, theory_done, practice_done, note)
            VALUES ($1, $2, COALESCE($3, false), COALESCE($4, false), COALESCE($5, ''))
            ON CONFLICT (topic_id, day) DO UPDATE SET
                theory_done   = COALESCE($3, progress.theory_done),
                practice_done = COALESCE($4, progress.practice_done),
                note          = COALESCE($5, progress.note),
                updated_at    = now()
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)theory ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)practice ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)note ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text });
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<List<Attempt>> AttemptsAsync(string topic)
    {
        await using var cmd = source.CreateCommand(
            "SELECT quiz_id, score, total, passed, created_at FROM quiz_attempts WHERE topic_id = $1 ORDER BY id");
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Attempt>();
        while (await r.ReadAsync()) result.Add(new Attempt(r.GetString(0), r.GetInt32(1), r.GetInt32(2), r.GetBoolean(3), r.GetDateTime(4)));
        return result;
    }

    /// <summary>Trả về false nếu lần thi này đã được nộp rồi.</summary>
    public async Task<bool> AddAttemptAsync(string topic, string quiz, int attemptNo, int score, int total, bool passed, Dictionary<string, int> answers)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO quiz_attempts (topic_id, quiz_id, attempt_no, score, total, passed, answers)
            VALUES ($1, $2, $3, $4, $5, $6, $7) ON CONFLICT DO NOTHING
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(quiz);
        cmd.Parameters.AddWithValue(attemptNo);
        cmd.Parameters.AddWithValue(score);
        cmd.Parameters.AddWithValue(total);
        cmd.Parameters.AddWithValue(passed);
        cmd.Parameters.Add(new NpgsqlParameter { Value = JsonSerializer.Serialize(answers), NpgsqlDbType = NpgsqlDbType.Jsonb });
        return await cmd.ExecuteNonQueryAsync() == 1;
    }
}
