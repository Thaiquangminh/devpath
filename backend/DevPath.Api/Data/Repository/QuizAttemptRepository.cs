using System.Text.Json;
using DevPath.Api.Models.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Api.Data.Repository;

public sealed class QuizAttemptRepository(NpgsqlDataSource source) : IQuizAttemptRepository
{
    public async Task<List<Attempt>> GetAsync(string topic)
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
    public async Task<bool> AddAsync(string topic, string quiz, int attemptNo, int score, int total, bool passed, Dictionary<string, int> answers)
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
