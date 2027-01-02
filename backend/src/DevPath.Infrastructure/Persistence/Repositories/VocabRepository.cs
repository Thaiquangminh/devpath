using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.English;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class VocabRepository(NpgsqlDataSource source) : IVocabRepository
{
    private const string Columns = "id, word, pos, meaning, example, source, box, due, created_at, memory";

    public async Task<List<VocabWord>> GetAllAsync(int user)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM vocab_words WHERE user_id = $1 ORDER BY due, id");
        cmd.Parameters.AddWithValue(user);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<VocabWord>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    public async Task<(int Total, int Due)> CountAsync(int user, DateOnly today)
    {
        await using var cmd = source.CreateCommand("SELECT count(*)::int, count(*) FILTER (WHERE due <= $2)::int FROM vocab_words WHERE user_id = $1");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(today);
        await using var r = await cmd.ExecuteReaderAsync();
        await r.ReadAsync();
        return (r.GetInt32(0), r.GetInt32(1));
    }

    public async Task<int> AddManyAsync(int user, IReadOnlyCollection<DeckWord> words, string origin, DateOnly due)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO vocab_words (user_id, word, pos, meaning, example, source, due)
            SELECT $1, w, p, m, e, $6, $7 FROM unnest($2::text[], $3::text[], $4::text[], $5::text[]) WITH ORDINALITY AS x(w, p, m, e, n) ORDER BY n
            ON CONFLICT (user_id, word_key) DO NOTHING
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(words.Select(w => w.Word).ToArray());
        cmd.Parameters.AddWithValue(words.Select(w => w.Pos).ToArray());
        cmd.Parameters.AddWithValue(words.Select(w => w.Meaning).ToArray());
        cmd.Parameters.AddWithValue(words.Select(w => w.Example).ToArray());
        cmd.Parameters.AddWithValue(origin);
        cmd.Parameters.AddWithValue(due);
        return await cmd.ExecuteNonQueryAsync();
    }

    public async Task SaveWrongAsync(int user, IReadOnlyCollection<DeckWord> words, DateOnly today, int max)
    {
        if (words.Count == 0) return;
        var w = words.DistinctBy(x => x.Word.ToLowerInvariant()).ToList();
        await using var batch = source.CreateBatch();   // một lô chạy trong một giao dịch ngầm
        var update = new NpgsqlBatchCommand("UPDATE vocab_words SET box = 0, due = $3, memory = NULL WHERE user_id = $1 AND word_key IN (SELECT lower(x) FROM unnest($2::text[]) AS x)");
        update.Parameters.AddWithValue(user);
        update.Parameters.AddWithValue(w.Select(x => x.Word).ToArray());
        update.Parameters.AddWithValue(today);
        batch.BatchCommands.Add(update);
        var insert = new NpgsqlBatchCommand("""
            INSERT INTO vocab_words (user_id, word, pos, meaning, example, source, box, due)
            SELECT $1, w, p, m, e, 'deck', 0, $6 FROM unnest($2::text[], $3::text[], $4::text[], $5::text[]) AS x(w, p, m, e)
            WHERE (SELECT count(*) FROM vocab_words WHERE user_id = $1) + $7 <= $8
            ON CONFLICT (user_id, word_key) DO NOTHING
            """);
        insert.Parameters.AddWithValue(user);
        insert.Parameters.AddWithValue(w.Select(x => x.Word).ToArray());
        insert.Parameters.AddWithValue(w.Select(x => x.Pos).ToArray());
        insert.Parameters.AddWithValue(w.Select(x => x.Meaning).ToArray());
        insert.Parameters.AddWithValue(w.Select(x => x.Example).ToArray());
        insert.Parameters.AddWithValue(today);
        insert.Parameters.AddWithValue(w.Count);
        insert.Parameters.AddWithValue(max);
        batch.BatchCommands.Add(insert);
        await batch.ExecuteNonQueryAsync();
    }

    public async Task<VocabWord?> AddAsync(int user, string word, string pos, string meaning, string example, string origin, DateOnly due)
    {
        await using var cmd = source.CreateCommand($"""
            INSERT INTO vocab_words (user_id, word, pos, meaning, example, source, due) VALUES ($1, $2, $3, $4, $5, $6, $7)
            ON CONFLICT (user_id, word_key) DO NOTHING
            RETURNING {Columns}
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(word);
        cmd.Parameters.AddWithValue(pos);
        cmd.Parameters.AddWithValue(meaning);
        cmd.Parameters.AddWithValue(example);
        cmd.Parameters.AddWithValue(origin);
        cmd.Parameters.AddWithValue(due);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task<VocabWord?> FindAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM vocab_words WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task SaveReviewAsync(int user, long id, int box, DateOnly due, string memory)
    {
        await using var cmd = source.CreateCommand("UPDATE vocab_words SET box = $3, due = $4, memory = $5 WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        cmd.Parameters.AddWithValue(box);
        cmd.Parameters.AddWithValue(due);
        cmd.Parameters.AddWithValue(memory);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task DeleteAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand("DELETE FROM vocab_words WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await cmd.ExecuteNonQueryAsync();
    }

    private static VocabWord Read(NpgsqlDataReader r) =>
        new(r.GetInt64(0), r.GetString(1), r.GetString(2), r.GetString(3), r.GetString(4), r.GetString(5),
            r.IsDBNull(6) ? null : r.GetInt32(6), r.GetFieldValue<DateOnly>(7), r.GetDateTime(8), r.IsDBNull(9) ? null : r.GetString(9));
}
