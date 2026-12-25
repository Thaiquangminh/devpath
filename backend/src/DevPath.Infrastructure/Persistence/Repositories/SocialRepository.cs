using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Social;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class SocialRepository(NpgsqlDataSource source) : ISocialRepository
{
    // $1 luôn là "tôi"
    private const string Select = """
        SELECT u.id, u.display_name, u.bio, u.avatar_version,
            EXISTS (SELECT 1 FROM follows WHERE follower_id = $1 AND followee_id = u.id),
            EXISTS (SELECT 1 FROM follows WHERE follower_id = u.id AND followee_id = $1),
            EXISTS (SELECT 1 FROM blocks WHERE user_id = $1 AND blocked_id = u.id),
            EXISTS (SELECT 1 FROM blocks WHERE user_id = u.id AND blocked_id = $1),
            (SELECT count(*) FROM follows WHERE followee_id = u.id)::int AS followers
        FROM users u
        """;

    /// <summary>Điều kiện: không ai chặn ai giữa $1 và <paramref name="other"/>.</summary>
    internal static string NoBlock(string other) =>
        $"NOT EXISTS (SELECT 1 FROM blocks b WHERE (b.user_id = $1 AND b.blocked_id = {other}) OR (b.user_id = {other} AND b.blocked_id = $1))";

    // Bỏ dấu tiếng Việt: tách dấu ra khỏi chữ (NFD) rồi xóa, riêng đ phải đổi tay
    private static string Fold(string value) => $@"replace(regexp_replace(normalize(lower({value}), NFD), '[\u0300-\u036f]', '', 'g'), 'đ', 'd')";

    public async Task<List<Person>> ListAsync(int me, PeopleList list, string query, int limit)
    {
        var where = list switch
        {
            PeopleList.Following => "JOIN follows f ON f.follower_id = $1 AND f.followee_id = u.id ORDER BY f.created_at DESC, u.id",
            PeopleList.Followers => "JOIN follows f ON f.followee_id = $1 AND f.follower_id = u.id ORDER BY f.created_at DESC, u.id",
            PeopleList.Blocked => "JOIN blocks x ON x.user_id = $1 AND x.blocked_id = u.id ORDER BY x.created_at DESC, u.id",
            _ => $"""
                WHERE u.id <> $1 AND {NoBlock("u.id")} AND CASE
                    WHEN $3 = '' THEN NOT EXISTS (SELECT 1 FROM follows WHERE follower_id = $1 AND followee_id = u.id)
                    ELSE u.username = lower($3) OR strpos({Fold("u.display_name")}, {Fold("$3")}) > 0 END
                ORDER BY followers DESC, u.id
                """,
        };
        await using var cmd = source.CreateCommand($"{Select} {where} LIMIT $2");
        cmd.Parameters.AddWithValue(me);
        cmd.Parameters.AddWithValue(limit);
        if (list == PeopleList.Discover) cmd.Parameters.AddWithValue(query);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Person>();
        while (await r.ReadAsync()) result.Add(Read(r));
        return result;
    }

    public async Task<Person?> FindAsync(int me, int id)
    {
        await using var cmd = Command($"{Select} WHERE u.id = $2", me, id);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    public async Task<bool> FollowAsync(int me, int id)
    {
        await using var cmd = Command($"""
            INSERT INTO follows (follower_id, followee_id)
            SELECT $1, u.id FROM users u WHERE u.id = $2 AND u.id <> $1 AND {NoBlock("u.id")}
            ON CONFLICT DO NOTHING
            """, me, id);
        return await cmd.ExecuteNonQueryAsync() > 0;
    }

    public async Task UnfollowAsync(int me, int id)
    {
        await using var cmd = Command("DELETE FROM follows WHERE follower_id = $1 AND followee_id = $2", me, id);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task BlockAsync(int me, int id)
    {
        await using var batch = source.CreateBatch();   // một lô chạy trong một giao dịch ngầm
        foreach (var sql in new[]
                 {
                     "INSERT INTO blocks (user_id, blocked_id) SELECT $1, id FROM users WHERE id = $2 AND id <> $1 ON CONFLICT DO NOTHING",
                     "DELETE FROM follows WHERE (follower_id = $1 AND followee_id = $2) OR (follower_id = $2 AND followee_id = $1)",
                     "UPDATE messages SET read_at = now() WHERE recipient_id = $1 AND sender_id = $2 AND read_at IS NULL",
                 })
        {
            var c = new NpgsqlBatchCommand(sql);
            c.Parameters.Add(new NpgsqlParameter<int> { TypedValue = me });
            c.Parameters.Add(new NpgsqlParameter<int> { TypedValue = id });
            batch.BatchCommands.Add(c);
        }
        await batch.ExecuteNonQueryAsync();
    }

    public async Task UnblockAsync(int me, int id)
    {
        await using var cmd = Command("DELETE FROM blocks WHERE user_id = $1 AND blocked_id = $2", me, id);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<List<int>> WatchersAsync(int me)
    {
        await using var cmd = source.CreateCommand($"""
            SELECT p.id FROM (
                SELECT follower_id AS id FROM follows WHERE followee_id = $1
                UNION SELECT recipient_id FROM messages WHERE sender_id = $1
                UNION SELECT sender_id FROM messages WHERE recipient_id = $1
            ) p WHERE {NoBlock("p.id")}
            """);
        cmd.Parameters.AddWithValue(me);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<int>();
        while (await r.ReadAsync()) result.Add(r.GetInt32(0));
        return result;
    }

    private NpgsqlCommand Command(string sql, int me, int id)
    {
        var cmd = source.CreateCommand(sql);
        cmd.Parameters.AddWithValue(me);
        cmd.Parameters.AddWithValue(id);
        return cmd;
    }

    private static Person Read(NpgsqlDataReader r) => new(r.GetInt32(0), r.GetString(1), r.GetString(2), r.GetInt32(3),
        r.GetBoolean(4), r.GetBoolean(5), r.GetBoolean(6), r.GetBoolean(7), r.GetInt32(8));
}
