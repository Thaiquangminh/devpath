using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Auth;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class AccountRepository(NpgsqlDataSource source) : IAccountRepository
{
    public async Task AddTokenAsync(string hash, EmailToken token, TimeSpan life)
    {
        await using var batch = source.CreateBatch();
        Add(batch, "DELETE FROM email_tokens WHERE created_at < now() - interval '7 days'");
        Add(batch, "UPDATE email_tokens SET used_at = now() WHERE user_id = $1 AND kind = $2 AND used_at IS NULL", token.UserId, token.Kind);
        Add(batch, "INSERT INTO email_tokens (token_hash, user_id, kind, email, expires_at) VALUES ($1, $2, $3, $4, now() + $5)",
            hash, token.UserId, token.Kind, token.Email, life);
        await batch.ExecuteNonQueryAsync();
    }

    public async Task<EmailToken?> UseTokenAsync(string hash, string kind)
    {
        await using var cmd = Command("""
            UPDATE email_tokens SET used_at = now()
            WHERE token_hash = $1 AND kind = $2 AND used_at IS NULL AND expires_at > now()
            RETURNING user_id, kind, email
            """, hash, kind);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? new EmailToken(r.GetInt32(0), r.GetString(1), r.GetString(2)) : null;
    }

    public async Task ClearTokensAsync(int user)
    {
        await using var cmd = Command("UPDATE email_tokens SET used_at = now() WHERE user_id = $1 AND used_at IS NULL", user);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<(int Count, DateTime? Last)> SentAsync(string email)
    {
        await using var cmd = Command("SELECT count(*)::int, max(created_at) FROM email_tokens WHERE email = $1 AND created_at > now() - interval '24 hours'", email);
        await using var r = await cmd.ExecuteReaderAsync();
        await r.ReadAsync();
        return (r.GetInt32(0), r.IsDBNull(1) ? null : r.GetDateTime(1));
    }

    public async Task<int> SetAvatarAsync(int user, string contentType, byte[] data)
    {
        await using var cmd = Command("""
            WITH saved AS (
                INSERT INTO user_avatars (user_id, content_type, data) VALUES ($1, $2, $3)
                ON CONFLICT (user_id) DO UPDATE SET content_type = excluded.content_type, data = excluded.data RETURNING user_id)
            -- Đếm theo giây để gỡ ảnh (về 0) rồi đặt lại cũng không trùng số cũ mà trình duyệt đang nhớ
            UPDATE users SET avatar_version = greatest(avatar_version + 1, extract(epoch FROM now())::int) WHERE id IN (SELECT user_id FROM saved) RETURNING avatar_version
            """, user, contentType, data);
        return (int)(await cmd.ExecuteScalarAsync())!;
    }

    public async Task RemoveAvatarAsync(int user)
    {
        await using var batch = source.CreateBatch();
        Add(batch, "DELETE FROM user_avatars WHERE user_id = $1", user);
        Add(batch, "UPDATE users SET avatar_version = 0 WHERE id = $1", user);
        await batch.ExecuteNonQueryAsync();
    }

    public async Task<(string ContentType, byte[] Data)?> GetAvatarAsync(int user)
    {
        await using var cmd = Command("SELECT content_type, data FROM user_avatars WHERE user_id = $1", user);
        await using var r = await cmd.ExecuteReaderAsync();
        return await r.ReadAsync() ? (r.GetString(0), r.GetFieldValue<byte[]>(1)) : null;
    }

    private NpgsqlCommand Command(string sql, params object[] values)
    {
        var cmd = source.CreateCommand(sql);
        foreach (var v in values) cmd.Parameters.AddWithValue(v);
        return cmd;
    }

    private static void Add(NpgsqlBatch batch, string sql, params object[] values)
    {
        var c = new NpgsqlBatchCommand(sql);
        foreach (var v in values) c.Parameters.AddWithValue(v);
        batch.BatchCommands.Add(c);
    }
}
