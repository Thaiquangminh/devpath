using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class ReviewCardRepository(NpgsqlDataSource source) : IReviewCardRepository
{
    public async Task<List<ReviewCard>> GetAsync(int user, string? topic = null)
    {
        await using var cmd = source.CreateCommand(
            "SELECT topic_id, question_id, box, due, last_correct, reviewed_at, memory FROM review_cards WHERE user_id = $1 AND ($2 IS NULL OR topic_id = $2)");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)topic ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text });
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<ReviewCard>();
        while (await r.ReadAsync())
            result.Add(new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetFieldValue<DateOnly>(3), r.IsDBNull(4) ? null : r.GetBoolean(4), r.GetDateTime(5), r.IsDBNull(6) ? null : r.GetString(6)));
        return result;
    }

    public async Task SaveAsync(int user, string topic, string question, int box, DateOnly due, bool correct, string memory)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO review_cards (user_id, topic_id, question_id, box, due, last_correct, memory) VALUES ($1, $2, $3, $4, $5, $6, $7)
            ON CONFLICT (user_id, topic_id, question_id) DO UPDATE SET box = $4, due = $5, last_correct = $6, memory = $7, reviewed_at = now()
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(question);
        cmd.Parameters.AddWithValue(box);
        cmd.Parameters.AddWithValue(due);
        cmd.Parameters.AddWithValue(correct);
        cmd.Parameters.AddWithValue(memory);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task SaveWrongAsync(int user, string topic, IReadOnlyCollection<string> questions, DateOnly today)
    {
        if (questions.Count == 0) return;
        await using var cmd = source.CreateCommand("""
            INSERT INTO review_cards (user_id, topic_id, question_id, box, due, last_correct)
            SELECT $1, $2, q, 0, $4, false FROM unnest($3::text[]) AS q
            ON CONFLICT (user_id, topic_id, question_id) DO UPDATE SET box = 0, due = $4, last_correct = false, memory = NULL, reviewed_at = now()
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(questions.Distinct().ToArray());
        cmd.Parameters.AddWithValue(today);
        await cmd.ExecuteNonQueryAsync();
    }
}
