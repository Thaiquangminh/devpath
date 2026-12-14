using DevPath.Api.Models.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Api.Data.Repository;

public sealed class ProgressRepository(NpgsqlDataSource source) : IProgressRepository
{
    public async Task<Dictionary<int, Progress>> GetAsync(string topic)
    {
        await using var cmd = source.CreateCommand("SELECT day, theory_done, practice_done, note FROM progress WHERE topic_id = $1");
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<int, Progress>();
        while (await r.ReadAsync()) result[r.GetInt32(0)] = new Progress(r.GetBoolean(1), r.GetBoolean(2), r.GetString(3));
        return result;
    }

    /// <summary>Tham số null nghĩa là giữ nguyên giá trị cũ.</summary>
    public async Task SaveAsync(string topic, int day, bool? theory, bool? practice, string? note)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO progress (topic_id, day, theory_done, practice_done, note)
            VALUES ($1, $2, COALESCE($3, false), COALESCE($4, false), COALESCE($5, ''))
            ON CONFLICT (topic_id, day) DO UPDATE SET
                theory_done   = COALESCE($3, progress.theory_done),
                practice_done = COALESCE($4, progress.practice_done),
                note          = COALESCE($5, progress.note),
                updated_at    = now()
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)theory ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)practice ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Boolean });
        cmd.Parameters.Add(new NpgsqlParameter { Value = (object?)note ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text });
        await cmd.ExecuteNonQueryAsync();
    }
}
