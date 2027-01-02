using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.English;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class EnglishMistakeRepository(NpgsqlDataSource source) : IEnglishMistakeRepository
{
    private const string Columns = "source, ref, box, due, last_correct, wrong_count, reviewed_at, memory";

    public async Task<List<EnglishMistake>> GetAllAsync(int user)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM english_mistakes WHERE user_id = $1 ORDER BY due, reviewed_at DESC, source, ref");
        cmd.Parameters.AddWithValue(user);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<EnglishMistake>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    public async Task<EnglishMistake?> FindAsync(int user, MistakeKey key)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM english_mistakes WHERE user_id = $1 AND source = $2 AND ref = $3");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(key.Source);
        cmd.Parameters.AddWithValue(key.Ref);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task SaveWrongAsync(int user, IReadOnlyCollection<MistakeKey> keys, DateOnly today)
    {
        if (keys.Count == 0) return;
        var distinct = keys.Distinct().ToList();
        await using var cmd = source.CreateCommand("""
            INSERT INTO english_mistakes (user_id, source, ref, box, due, last_correct, wrong_count)
            SELECT $1, s, r, 0, $4, false, 1 FROM unnest($2::text[], $3::text[]) AS x(s, r)
            ON CONFLICT (user_id, source, ref) DO UPDATE
                SET box = 0, due = $4, last_correct = false, memory = NULL, wrong_count = english_mistakes.wrong_count + 1, reviewed_at = now()
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(distinct.Select(k => k.Source).ToArray());
        cmd.Parameters.AddWithValue(distinct.Select(k => k.Ref).ToArray());
        cmd.Parameters.AddWithValue(today);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task SaveReviewAsync(int user, MistakeKey key, int box, DateOnly due, bool correct, string memory)
    {
        await using var cmd = source.CreateCommand("""
            UPDATE english_mistakes SET box = $4, due = $5, last_correct = $6, wrong_count = wrong_count + $7, reviewed_at = now(), memory = $8
            WHERE user_id = $1 AND source = $2 AND ref = $3
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(key.Source);
        cmd.Parameters.AddWithValue(key.Ref);
        cmd.Parameters.AddWithValue(box);
        cmd.Parameters.AddWithValue(due);
        cmd.Parameters.AddWithValue(correct);
        cmd.Parameters.AddWithValue(correct ? 0 : 1);
        cmd.Parameters.AddWithValue(memory);
        await cmd.ExecuteNonQueryAsync();
    }

    private static EnglishMistake Read(NpgsqlDataReader r) =>
        new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetFieldValue<DateOnly>(3), r.GetBoolean(4), r.GetInt32(5), r.GetDateTime(6), r.IsDBNull(7) ? null : r.GetString(7));
}
