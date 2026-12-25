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

            -- Thẻ ghi nhớ tự tạo (ôn bằng hộp Leitner như câu hỏi test)
            CREATE TABLE IF NOT EXISTS cards (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                topic_id   text        NOT NULL DEFAULT '',
                day        int         NOT NULL DEFAULT 0,
                front      text        NOT NULL,
                back       text        NOT NULL,
                box        int,
                due        date        NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now()
            );
            CREATE INDEX IF NOT EXISTS cards_user_due ON cards (user_id, due);
            -- Đoạn chữ tô sáng trong bài học
            CREATE TABLE IF NOT EXISTS highlights (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                topic_id   text        NOT NULL,
                day        int         NOT NULL,
                quote      text        NOT NULL,
                occurrence int         NOT NULL DEFAULT 0,
                color      text        NOT NULL DEFAULT 'yellow',
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (user_id, topic_id, day, quote, occurrence)
            );
            -- Tiếng Anh: từ vựng cá nhân (word_key = chữ thường, để không trùng từ)
            CREATE TABLE IF NOT EXISTS vocab_words (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                word       text        NOT NULL,
                word_key   text        GENERATED ALWAYS AS (lower(word)) STORED,
                pos        text        NOT NULL DEFAULT '',
                meaning    text        NOT NULL,
                example    text        NOT NULL DEFAULT '',
                source     text        NOT NULL DEFAULT 'manual',
                box        int,
                due        date        NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (user_id, word_key)
            );
            -- Nhật ký học tiếng Anh: đọc to, hội thoại, kiểm tra từ... (tính chuỗi ngày và thống kê)
            CREATE TABLE IF NOT EXISTS english_log (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                kind       text        NOT NULL,
                ref        text        NOT NULL DEFAULT '',
                score      int         NOT NULL DEFAULT 0,
                created_at timestamptz NOT NULL DEFAULT now()
            );
            CREATE INDEX IF NOT EXISTS english_log_user ON english_log (user_id, created_at);
            -- Các lần thi thử tiếng Anh (đề dựng lại được từ seed)
            CREATE TABLE IF NOT EXISTS english_tests (
                id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id         int         NOT NULL,
                seed            int         NOT NULL,
                score           int         NOT NULL,
                total           int         NOT NULL,
                vocab_score     int         NOT NULL DEFAULT 0,
                vocab_total     int         NOT NULL DEFAULT 0,
                grammar_score   int         NOT NULL DEFAULT 0,
                grammar_total   int         NOT NULL DEFAULT 0,
                reading_score   int         NOT NULL DEFAULT 0,
                reading_total   int         NOT NULL DEFAULT 0,
                listening_score int         NOT NULL DEFAULT 0,
                listening_total int         NOT NULL DEFAULT 0,
                seconds         int         NOT NULL DEFAULT 0,
                created_at      timestamptz NOT NULL DEFAULT now(),
                UNIQUE (user_id, seed)
            );
            -- Các lần làm đề TOEIC. token do trình duyệt sinh lúc bắt đầu để nộp lại không bị trùng
            CREATE TABLE IF NOT EXISTS toeic_attempts (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                token      text        NOT NULL,
                test_id    text        NOT NULL,
                mode       text        NOT NULL,
                score      int         NOT NULL,
                total      int         NOT NULL,
                listening  int,
                reading    int,
                parts      jsonb       NOT NULL DEFAULT '[]',
                answers    jsonb       NOT NULL DEFAULT '{}',
                seconds    int         NOT NULL DEFAULT 0,
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (user_id, token)
            );
            -- Các lần thi thử (đề dựng lại được từ seed)
            CREATE TABLE IF NOT EXISTS mock_attempts (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                topic_id   text        NOT NULL,
                seed       int         NOT NULL,
                score      int         NOT NULL,
                total      int         NOT NULL,
                seconds    int         NOT NULL,
                by_week    jsonb       NOT NULL DEFAULT '[]',
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (user_id, topic_id, seed)
            );

            -- Nâng cấp database tạo bởi bản cũ (chưa có tài khoản, đánh dấu)
            -- Câu sai của lần thi (mảng id câu hỏi). null: lần thi của bản cũ, QuestionIdUpgrade sẽ điền
            ALTER TABLE quiz_attempts ADD COLUMN IF NOT EXISTS wrong jsonb;
            -- Lần ôn cuối đúng hay sai. Hộp 0 có hai nghĩa (vừa sai, hoặc đúng lần đầu) nên phải lưu riêng
            ALTER TABLE review_cards  ADD COLUMN IF NOT EXISTS last_correct boolean;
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
