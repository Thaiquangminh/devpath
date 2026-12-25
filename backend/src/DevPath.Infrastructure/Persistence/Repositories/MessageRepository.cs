using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Social;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class MessageRepository(NpgsqlDataSource source) : IMessageRepository
{
    private const string Columns = "id, sender_id, recipient_id, body, created_at, read_at";

    public async Task<List<ChatSummary>> ChatsAsync(int me, int limit)
    {
        await using var cmd = source.CreateCommand("""
            SELECT l.id, l.sender_id, l.recipient_id, l.body, l.created_at, l.read_at, u.id, u.display_name, u.avatar_version,
                (SELECT count(*) FROM messages m WHERE m.recipient_id = $1 AND m.sender_id = l.peer AND m.read_at IS NULL)::int
            FROM (
                SELECT DISTINCT ON (peer) * FROM (
                    SELECT recipient_id AS peer, * FROM messages WHERE sender_id = $1
                    UNION ALL
                    SELECT sender_id AS peer, * FROM messages WHERE recipient_id = $1
                ) mine ORDER BY peer, id DESC
            ) l JOIN users u ON u.id = l.peer
            ORDER BY l.id DESC LIMIT $2
            """);
        cmd.Parameters.AddWithValue(me);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<ChatSummary>();
        while (await r.ReadAsync()) result.Add(new ChatSummary(r.GetInt32(6), r.GetString(7), r.GetInt32(8), Read(r), r.GetInt32(9)));
        return result;
    }

    public async Task<List<ChatMessage>> GetAsync(int me, int peer, long? before, long? after, int limit)
    {
        await using var cmd = source.CreateCommand($"""
            SELECT {Columns} FROM messages
            WHERE ((sender_id = $1 AND recipient_id = $2) OR (sender_id = $2 AND recipient_id = $1)) AND id > $3 AND id < $4
            ORDER BY id {(after is null ? "DESC" : "ASC")} LIMIT $5
            """);
        cmd.Parameters.AddWithValue(me);
        cmd.Parameters.AddWithValue(peer);
        cmd.Parameters.AddWithValue(after ?? 0);
        cmd.Parameters.AddWithValue(before ?? long.MaxValue);
        cmd.Parameters.AddWithValue(limit);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<ChatMessage>();
        while (await r.ReadAsync()) result.Add(Read(r));
        if (after is null) result.Reverse();
        return result;
    }

    public async Task<ChatMessage?> AddAsync(int from, int to, string body)
    {
        await using var cmd = source.CreateCommand($"""
            INSERT INTO messages (sender_id, recipient_id, body)
            SELECT $1, u.id, $3 FROM users u WHERE u.id = $2 AND u.id <> $1 AND {SocialRepository.NoBlock("u.id")}
            RETURNING {Columns}
            """);
        cmd.Parameters.AddWithValue(from);
        cmd.Parameters.AddWithValue(to);
        cmd.Parameters.AddWithValue(body);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task<int> ReadAsync(int me, int peer, long upTo)
    {
        await using var cmd = source.CreateCommand("UPDATE messages SET read_at = now() WHERE recipient_id = $1 AND sender_id = $2 AND id <= $3 AND read_at IS NULL");
        cmd.Parameters.AddWithValue(me);
        cmd.Parameters.AddWithValue(peer);
        cmd.Parameters.AddWithValue(upTo);
        return await cmd.ExecuteNonQueryAsync();
    }

    public async Task<int> UnreadAsync(int me)
    {
        await using var cmd = source.CreateCommand("SELECT count(*)::int FROM messages WHERE recipient_id = $1 AND read_at IS NULL");
        cmd.Parameters.AddWithValue(me);
        return (int)(await cmd.ExecuteScalarAsync())!;
    }

    private static ChatMessage Read(NpgsqlDataReader r) =>
        new(r.GetInt64(0), r.GetInt32(1), r.GetInt32(2), r.GetString(3), r.GetDateTime(4), r.IsDBNull(5) ? null : r.GetDateTime(5));
}
