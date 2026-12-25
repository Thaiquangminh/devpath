using DevPath.Application.Abstractions.Persistence;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class ContentRepository(NpgsqlDataSource source) : IContentRepository
{
    public async Task<Dictionary<string, Dictionary<string, string>>> GetAllAsync()
    {
        await using var cmd = source.CreateCommand("SELECT topic_id, path, body FROM content_files");
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<string, Dictionary<string, string>>();
        while (await r.ReadAsync())
        {
            var topic = r.GetString(0);
            if (!result.TryGetValue(topic, out var files)) result[topic] = files = new();
            files[r.GetString(1)] = r.GetString(2);
        }
        return result;
    }

    public async Task<Dictionary<string, string>> GetAsync(string topicId)
    {
        await using var cmd = source.CreateCommand("SELECT path, body FROM content_files WHERE topic_id = $1");
        cmd.Parameters.AddWithValue(topicId);
        await using var r = await cmd.ExecuteReaderAsync();
        var files = new Dictionary<string, string>();
        while (await r.ReadAsync()) files[r.GetString(0)] = r.GetString(1);
        return files;
    }

    public async Task<Dictionary<string, (int Files, bool Single)>> CountAsync()
    {
        await using var cmd = source.CreateCommand("SELECT topic_id, count(*)::int, bool_or(path = 'source.md') FROM content_files GROUP BY topic_id");
        await using var r = await cmd.ExecuteReaderAsync();
        var counts = new Dictionary<string, (int, bool)>();
        while (await r.ReadAsync()) counts[r.GetString(0)] = (r.GetInt32(1), r.GetBoolean(2));
        return counts;
    }

    public async Task SaveAsync(string topicId, IReadOnlyDictionary<string, string> files, bool replace = false)
    {
        await using var connection = await source.OpenConnectionAsync();
        await using var transaction = await connection.BeginTransactionAsync();
        if (replace)
        {
            await using var delete = new NpgsqlCommand("DELETE FROM content_files WHERE topic_id = $1 AND path <> ALL($2)", connection, transaction);
            delete.Parameters.AddWithValue(topicId);
            delete.Parameters.AddWithValue(files.Keys.ToArray());
            await delete.ExecuteNonQueryAsync();
        }
        // Gửi tất cả trong một lô thay vì mỗi file một lượt
        await using var batch = new NpgsqlBatch(connection, transaction);
        foreach (var (path, body) in files)
        {
            var cmd = new NpgsqlBatchCommand("""
                INSERT INTO content_files (topic_id, path, body) VALUES ($1, $2, $3)
                ON CONFLICT (topic_id, path) DO UPDATE SET body = $3, updated_at = now()
                WHERE content_files.body IS DISTINCT FROM $3
                """);
            cmd.Parameters.Add(new NpgsqlParameter<string> { TypedValue = topicId });
            cmd.Parameters.Add(new NpgsqlParameter<string> { TypedValue = path });
            cmd.Parameters.Add(new NpgsqlParameter<string> { TypedValue = body });
            batch.BatchCommands.Add(cmd);
        }
        await batch.ExecuteNonQueryAsync();
        await transaction.CommitAsync();
    }

    public async Task<bool> DeleteTopicAsync(string topicId)
    {
        await using var cmd = source.CreateCommand("DELETE FROM content_files WHERE topic_id = $1");
        cmd.Parameters.AddWithValue(topicId);
        return await cmd.ExecuteNonQueryAsync() > 0;
    }
}
