using Npgsql;

namespace DevPath.Infrastructure.Persistence;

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
                -- Quản trị viên: chỉ sửa tay bằng SQL, không có code nào được ghi cột này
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
            -- Theo dõi (một chiều), chặn và tin nhắn riêng giữa hai người
            CREATE TABLE IF NOT EXISTS follows (
                follower_id int         NOT NULL,
                followee_id int         NOT NULL,
                created_at  timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (follower_id, followee_id)
            );
            CREATE INDEX IF NOT EXISTS follows_followee ON follows (followee_id);
            CREATE TABLE IF NOT EXISTS blocks (
                user_id    int         NOT NULL,
                blocked_id int         NOT NULL,
                created_at timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (user_id, blocked_id)
            );
            CREATE TABLE IF NOT EXISTS messages (
                id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                sender_id    int         NOT NULL,
                recipient_id int         NOT NULL,
                body         text        NOT NULL,
                created_at   timestamptz NOT NULL DEFAULT now(),
                read_at      timestamptz
            );
            CREATE INDEX IF NOT EXISTS messages_pair ON messages (sender_id, recipient_id, id);
            CREATE INDEX IF NOT EXISTS messages_inbox ON messages (recipient_id, sender_id, id);
            CREATE INDEX IF NOT EXISTS messages_unread ON messages (recipient_id, sender_id) WHERE read_at IS NULL;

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
            -- Các lần làm đề IELTS (Listening, Reading)
            CREATE TABLE IF NOT EXISTS ielts_attempts (
                id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                user_id    int         NOT NULL,
                token      text        NOT NULL,
                test_id    text        NOT NULL,
                mode       text        NOT NULL,
                score      int         NOT NULL,
                total      int         NOT NULL,
                answers    jsonb       NOT NULL DEFAULT '{}',
                seconds    int         NOT NULL DEFAULT 0,
                created_at timestamptz NOT NULL DEFAULT now(),
                UNIQUE (user_id, token)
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
            -- Câu tiếng Anh từng làm sai và lịch ôn. (source, ref) chỉ tới câu trong content/english
            CREATE TABLE IF NOT EXISTS english_mistakes (
                user_id      int         NOT NULL,
                source       text        NOT NULL,
                ref          text        NOT NULL,
                box          int         NOT NULL,
                due          date        NOT NULL,
                last_correct boolean     NOT NULL DEFAULT false,
                wrong_count  int         NOT NULL DEFAULT 1,
                reviewed_at  timestamptz NOT NULL DEFAULT now(),
                PRIMARY KEY (user_id, source, ref)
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

            -- Link gửi qua email (xác minh, đặt lại mật khẩu). Chỉ lưu bản băm của mã
            CREATE TABLE IF NOT EXISTS email_tokens (
                token_hash text PRIMARY KEY,
                user_id    int         NOT NULL,
                kind       text        NOT NULL,
                email      text        NOT NULL,
                expires_at timestamptz NOT NULL,
                used_at    timestamptz,
                created_at timestamptz NOT NULL DEFAULT now()
            );
            CREATE INDEX IF NOT EXISTS email_tokens_email ON email_tokens (email, created_at);
            CREATE TABLE IF NOT EXISTS user_avatars (
                user_id      int   PRIMARY KEY,
                content_type text  NOT NULL,
                data         bytea NOT NULL
            );
            -- Trạng thái trí nhớ FSRS "độ bền|độ khó|ngày ôn"; null = chưa có (xem Spaced)
            ALTER TABLE review_cards ADD COLUMN IF NOT EXISTS memory text;
            ALTER TABLE cards ADD COLUMN IF NOT EXISTS memory text;
            ALTER TABLE vocab_words ADD COLUMN IF NOT EXISTS memory text;
            ALTER TABLE english_mistakes ADD COLUMN IF NOT EXISTS memory text;
            ALTER TABLE users ADD COLUMN IF NOT EXISTS email text;
            ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verified_at timestamptz;
            ALTER TABLE users ADD COLUMN IF NOT EXISTS bio text NOT NULL DEFAULT '';
            ALTER TABLE users ADD COLUMN IF NOT EXISTS avatar_version int NOT NULL DEFAULT 0;
            -- Chỉ email đã xác minh mới là duy nhất: gõ email người khác thì không chiếm được chỗ của họ
            CREATE UNIQUE INDEX IF NOT EXISTS users_verified_email ON users (email) WHERE email_verified_at IS NOT NULL;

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

            -- Sổ điểm đua top (xem PointRules). Chỉ dựng lại từ các lần thi cũ đúng một lần, lúc tạo bảng:
            -- các bảng kia khôi phục được từ file sao lưu do người dùng gửi lên, nên không dùng làm căn cứ xếp hạng
            DO $$ BEGIN
                IF to_regclass('test_points') IS NOT NULL THEN RETURN; END IF;
                CREATE TABLE test_points (
                    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                    user_id    int         NOT NULL,
                    subject    text        NOT NULL,
                    ref        text        NOT NULL,
                    score      int         NOT NULL,
                    total      int         NOT NULL,
                    points     int         NOT NULL,
                    created_at timestamptz NOT NULL DEFAULT now()
                );
                CREATE INDEX test_points_user_ref ON test_points (user_id, ref);
                CREATE INDEX test_points_created ON test_points (created_at);
                INSERT INTO test_points (user_id, subject, ref, score, total, points, created_at)
                SELECT user_id, subject, ref, score, total,
                    CASE WHEN score * 2 < total THEN 0
                         ELSE round(max * score / total * CASE WHEN row_number() OVER (PARTITION BY user_id, ref ORDER BY created_at) = 1 THEN 1 ELSE 0.7 END) END,
                    created_at
                FROM (
                    SELECT user_id, 'tech' AS subject, 'quiz:' || topic_id || ':' || quiz_id AS ref, score, total,
                        CASE WHEN quiz_id = 'final' THEN 500.0 WHEN quiz_id LIKE 'big-%' THEN 300 WHEN quiz_id LIKE 'day-%' THEN 20 ELSE 100 END AS max, created_at FROM quiz_attempts
                    UNION ALL
                    SELECT user_id, 'tech', 'mock:' || topic_id || ':' || to_char(created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD'), score, total,
                        100.0 * least(total, 20) / 20, created_at FROM mock_attempts
                    UNION ALL
                    SELECT user_id, 'english', 'quick:' || to_char(created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD'), score, total, 100, created_at FROM english_tests
                    UNION ALL
                    SELECT user_id, 'english', 'toeic:' || test_id || ':' || mode, score, total,
                        CASE WHEN mode = 'full' THEN 500 WHEN mode IN ('listening', 'reading') THEN 250 ELSE 50 END, created_at FROM toeic_attempts
                ) old
                WHERE total > 0 AND user_id > 0;
            END $$;
            """);
        await cmd.ExecuteNonQueryAsync();
    }
}
