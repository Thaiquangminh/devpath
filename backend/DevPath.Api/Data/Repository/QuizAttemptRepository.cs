using System.Text.Json;
using DevPath.Api.Models.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Api.Data.Repository;

public sealed class QuizAttemptRepository(NpgsqlDataSource source) : IQuizAttemptRepository
{
    public async Task<List<Attempt>> GetAsync(int user, string topic)
    {
        await using var cmd = source.CreateCommand(
            "SELECT quiz_id, score, total, passed, created_at FROM quiz_attempts WHERE user_id = $1 AND topic_id = $2 ORDER BY id");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Attempt>();
        while (await r.ReadAsync()) result.Add(new Attempt(r.GetString(0), r.GetInt32(1), r.GetInt32(2), r.GetBoolean(3), r.GetDateTime(4)));
        return result;
    }

    public async Task<List<(string QuizId, int AttemptNo, Dictionary<string, int> Answers)>> GetAnswersAsync(int user, string topic)
    {
        await using var cmd = source.CreateCommand(
            "SELECT quiz_id, attempt_no, answers::text FROM quiz_attempts WHERE user_id = $1 AND topic_id = $2 ORDER BY id");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<(string, int, Dictionary<string, int>)>();
        while (await r.ReadAsync())
            result.Add((r.GetString(0), r.GetInt32(1), JsonSerializer.Deserialize<Dictionary<string, int>>(r.GetString(2)) ?? new()));
        return result;
    }

    /// <summary>Trả về false nếu lần thi này đã được nộp rồi.</summary>
    public async Task<bool> AddAsync(int user, string topic, string quiz, int attemptNo, int score, int total, bool passed, Dictionary<string, int> answers)
    {
        // Lưu lần thi và ghi nhật ký trong một câu lệnh; trùng lần thi thì không ghi gì (trả về 0 dòng)
        await using var cmd = source.CreateCommand("""
            WITH saved AS (
                INSERT INTO quiz_attempts (user_id, topic_id, quiz_id, attempt_no, score, total, passed, answers)
                VALUES ($8, $1, $2, $3, $4, $5, $6, $7) ON CONFLICT DO NOTHING
                RETURNING user_id, topic_id, quiz_id
            )
            INSERT INTO activity (user_id, topic_id, kind, ref) SELECT user_id, topic_id, 'quiz', quiz_id FROM saved
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(quiz);
        cmd.Parameters.AddWithValue(attemptNo);
        cmd.Parameters.AddWithValue(score);
        cmd.Parameters.AddWithValue(total);
        cmd.Parameters.AddWithValue(passed);
        cmd.Parameters.Add(new NpgsqlParameter { Value = JsonSerializer.Serialize(answers), NpgsqlDbType = NpgsqlDbType.Jsonb });
        cmd.Parameters.AddWithValue(user);
        return await cmd.ExecuteNonQueryAsync() == 1;
    }
}
