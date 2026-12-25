using DevPath.Application.Abstractions.Persistence;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class ProgressRepository(NpgsqlDataSource source) : IProgressRepository
{
    /// <summary>Tham số null nghĩa là giữ nguyên giá trị cũ.</summary>
    public async Task SaveAsync(int user, string topic, int day, bool? theory, bool? practice, string? note, bool? bookmarked = null)
    {
        // Một câu lệnh: cập nhật tiến độ, và ghi nhật ký cho phần vừa xong. Mỗi phần chỉ được ghi một lần,
        // để bỏ tick rồi tick lại không làm tăng thống kê và điểm xếp hạng.
        await using var cmd = source.CreateCommand("""
            WITH up AS (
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
            FROM up CROSS JOIN LATERAL (VALUES ('theory', $3 AND up.theory_done), ('practice', $4 AND up.practice_done)) AS k(kind, ticked)
            WHERE k.ticked AND NOT EXISTS (
                SELECT 1 FROM activity a WHERE a.user_id = $7 AND a.topic_id = $1 AND a.kind = k.kind AND a.ref = 'day-' || $2)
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
