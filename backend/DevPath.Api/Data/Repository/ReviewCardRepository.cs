using Npgsql;

namespace DevPath.Api.Data.Repository;

public sealed class ReviewCardRepository(NpgsqlDataSource source) : IReviewCardRepository
{
    public async Task<Dictionary<string, (int Box, DateOnly Due)>> GetAsync(int user, string topic)
    {
        await using var cmd = source.CreateCommand("SELECT question_id, box, due FROM review_cards WHERE user_id = $1 AND topic_id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<string, (int, DateOnly)>();
        while (await r.ReadAsync()) result[r.GetString(0)] = (r.GetInt32(1), r.GetFieldValue<DateOnly>(2));
        return result;
    }

    public async Task SaveAsync(int user, string topic, string question, int box, DateOnly due)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO review_cards (user_id, topic_id, question_id, box, due) VALUES ($1, $2, $3, $4, $5)
            ON CONFLICT (user_id, topic_id, question_id) DO UPDATE SET box = $4, due = $5, reviewed_at = now()
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(question);
        cmd.Parameters.AddWithValue(box);
        cmd.Parameters.AddWithValue(due);
        await cmd.ExecuteNonQueryAsync();
    }
}
