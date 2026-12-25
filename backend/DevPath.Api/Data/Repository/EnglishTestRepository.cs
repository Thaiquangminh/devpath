using DevPath.Api.Models.English;
using Npgsql;

namespace DevPath.Api.Data.Repository;

/// <summary>Các lần thi thử tiếng Anh (bảng english_tests). Mỗi (người dùng, seed) chỉ nộp được một lần.</summary>
public interface IEnglishTestRepository
{
    /// <returns>False nếu đề này đã nộp rồi.</returns>
    Task<bool> AddAsync(int user, EnglishTestAttempt attempt);
    Task<List<EnglishTestAttempt>> GetAllAsync(int user, int limit = 50);
}

public sealed class EnglishTestRepository(NpgsqlDataSource source) : IEnglishTestRepository
{
    private const string Columns = "id, seed, score, total, vocab_score, vocab_total, grammar_score, grammar_total, reading_score, reading_total, listening_score, listening_total, seconds, created_at";

    public async Task<bool> AddAsync(int user, EnglishTestAttempt a)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO english_tests (user_id, seed, score, total, vocab_score, vocab_total, grammar_score, grammar_total, reading_score, reading_total, listening_score, listening_total, seconds)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
            ON CONFLICT (user_id, seed) DO NOTHING
            """);
        foreach (var v in new object[] { user, a.Seed, a.Score, a.Total, a.Vocab.Score, a.Vocab.Total, a.Grammar.Score, a.Grammar.Total, a.Reading.Score, a.Reading.Total, a.Listening.Score, a.Listening.Total, a.Seconds })
            cmd.Parameters.AddWithValue(v);
        return await cmd.ExecuteNonQueryAsync() == 1;
    }

    public async Task<List<EnglishTestAttempt>> GetAllAsync(int user, int limit = 50)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM english_tests WHERE user_id = $1 ORDER BY id DESC LIMIT $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<EnglishTestAttempt>();
        while (await r.ReadAsync())
            result.Add(new(r.GetInt64(0), r.GetInt32(1), r.GetInt32(2), r.GetInt32(3), new(r.GetInt32(4), r.GetInt32(5)), new(r.GetInt32(6), r.GetInt32(7)),
                new(r.GetInt32(8), r.GetInt32(9)), new(r.GetInt32(10), r.GetInt32(11)), r.GetInt32(12), r.GetDateTime(13)));
        return result;
    }
}
