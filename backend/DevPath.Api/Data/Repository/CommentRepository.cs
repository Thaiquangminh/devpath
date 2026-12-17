using DevPath.Api.Models.Social;
using Npgsql;

namespace DevPath.Api.Data.Repository;

public sealed class CommentRepository(NpgsqlDataSource source) : ICommentRepository
{
    public async Task<List<Comment>> GetAsync(string topic, int day)
    {
        await using var cmd = source.CreateCommand("""
            SELECT c.id, c.user_id, u.display_name, c.body, c.created_at
            FROM comments c JOIN users u ON u.id = c.user_id
            WHERE c.topic_id = $1 AND c.day = $2 ORDER BY c.created_at
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Comment>();
        while (await r.ReadAsync()) result.Add(new Comment(r.GetInt64(0), r.GetInt32(1), r.GetString(2), r.GetString(3), r.GetDateTime(4)));
        return result;
    }

    public async Task<Comment> AddAsync(int user, string topic, int day, string body)
    {
        await using var cmd = source.CreateCommand("""
            WITH c AS (INSERT INTO comments (user_id, topic_id, day, body) VALUES ($1, $2, $3, $4) RETURNING id, user_id, body, created_at)
            SELECT c.id, c.user_id, u.display_name, c.body, c.created_at FROM c JOIN users u ON u.id = c.user_id
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.AddWithValue(body);
        await using var r = await cmd.ExecuteReaderAsync();
        await r.ReadAsync();
        return new Comment(r.GetInt64(0), r.GetInt32(1), r.GetString(2), r.GetString(3), r.GetDateTime(4));
    }

    public async Task<(int UserId, string Topic, int Day)?> FindAsync(long id)
    {
        await using var cmd = source.CreateCommand("SELECT user_id, topic_id, day FROM comments WHERE id = $1");
        cmd.Parameters.AddWithValue(id);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? (r.GetInt32(0), r.GetString(1), r.GetInt32(2)) : null;
    }

    public async Task DeleteAsync(long id)
    {
        await using var cmd = source.CreateCommand("DELETE FROM comments WHERE id = $1");
        cmd.Parameters.AddWithValue(id);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<Dictionary<int, int>> CountAsync(string topic)
    {
        await using var cmd = source.CreateCommand("SELECT day, count(*)::int FROM comments WHERE topic_id = $1 GROUP BY day");
        cmd.Parameters.AddWithValue(topic);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new Dictionary<int, int>();
        while (await r.ReadAsync()) result[r.GetInt32(0)] = r.GetInt32(1);
        return result;
    }
}
