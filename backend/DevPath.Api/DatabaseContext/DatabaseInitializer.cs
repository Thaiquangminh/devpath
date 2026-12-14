using Npgsql;

namespace DevPath.Api.DatabaseContext;

/// <summary>Tạo bảng nếu chưa có. Chạy một lần lúc khởi động.</summary>
public sealed class DatabaseInitializer(NpgsqlDataSource source)
{
    public async Task InitAsync()
    {
        await using var cmd = source.CreateCommand("""
            CREATE TABLE IF NOT EXISTS content_files (
                topic_id   text        NOT NULL,
                path       text        NOT NULL,
                body       text        NOT NULL,
                updated_at timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (topic_id, path)
            );
            CREATE TABLE IF NOT EXISTS progress (
                topic_id      text        NOT NULL,
                day           int         NOT NULL,
                theory_done   boolean     NOT NULL DEFAULT false,
                practice_done boolean     NOT NULL DEFAULT false,
                note          text        NOT NULL DEFAULT '',
                updated_at    timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (topic_id, day)
            );
            CREATE TABLE IF NOT EXISTS quiz_attempts (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                topic_id   text        NOT NULL,
                quiz_id    text        NOT NULL,
                attempt_no int         NOT NULL,
                score      int         NOT NULL,
                total      int         NOT NULL,
                passed     boolean     NOT NULL,
                answers    jsonb       NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (topic_id, quiz_id, attempt_no)
            );
            """);
        await cmd.ExecuteNonQueryAsync();
    }
}
