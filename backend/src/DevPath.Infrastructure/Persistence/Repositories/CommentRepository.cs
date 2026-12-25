using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Social;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class CommentRepository(NpgsqlDataSource source) : ICommentRepository
{
    public async Task<List<Comment>> GetAsync(string topic, int day, int limit)
    {
        await using var cmd = source.CreateCommand("""
            SELECT * FROM (
                SELECT c.id, c.user_id, u.display_name, c.body, c.created_at, u.avatar_version
                FROM comments c JOIN users u ON u.id = c.user_id
                WHERE c.topic_id = $1 AND c.day = $2 ORDER BY c.created_at DESC, c.id DESC LIMIT $3
            ) latest ORDER BY created_at, id
            """);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Comment>();
        while (await r.ReadAsync()) result.Add(new Comment(r.GetInt64(0), r.GetInt32(1), r.GetString(2), r.GetString(3), r.GetDateTime(4), r.GetInt32(5)));
        return result;
    }

    public async Task<Comment> AddAsync(int user, string topic, int day, string body)
    {
        await using var cmd = source.CreateCommand("""
            WITH c AS (INSERT INTO comments (user_id, topic_id, day, body) VALUES ($1, $2, $3, $4) RETURNING id, user_id, body, created_at)
            SELECT c.id, c.user_id, u.display_name, c.body, c.created_at, u.avatar_version FROM c JOIN users u ON u.id = c.user_id
            """);
        cmd.Parameters.AddWithValue(user);
        cmd.Parameters.AddWithValue(topic);
        cmd.Parameters.AddWithValue(day);
        cmd.Parameters.AddWithValue(body);
        await using var r = await cmd.ExecuteReaderAsync();
        await r.ReadAsync();
        return new Comment(r.GetInt64(0), r.GetInt32(1), r.GetString(2), r.GetString(3), r.GetDateTime(4), r.GetInt32(5));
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
}
