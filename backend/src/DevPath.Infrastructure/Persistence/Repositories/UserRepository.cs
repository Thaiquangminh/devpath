using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Auth;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class UserRepository(NpgsqlDataSource source) : IUserRepository
{
    private const string Columns = "id, username, display_name, password_hash, is_admin, session_stamp, created_at, email, email_verified_at, bio, avatar_version";

    public Task<User?> GetAsync(int id) => One($"SELECT {Columns} FROM users WHERE id = $1", id);

    public Task<User?> FindAsync(string username) => One($"SELECT {Columns} FROM users WHERE username = $1", username);

    public Task<User?> FindByEmailAsync(string email) => One($"SELECT {Columns} FROM users WHERE email = $1 AND email_verified_at IS NOT NULL", email);

    public async Task<bool> AnyAsync()
    {
        await using var cmd = source.CreateCommand("SELECT EXISTS (SELECT 1 FROM users)");
        return (bool)(await cmd.ExecuteScalarAsync())!;
    }

    public async Task<User?> CreateAsync(string username, string displayName, string passwordHash, string? email)
    {
        await using var connection = await source.OpenConnectionAsync();
        await using var tx = await connection.BeginTransactionAsync();
        // Khóa bảng để hai người đăng ký cùng lúc không cùng thành "người đầu tiên"
        await using (var lockCmd = new NpgsqlCommand("LOCK TABLE users IN SHARE ROW EXCLUSIVE MODE", connection, tx))
            await lockCmd.ExecuteNonQueryAsync();

        bool first;
        await using (var none = new NpgsqlCommand("SELECT NOT EXISTS (SELECT 1 FROM users)", connection, tx))
            first = (bool)(await none.ExecuteScalarAsync())!;

        await using var insert = new NpgsqlCommand($"""
            INSERT INTO users (username, display_name, password_hash, email)
            VALUES ($1, $2, $3, $4)
            ON CONFLICT (username) DO NOTHING
            RETURNING {Columns}
            """, connection, tx);
        insert.Parameters.AddWithValue(username);
        insert.Parameters.AddWithValue(displayName);
        insert.Parameters.AddWithValue(passwordHash);
        insert.Parameters.Add(Text(email));
        User? user;
        await using (var r = await insert.ExecuteReaderAsync())
            user = await r.ReadAsync() ? Read(r) : null;
        if (user is null) return null;

        if (first)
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

    public Task UpdateProfileAsync(int id, string displayName, string bio) =>
        Run("UPDATE users SET display_name = $2, bio = $3 WHERE id = $1", id, displayName, bio);

    public async Task UpdateEmailAsync(int id, string? email)
    {
        await using var cmd = source.CreateCommand("UPDATE users SET email = $2, email_verified_at = NULL WHERE id = $1");
        cmd.Parameters.AddWithValue(id);
        cmd.Parameters.Add(Text(email));
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<bool?> VerifyEmailAsync(int id, string email)
    {
        try { return await Run("UPDATE users SET email_verified_at = COALESCE(email_verified_at, now()) WHERE id = $1 AND email = $2", id, email) == 1; }
        catch (PostgresException e) when (e.SqlState == PostgresErrorCodes.UniqueViolation) { return null; }   // chỉ mục users_verified_email
    }

    public Task BumpStampAsync(int id) => Run("UPDATE users SET session_stamp = session_stamp + 1 WHERE id = $1", id);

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
                     "DELETE FROM follows WHERE follower_id = $1 OR followee_id = $1",
                     "DELETE FROM blocks WHERE user_id = $1 OR blocked_id = $1",
                     "DELETE FROM messages WHERE sender_id = $1 OR recipient_id = $1",
                     "DELETE FROM cards WHERE user_id = $1",
                     "DELETE FROM highlights WHERE user_id = $1",
                     "DELETE FROM vocab_words WHERE user_id = $1",
                     "DELETE FROM english_log WHERE user_id = $1",
                     "DELETE FROM english_tests WHERE user_id = $1",
                     "DELETE FROM toeic_attempts WHERE user_id = $1",
                     "DELETE FROM ielts_attempts WHERE user_id = $1",
                     "DELETE FROM english_mistakes WHERE user_id = $1",
                     "DELETE FROM mock_attempts WHERE user_id = $1",
                     "DELETE FROM test_points WHERE user_id = $1",
                     "DELETE FROM email_tokens WHERE user_id = $1",
                     "DELETE FROM user_avatars WHERE user_id = $1",
                     "DELETE FROM users WHERE id = $1",
                 })
        {
            var c = new NpgsqlBatchCommand(sql);
            if (sql.Contains("$1")) c.Parameters.Add(new NpgsqlParameter<int> { TypedValue = id });
            batch.BatchCommands.Add(c);
        }
        await batch.ExecuteNonQueryAsync();
    }

    private static NpgsqlParameter Text(string? value) => new() { Value = (object?)value ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text };

    private async Task<int> Run(string sql, params object[] values)
    {
        await using var cmd = source.CreateCommand(sql);
        foreach (var v in values) cmd.Parameters.AddWithValue(v);
        return await cmd.ExecuteNonQueryAsync();
    }

    private async Task<User?> One(string sql, object value)
    {
        await using var cmd = source.CreateCommand(sql);
        cmd.Parameters.AddWithValue(value);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? Read(r) : null;
    }

    private static User Read(NpgsqlDataReader r) =>
        new(r.GetInt32(0), r.GetString(1), r.GetString(2), r.GetString(3), r.GetBoolean(4), r.GetInt32(5), r.GetDateTime(6),
            r.IsDBNull(7) ? null : r.GetString(7), r.IsDBNull(8) ? null : r.GetDateTime(8), r.GetString(9), r.GetInt32(10));
}
