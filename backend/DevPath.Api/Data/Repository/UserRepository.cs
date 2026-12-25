using DevPath.Api.Models.Auth;
using Npgsql;

namespace DevPath.Api.Data.Repository;

public sealed class UserRepository(NpgsqlDataSource source) : IUserRepository
{
    private const string Columns = "id, username, display_name, password_hash, is_admin, session_stamp, created_at";

    public Task<User?> GetAsync(int id) => One($"SELECT {Columns} FROM users WHERE id = $1", id);

    public Task<User?> FindAsync(string username) => One($"SELECT {Columns} FROM users WHERE username = $1", username);

    public async Task<bool> AnyAsync()
    {
        await using var cmd = source.CreateCommand("SELECT EXISTS (SELECT 1 FROM users)");
        return (bool)(await cmd.ExecuteScalarAsync())!;
    }

    public async Task<User?> CreateAsync(string username, string displayName, string passwordHash)
    {
        await using var connection = await source.OpenConnectionAsync();
        await using var tx = await connection.BeginTransactionAsync();
        // Khóa bảng để hai người đăng ký cùng lúc không cùng thành "người đầu tiên"
        await using (var lockCmd = new NpgsqlCommand("LOCK TABLE users IN SHARE ROW EXCLUSIVE MODE", connection, tx))
            await lockCmd.ExecuteNonQueryAsync();

        await using var insert = new NpgsqlCommand($"""
            INSERT INTO users (username, display_name, password_hash, is_admin)
            VALUES ($1, $2, $3, NOT EXISTS (SELECT 1 FROM users))
            ON CONFLICT (username) DO NOTHING
            RETURNING {Columns}
            """, connection, tx);
        insert.Parameters.AddWithValue(username);
        insert.Parameters.AddWithValue(displayName);
        insert.Parameters.AddWithValue(passwordHash);
        User? user;
        await using (var r = await insert.ExecuteReaderAsync())
            user = await r.ReadAsync() ? Read(r) : null;
        if (user is null) return null;

        if (user.IsAdmin)
        {
            await using var claim = new NpgsqlBatch(connection, tx);
            foreach (var table in new[] { "progress", "quiz_attempts", "activity" })
            {
                var c = new NpgsqlBatchCommand($"UPDATE {table} SET user_id = $1 WHERE user_id = 0");
                c.Parameters.Add(new NpgsqlParameter<int> { TypedValue = user.Id });
                claim.BatchCommands.Add(c);
            }
            await claim.ExecuteNonQueryAsync();
        }
        await tx.CommitAsync();
        return user;
    }

    public async Task UpdateNameAsync(int id, string displayName)
    {
        await using var cmd = source.CreateCommand("UPDATE users SET display_name = $2 WHERE id = $1");
        cmd.Parameters.AddWithValue(id);
        cmd.Parameters.AddWithValue(displayName);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<int> UpdatePasswordAsync(int id, string passwordHash)
    {
        await using var cmd = source.CreateCommand("UPDATE users SET password_hash = $2, session_stamp = session_stamp + 1 WHERE id = $1 RETURNING session_stamp");
        cmd.Parameters.AddWithValue(id);
        cmd.Parameters.AddWithValue(passwordHash);
        return (int)(await cmd.ExecuteScalarAsync())!;
    }

    public async Task DeleteAsync(int id)
    {
        await using var batch = source.CreateBatch();   // một lô chạy trong một giao dịch ngầm
        foreach (var sql in new[]
                 {
                     "DELETE FROM progress WHERE user_id = $1",
                     "DELETE FROM quiz_attempts WHERE user_id = $1",
                     "DELETE FROM activity WHERE user_id = $1",
                     "DELETE FROM review_cards WHERE user_id = $1",
                     "DELETE FROM comments WHERE user_id = $1",
                     "DELETE FROM cards WHERE user_id = $1",
                     "DELETE FROM highlights WHERE user_id = $1",
                     "DELETE FROM vocab_words WHERE user_id = $1",
                     "DELETE FROM english_log WHERE user_id = $1",
                     "DELETE FROM english_tests WHERE user_id = $1",
                     "DELETE FROM toeic_attempts WHERE user_id = $1",
                     "DELETE FROM mock_attempts WHERE user_id = $1",
                     "DELETE FROM users WHERE id = $1",
                     "UPDATE users SET is_admin = true WHERE id = (SELECT min(id) FROM users) AND NOT EXISTS (SELECT 1 FROM users WHERE is_admin)",
                 })
        {
            var c = new NpgsqlBatchCommand(sql);
            if (sql.Contains("$1")) c.Parameters.Add(new NpgsqlParameter<int> { TypedValue = id });
            batch.BatchCommands.Add(c);
        }
        await batch.ExecuteNonQueryAsync();
    }

    public async Task<List<(int Id, string DisplayName, int Week, HashSet<DateOnly> Days)>> ActivitySinceAsync(DateTime since, DateTime week, TimeSpan offset)
    {
        await using var cmd = source.CreateCommand("""
            SELECT u.id, u.display_name, count(a.id) FILTER (WHERE a.created_at >= $2)::int,
                COALESCE(array_agg(DISTINCT ((a.created_at AT TIME ZONE 'UTC') + $3)::date) FILTER (WHERE a.id IS NOT NULL), '{}')
            FROM users u LEFT JOIN activity a ON a.user_id = u.id AND a.created_at >= $1
            GROUP BY u.id ORDER BY u.id
            """);
        cmd.Parameters.AddWithValue(since);
        cmd.Parameters.AddWithValue(week);
        cmd.Parameters.AddWithValue(offset);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<(int, string, int, HashSet<DateOnly>)>();
        while (await r.ReadAsync()) result.Add((r.GetInt32(0), r.GetString(1), r.GetInt32(2), r.GetFieldValue<DateOnly[]>(3).ToHashSet()));
        return result;
    }

    private async Task<User?> One(string sql, object value)
    {
        await using var cmd = source.CreateCommand(sql);
        cmd.Parameters.AddWithValue(value);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    private static User Read(NpgsqlDataReader r) =>
        new(r.GetInt32(0), r.GetString(1), r.GetString(2), r.GetString(3), r.GetBoolean(4), r.GetInt32(5), r.GetDateTime(6));
}
