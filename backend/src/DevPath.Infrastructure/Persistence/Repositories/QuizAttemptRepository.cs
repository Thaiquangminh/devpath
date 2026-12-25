using System.Text.Json;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class QuizAttemptRepository(NpgsqlDataSource source) : IQuizAttemptRepository
{
    public async Task<List<AttemptResult>> GetResultsAsync(int user, string? topic = null)
    {
        // wrong null: lần thi từ bản cũ của một chủ đề không còn trong app, không chấm lại được (xem QuestionIdUpgrade)
        await using var cmd = source.CreateCommand("""
            SELECT topic_id, quiz_id, ARRAY(SELECT jsonb_object_keys(answers)), ARRAY(SELECT jsonb_array_elements_text(wrong)), created_at
            FROM quiz_attempts WHERE user_id = $1 AND ($2 IS NULL OR topic_id = $2) AND wrong IS NOT NULL ORDER BY id
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)topic ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text });
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<AttemptResult>();
        while (await r.ReadAsync())
            result.Add(new(r.GetString(0), r.GetString(1), [.. r.GetFieldValue<string[]>(2)], [.. r.GetFieldValue<string[]>(3)], r.GetDateTime(4)));
        return result;
    }

    public async Task<bool> AddAsync(int user, string topic, string quiz, int attemptNo, int score, int total, bool passed,
        Dictionary<string, int> answers, List<string> wrong)
    {
        // Lưu lần thi và ghi nhật ký trong một câu lệnh; trùng lần thi thì không ghi gì (trả về 0 dòng)
        await using var cmd = source.CreateCommand("""
            WITH saved AS (
                INSERT INTO quiz_attempts (user_id, topic_id, quiz_id, attempt_no, score, total, passed, answers, wrong)
                VALUES ($8, $1, $2, $3, $4, $5, $6, $7, $9) ON CONFLICT DO NOTHING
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
        cmd.Parameters.Add(new NpgsqlParameter { Value = JsonSerializer.Serialize(wrong), NpgsqlDbType = NpgsqlDbType.Jsonb });
        return await cmd.ExecuteNonQueryAsync() == 1;
    }
}
