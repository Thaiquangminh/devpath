using DevPath.Api.Models.English;
using Npgsql;

namespace DevPath.Api.Data.Repository;

/// <summary>Nhật ký học tiếng Anh (bảng english_log): mỗi lần ôn từ, đọc, làm bài, nói chuyện là một dòng.</summary>
public interface IEnglishLogRepository
{
    /// <summary>Số việc mỗi ngày (theo giờ người dùng: UTC trừ <paramref name="offsetMinutes"/>) và điểm gần đây của từng loại, gộp sẵn trong SQL.</summary>
    Task<LogDigest> GetDigestAsync(int user, DateTime since, int offsetMinutes);
    /// <summary>Điểm tốt nhất và số lần làm của từng mục (bài đọc, chủ điểm, bộ câu).</summary>
    Task<BestScores> GetBestAsync(int user, params string[] kinds);
    Task LogAsync(int user, string kind, string reference, int score);
}

public sealed class EnglishLogRepository(NpgsqlDataSource source) : IEnglishLogRepository
{
    public async Task<LogDigest> GetDigestAsync(int user, DateTime since, int offsetMinutes)
    {
        await using var batch = source.CreateBatch();
        var days = new NpgsqlBatchCommand("""
            SELECT ((created_at AT TIME ZONE 'UTC') - $3)::date, count(*)::int FROM english_log WHERE user_id = $1 AND created_at >= $2 GROUP BY 1
            """);
        days.Parameters.AddWithValue(user);
        days.Parameters.AddWithValue(since);
        days.Parameters.AddWithValue(TimeSpan.FromMinutes(offsetMinutes));
        batch.BatchCommands.Add(days);
        var kinds = new NpgsqlBatchCommand("""
            SELECT kind, count(*)::int, (array_agg(score ORDER BY id DESC))[1:10] FROM english_log WHERE user_id = $1 AND created_at >= $2 GROUP BY kind
            """);
        kinds.Parameters.AddWithValue(user);
        kinds.Parameters.AddWithValue(since);
        batch.BatchCommands.Add(kinds);

        await using var r = await batch.ExecuteReaderAsync();
        var result = new LogDigest(new(), new());
        while (await r.ReadAsync()) result.Days[r.GetFieldValue<DateOnly>(0)] = r.GetInt32(1);
        await r.NextResultAsync();
        while (await r.ReadAsync()) result.Kinds[r.GetString(0)] = (r.GetInt32(1), r.GetFieldValue<int[]>(2));
        return result;
    }

    public async Task<BestScores> GetBestAsync(int user, params string[] kinds)
    {
        await using var cmd = source.CreateCommand("SELECT kind, ref, max(score), count(*)::int FROM english_log WHERE user_id = $1 AND kind = ANY($2) GROUP BY kind, ref");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(kinds);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<(string, string), (int, int)>();
        while (await r.ReadAsync()) result[(r.GetString(0), r.GetString(1))] = (r.GetInt32(2), r.GetInt32(3));
        return new BestScores(result);
    }

    public async Task LogAsync(int user, string kind, string reference, int score)
    {
        await using var cmd = source.CreateCommand("INSERT INTO english_log (user_id, kind, ref, score) VALUES ($1, $2, $3, $4)");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(kind);
        cmd.Parameters.AddWithValue(reference);
        cmd.Parameters.AddWithValue(score);
        await cmd.ExecuteNonQueryAsync();
    }
}
