using DevPath.Api.Models.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Api.Data.Repository;

public sealed class ProgressRepository(NpgsqlDataSource source) : IProgressRepository
{
    public async Task<Dictionary<int, Progress>> GetAsync(int user, string topic)
    {
        await using var cmd = source.CreateCommand("SELECT day, theory_done, practice_done, note, bookmarked FROM progress WHERE user_id = $1 AND topic_id = $2");
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<int, Progress>();
        while (await r.ReadAsync()) result[r.GetInt32(0)] = new Progress(r.GetBoolean(1), r.GetBoolean(2), r.GetString(3), r.GetBoolean(4));
        return result;
    }

    /// <summary>Tham số null nghĩa là giữ nguyên giá trị cũ.</summary>
    public async Task SaveAsync(int user, string topic, int day, bool? theory, bool? practice, string? note, bool? bookmarked = null)
    {
        // Một câu lệnh: cập nhật tiến độ, và ghi nhật ký cho phần vừa chuyển từ chưa xong sang xong
        // (old đọc ảnh chụp trước khi cập nhật vì mọi phần của WITH dùng chung một ảnh chụp).
        await using var cmd = source.CreateCommand("""
            WITH old AS (SELECT theory_done, practice_done FROM progress WHERE user_id = $7 AND topic_id = $1 AND day = $2),
            up AS (
                INSERT INTO progress (user_id, topic_id, day, theory_done, practice_done, note, bookmarked)
                VALUES ($7, $1, $2, COALESCE($3, false), COALESCE($4, false), COALESCE($5, ''), COALESCE($6, false))
                ON CONFLICT (user_id, topic_id, day) DO UPDATE SET
                    theory_done   = COALESCE($3, progress.theory_done),
                    practice_done = COALESCE($4, progress.practice_done),
                    note          = COALESCE($5, progress.note),
                    bookmarked    = COALESCE($6, progress.bookmarked),
                    updated_at    = now()
                RETURNING theory_done, practice_done
            )
            INSERT INTO activity (user_id, topic_id, kind, ref)
            SELECT $7, $1, k.kind, 'day-' || $2
            FROM up LEFT JOIN old ON true
            CROSS JOIN LATERAL (VALUES
                ('theory',   up.theory_done   AND NOT COALESCE(old.theory_done, false)),
                ('practice', up.practice_done AND NOT COALESCE(old.practice_done, false))) AS k(kind, fresh)
            WHERE k.fresh
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)theory ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)practice ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)note ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)bookmarked ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.AddWithValue(user);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<List<(string Topic, int Day, string Note, bool Bookmarked, DateTime UpdatedAt)>> GetMarkedAsync(int user)
    {
        await using var cmd = source.CreateCommand(
            "SELECT topic_id, day, note, bookmarked, updated_at FROM progress WHERE user_id = $1 AND (note <> '' OR bookmarked) ORDER BY updated_at DESC");
        cmd.Parameters.AddWithValue(user);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<(string, int, string, bool, DateTime)>();
        while (await r.ReadAsync()) result.Add((r.GetString(0), r.GetInt32(1), r.GetString(2), r.GetBoolean(3), r.GetDateTime(4)));
        return result;
    }
}
