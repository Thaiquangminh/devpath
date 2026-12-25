using System.Text.Json;
using DevPath.Api.Models.English;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Api.Data.Repository;

/// <summary>
/// Các lần làm đề TOEIC (bảng toeic_attempts). Mỗi lần làm có một mã do trình duyệt sinh lúc bắt đầu:
/// gửi lại cùng mã (mạng chập chờn, bấm nộp hai lần) không tạo thêm bản ghi.
/// </summary>
public interface IToeicRepository
{
    /// <returns>Id của lần làm; nếu mã này đã nộp thì trả id cũ và <c>Created</c> = false.</returns>
    Task<(long Id, bool Created)> AddAsync(int user, string token, ToeicAttempt attempt);
    Task<ToeicAttempt?> FindAsync(int user, long id);
    /// <summary>Các lần làm, mới trước. Không kèm điểm từng Part và bài làm (Parts, Answers để trống) cho nhẹ.</summary>
    Task<List<ToeicAttempt>> GetAllAsync(int user, int limit);
}

public sealed class ToeicRepository(NpgsqlDataSource source) : IToeicRepository
{
    private const string Columns = "id, test_id, mode, score, total, listening, reading, parts::text, answers::text, seconds, created_at";

    public async Task<(long Id, bool Created)> AddAsync(int user, string token, ToeicAttempt a)
    {
        await using var cmd = source.CreateCommand("""
            WITH ins AS (
                INSERT INTO toeic_attempts (user_id, token, test_id, mode, score, total, listening, reading, parts, answers, seconds)
                VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9::jsonb, $10::jsonb, $11)
                ON CONFLICT (user_id, token) DO NOTHING
                RETURNING id)
            SELECT id, true FROM ins
            UNION ALL
            SELECT id, false FROM toeic_attempts WHERE user_id = $1 AND token = $2 AND NOT EXISTS (SELECT 1 FROM ins)
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(token);
        cmd.Parameters.AddWithValue(a.TestId);
        cmd.Parameters.AddWithValue(a.Mode);
        cmd.Parameters.AddWithValue(a.Score);
        cmd.Parameters.AddWithValue(a.Total);
        cmd.Parameters.Add(new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Integer, Value = (object?)a.Listening ?? DBNull.Value });
        cmd.Parameters.Add(new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Integer, Value = (object?)a.Reading ?? DBNull.Value });
        cmd.Parameters.AddWithValue(JsonSerializer.Serialize(a.Parts, Json));
        cmd.Parameters.AddWithValue(JsonSerializer.Serialize(a.Answers));
        cmd.Parameters.AddWithValue(a.Seconds);
        await using (var r = await cmd.ExecuteReaderAsync())
            if (await r.ReadAsync()) return (r.GetInt64(0), r.GetBoolean(1));

        // Hai lần nộp cùng lúc: lần kia đã ghi xong sau khi câu lệnh trên chụp dữ liệu, nên phải hỏi lại
        await using var again = source.CreateCommand("SELECT id FROM toeic_attempts WHERE user_id = $1 AND token = $2");
        again.Parameters.AddWithValue(user);
        again.Parameters.AddWithValue(token);
        return ((long)(await again.ExecuteScalarAsync())!, false);
    }

    public async Task<ToeicAttempt?> FindAsync(int user, long id)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns} FROM toeic_attempts WHERE user_id = $1 AND id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(id);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task<List<ToeicAttempt>> GetAllAsync(int user, int limit)
    {
        await using var cmd = source.CreateCommand($"SELECT {Columns.Replace("parts::text, answers::text", "'[]', '{}'")} FROM toeic_attempts WHERE user_id = $1 ORDER BY id DESC LIMIT $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<ToeicAttempt>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    private static ToeicAttempt Read(NpgsqlDataReader r) => new(r.GetInt64(0), r.GetString(1), r.GetString(2), r.GetInt32(3), r.GetInt32(4),
        r.IsDBNull(5) ? null : r.GetInt32(5), r.IsDBNull(6) ? null : r.GetInt32(6),
        JsonSerializer.Deserialize<List<ToeicPartScore>>(r.GetString(7), Json) ?? [],
        JsonSerializer.Deserialize<Dictionary<string, int>>(r.GetString(8)) ?? new(), r.GetInt32(9), r.GetDateTime(10));
}
