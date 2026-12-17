using Npgsql;

namespace DevPath.Api.DatabaseContext;

/// <summary>
/// Tạo bảng nếu chưa có và nâng cấp database cũ. Chạy một lần lúc khởi động; chạy lại nhiều lần vẫn an toàn.
/// Dữ liệu học có từ trước khi có tài khoản mang user_id = 0, tài khoản đăng ký đầu tiên sẽ nhận về.
/// </summary>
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
            CREATE TABLE IF NOT EXISTS users (
                id             int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                username       text        NOT NULL UNIQUE,
                display_name   text        NOT NULL,
                password_hash  text        NOT NULL,
                is_admin       boolean     NOT NULL DEFAULT false,
                -- Tăng lên khi đổi mật khẩu: mọi phiên đăng nhập cũ hết hiệu lực
                session_stamp  int         NOT NULL DEFAULT 1,
                created_at     timestamptz NOT NULL DEFAULT now()
            );
            -- Khóa ký cookie đăng nhập, để khởi động lại (kể cả trong Docker) không bị đăng xuất
            CREATE TABLE IF NOT EXISTS data_protection_keys (
                name text PRIMARY KEY,
                xml  text NOT NULL
            );
            CREATE TABLE IF NOT EXISTS progress (
                user_id       int         NOT NULL DEFAULT 0,
                topic_id      text        NOT NULL,
                day           int         NOT NULL,
                theory_done   boolean     NOT NULL DEFAULT false,
                practice_done boolean     NOT NULL DEFAULT false,
                note          text        NOT NULL DEFAULT '',
                updated_at    timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (user_id, topic_id, day)
            );
            CREATE TABLE IF NOT EXISTS quiz_attempts (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL DEFAULT 0,
                topic_id   text        NOT NULL,
                quiz_id    text        NOT NULL,
                attempt_no int         NOT NULL,
                score      int         NOT NULL,
                total      int         NOT NULL,
                passed     boolean     NOT NULL,
                answers    jsonb       NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now()
            );
            -- Nhật ký học: mỗi lần tick xong lý thuyết, thực hành hoặc nộp test. Dùng cho chuỗi ngày học và thống kê.
            CREATE TABLE IF NOT EXISTS activity (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL DEFAULT 0,
                topic_id   text        NOT NULL,
                kind       text        NOT NULL,
                ref        text        NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now()
            );

            -- Ôn tập ngắt quãng: mỗi câu hỏi nằm ở một "hộp", hộp càng cao thì càng lâu mới phải ôn lại
            CREATE TABLE IF NOT EXISTS review_cards (
                user_id     int         NOT NULL,
                topic_id    text        NOT NULL,
                question_id text        NOT NULL,
                box         int         NOT NULL,
                due         date        NOT NULL,
                reviewed_at timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (user_id, topic_id, question_id)
            );
            -- Thảo luận dưới mỗi bài học
            CREATE TABLE IF NOT EXISTS comments (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                topic_id   text        NOT NULL,
                day        int         NOT NULL,
                body       text        NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now()
            );
            CREATE INDEX IF NOT EXISTS comments_day ON comments (topic_id, day, created_at);

            -- Nâng cấp database tạo bởi bản cũ (chưa có tài khoản, đánh dấu)
            ALTER TABLE progress      ADD COLUMN IF NOT EXISTS bookmarked boolean NOT NULL DEFAULT false;
            ALTER TABLE progress      ADD COLUMN IF NOT EXISTS user_id int NOT NULL DEFAULT 0;
            ALTER TABLE quiz_attempts ADD COLUMN IF NOT EXISTS user_id int NOT NULL DEFAULT 0;
            ALTER TABLE activity      ADD COLUMN IF NOT EXISTS user_id int NOT NULL DEFAULT 0;
            DO $$ BEGIN
                IF NOT EXISTS (SELECT 1 FROM information_schema.key_column_usage
                               WHERE table_name = 'progress' AND constraint_name = 'progress_pkey' AND column_name = 'user_id') THEN
                    ALTER TABLE progress DROP CONSTRAINT progress_pkey, ADD PRIMARY KEY (user_id, topic_id, day);
                END IF;
            END $$;
            ALTER TABLE quiz_attempts DROP CONSTRAINT IF EXISTS quiz_attempts_topic_id_quiz_id_attempt_no_key;
            CREATE UNIQUE INDEX IF NOT EXISTS quiz_attempts_user_attempt ON quiz_attempts (user_id, topic_id, quiz_id, attempt_no);
            DROP INDEX IF EXISTS activity_created;
            CREATE INDEX IF NOT EXISTS activity_user_created ON activity (user_id, created_at);

            -- Lần đầu có bảng activity: dựng lại nhật ký từ dữ liệu cũ
            INSERT INTO activity (user_id, topic_id, kind, ref, created_at)
            SELECT * FROM (
                SELECT user_id, topic_id, 'theory', 'day-' || day, updated_at FROM progress WHERE theory_done
                UNION ALL
                SELECT user_id, topic_id, 'quiz', quiz_id, created_at FROM quiz_attempts
            ) old
            WHERE NOT EXISTS (SELECT 1 FROM activity);
            """);
        await cmd.ExecuteNonQueryAsync();
    }
}
