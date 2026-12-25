using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Study;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class MockRepository(NpgsqlDataSource source) : IMockRepository
{
    public async Task<bool> AddAsync(int user, string topic, int seed, int score, int total, int seconds, string byWeekJson)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO mock_attempts (user_id, topic_id, seed, score, total, seconds, by_week) VALUES ($1, $2, $3, $4, $5, $6, $7)
            ON CONFLICT DO NOTHING
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(seed);
        cmd.Parameters.AddWithValue(score);
        cmd.Parameters.AddWithValue(total);
        cmd.Parameters.AddWithValue(seconds);
        cmd.Parameters.Add(new NpgsqlParameter { Value = byWeekJson, NpgsqlDbType = NpgsqlDbType.Jsonb });
        return await cmd.ExecuteNonQueryAsync() == 1;
    }

    public async Task<List<MockAttempt>> GetRecentAsync(int user, string topic, int limit)
    {
        await using var cmd = source.CreateCommand(
            "SELECT id, score, total, seconds, created_at FROM mock_attempts WHERE user_id = $1 AND topic_id = $2 ORDER BY id DESC LIMIT $3");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<MockAttempt>();
        while (await r.ReadAsync()) result.Add(new MockAttempt(r.GetInt64(0), r.GetInt32(1), r.GetInt32(2), r.GetInt32(3), r.GetDateTime(4)));
        return result;
    }
}
