using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Study;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class CardRepository(NpgsqlDataSource source) : ICardRepository
{
    private const string Columns = "id, topic_id, day, front, back, box, due, created_at, memory";

    public async Task<List<Card>> GetAllAsync(int user)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM cards WHERE user_id = $1 ORDER BY due, id");
        cmd.Parameters.AddWithValue(user);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Card>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    public async Task<int> CountAsync(int user)
    {
        await using var cmd = source.CreateCommand("SELECT count(*) FROM cards WHERE user_id = $1");
        cmd.Parameters.AddWithValue(user);
        return (int)(long)(await cmd.ExecuteScalarAsync())!;
    }

    public async Task<Card> AddAsync(int user, string topic, int day, string front, string back, DateOnly due)
    {
        await using var cmd = source.CreateCommand($"""
            INSERT INTO cards (user_id, topic_id, day, front, back, due) VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING {Columns}
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.AddWithValue(front);
        cmd.Parameters.AddWithValue(back);
        cmd.Parameters.AddWithValue(due);
        await using var r = await cmd.ExecuteReaderAsync();
        await r.ReadAsync();
        return Read(r);
    }

    public async Task<Card?> FindAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM cards WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task SaveReviewAsync(int user, long id, int box, DateOnly due, string memory)
    {
        await using var cmd = source.CreateCommand("UPDATE cards SET box = $3, due = $4, memory = $5 WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        cmd.Parameters.AddWithValue(box);
        cmd.Parameters.AddWithValue(due);
        cmd.Parameters.AddWithValue(memory);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task DeleteAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand("DELETE FROM cards WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await cmd.ExecuteNonQueryAsync();
    }

    private static Card Read(NpgsqlDataReader r) =>
        new(r.GetInt64(0), r.GetString(1), r.GetInt32(2), r.GetString(3), r.GetString(4),
            r.IsDBNull(5) ? null : r.GetInt32(5), r.GetFieldValue<DateOnly>(6), r.GetDateTime(7), r.IsDBNull(8) ? null : r.GetString(8));
}
