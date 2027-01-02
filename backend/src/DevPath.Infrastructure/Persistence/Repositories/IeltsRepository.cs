using System.Text.Json;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.English;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class IeltsRepository(NpgsqlDataSource source) : IIeltsRepository
{
    public async Task<(long Id, bool Created)> AddAsync(int user, string token, IeltsAttempt a)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO ielts_attempts (user_id, token, test_id, mode, score, total, answers, seconds)
            VALUES ($1, $2, $3, $4, $5, $6, $7::jsonb, $8)
            ON CONFLICT (user_id, token) DO NOTHING
            RETURNING id
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(token);
        cmd.Parameters.AddWithValue(a.TestId);
        cmd.Parameters.AddWithValue(a.Mode);
        cmd.Parameters.AddWithValue(a.Score);
        cmd.Parameters.AddWithValue(a.Total);
        cmd.Parameters.AddWithValue(JsonSerializer.Serialize(a.Answers));
        cmd.Parameters.AddWithValue(a.Seconds);
        if (await cmd.ExecuteScalarAsync() is long id) return (id, true);

        // Đã nộp trước đó (kể cả hai lần nộp cùng lúc): hỏi lại bằng câu lệnh mới để thấy dòng vừa ghi
        await using var again = source.CreateCommand("SELECT id FROM ielts_attempts WHERE user_id = $1 AND token = $2");
        again.Parameters.AddWithValue(user);
        again.Parameters.AddWithValue(token);
        return ((long)(await again.ExecuteScalarAsync())!, false);
    }

    public async Task<IeltsAttempt?> FindAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand("SELECT id, test_id, mode, score, total, answers::text, seconds, created_at FROM ielts_attempts WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task<List<IeltsAttempt>> GetAllAsync(int user, int limit)
    {
        await using var cmd = source.CreateCommand("SELECT id, test_id, mode, score, total, '{}', seconds, created_at FROM ielts_attempts WHERE user_id = $1 ORDER BY id DESC LIMIT $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<IeltsAttempt>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    private static IeltsAttempt Read(NpgsqlDataReader r) => new(r.GetInt64(0), r.GetString(1), r.GetString(2), r.GetInt32(3), r.GetInt32(4),
        JsonSerializer.Deserialize<Dictionary<string, string>>(r.GetString(5)) ?? new(), r.GetInt32(6), r.GetDateTime(7));
}
