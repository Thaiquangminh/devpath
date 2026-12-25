using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Study;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class HighlightRepository(NpgsqlDataSource source) : IHighlightRepository
{
    private const string Columns = "id, topic_id, day, quote, occurrence, color, created_at";

    public async Task<List<Highlight>> GetDayAsync(int user, string topic, int day)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM highlights WHERE user_id = $1 AND topic_id = $2 AND day = $3 ORDER BY id");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        return await ReadAll(cmd);
    }

    public async Task<List<Highlight>> GetAllAsync(int user)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM highlights WHERE user_id = $1 ORDER BY created_at DESC LIMIT 2000");
        cmd.Parameters.AddWithValue(user);
        return await ReadAll(cmd);
    }

    public async Task<int> CountDayAsync(int user, string topic, int day)
    {
        await using var cmd = source.CreateCommand("SELECT count(*) FROM highlights WHERE user_id = $1 AND topic_id = $2 AND day = $3");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        return (int)(long)(await cmd.ExecuteScalarAsync())!;
    }

    public async Task<Highlight> AddAsync(int user, string topic, int day, string quote, int occurrence, string color)
    {
        // Tô lại đúng đoạn đã tô thì giữ bản cũ, không tạo thêm
        await using var cmd = source.CreateCommand($"""
            WITH ins AS (
                INSERT INTO highlights (user_id, topic_id, day, quote, occurrence, color) VALUES ($1, $2, $3, $4, $5, $6)
                ON CONFLICT (user_id, topic_id, day, quote, occurrence) DO UPDATE SET color = EXCLUDED.color
                RETURNING {Columns}
            ) SELECT {Columns} FROM ins
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.AddWithValue(quote);
        cmd.Parameters.AddWithValue(occurrence);
        cmd.Parameters.AddWithValue(color);
        await using var r = await cmd.ExecuteReaderAsync();
        await r.ReadAsync();
        return Read(r);
    }

    public async Task DeleteAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand("DELETE FROM highlights WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await cmd.ExecuteNonQueryAsync();
    }

    private static async Task<List<Highlight>> ReadAll(NpgsqlCommand cmd)
    {
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Highlight>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    private static Highlight Read(NpgsqlDataReader r) =>
        new(r.GetInt64(0), r.GetString(1), r.GetInt32(2), r.GetString(3), r.GetInt32(4), r.GetString(5), r.GetDateTime(6));
}
