using System.Text.Json;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Backup;
using DevPath.Domain.Learning;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class UserDataRepository(NpgsqlDataSource source) : IUserDataRepository
{
    public async Task<List<Activity>> GetActivityAsync(int user)
    {
        await using var cmd = source.CreateCommand("SELECT topic_id, kind, ref, created_at FROM activity WHERE user_id = $1 ORDER BY created_at");
        cmd.Parameters.AddWithValue(user);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<Activity>();
        while (await r.ReadAsync()) result.Add(new Activity(r.GetString(0), r.GetString(1), r.GetString(2), r.GetDateTime(3)));
        return result;
    }

    public async Task<BackupData> ExportAsync(int user)
    {
        await using var batch = source.CreateBatch();
        batch.BatchCommands.Add(Command("SELECT topic_id, day, theory_done, practice_done, note, bookmarked, updated_at FROM progress WHERE user_id = $1 ORDER BY topic_id, day", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, quiz_id, attempt_no, score, total, passed, answers::text, created_at, ARRAY(SELECT jsonb_array_elements_text(wrong)), wrong IS NULL FROM quiz_attempts WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, kind, ref, created_at FROM activity WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, day, front, back, box, due, created_at, memory FROM cards WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, day, quote, occurrence, color, created_at FROM highlights WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT word, pos, meaning, example, source, box, due, created_at, memory FROM vocab_words WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT kind, ref, score, created_at FROM english_log WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("""
            SELECT seed, score, total, vocab_score, vocab_total, grammar_score, grammar_total, reading_score, reading_total, listening_score, listening_total, seconds, created_at
            FROM english_tests WHERE user_id = $1 ORDER BY id
            """, user));
        batch.BatchCommands.Add(Command("""
            SELECT token, test_id, mode, score, total, listening, reading, parts::text, answers::text, seconds, created_at
            FROM toeic_attempts WHERE user_id = $1 ORDER BY id
            """, user));
        batch.BatchCommands.Add(Command("SELECT topic_id, question_id, box, due, last_correct, reviewed_at, memory FROM review_cards WHERE user_id = $1 ORDER BY topic_id, question_id", user));
        batch.BatchCommands.Add(Command("SELECT topic_id, seed, score, total, seconds, by_week::text, created_at FROM mock_attempts WHERE user_id = $1 ORDER BY id", user));
        batch.BatchCommands.Add(Command("SELECT source, ref, box, due, last_correct, wrong_count, reviewed_at, memory FROM english_mistakes WHERE user_id = $1 ORDER BY source, ref", user));
        batch.BatchCommands.Add(Command("SELECT token, test_id, mode, score, total, answers::text, seconds, created_at FROM ielts_attempts WHERE user_id = $1 ORDER BY id", user));
        await using var r = await batch.ExecuteReaderAsync();

        var progress = new List<BackupProgress>();
        while (await r.ReadAsync())
            progress.Add(new(r.GetString(0), r.GetInt32(1), r.GetBoolean(2), r.GetBoolean(3), r.GetString(4), r.GetBoolean(5), r.GetDateTime(6)));
        await r.NextResultAsync();
        var attempts = new List<BackupAttempt>();
        while (await r.ReadAsync())
            attempts.Add(new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetInt32(3), r.GetInt32(4), r.GetBoolean(5),
                JsonSerializer.Deserialize<Dictionary<string, int>>(r.GetString(6)) ?? new(), r.GetDateTime(7),
                r.GetBoolean(9) ? null : [.. r.GetFieldValue<string[]>(8)]));
        await r.NextResultAsync();
        var activity = new List<BackupActivity>();
        while (await r.ReadAsync()) activity.Add(new(r.GetString(0), r.GetString(1), r.GetString(2), r.GetDateTime(3)));
        await r.NextResultAsync();
        var cards = new List<BackupCard>();
        while (await r.ReadAsync())
            cards.Add(new(r.GetString(0), r.GetInt32(1), r.GetString(2), r.GetString(3), r.IsDBNull(4) ? null : r.GetInt32(4),
                DateOnly.FromDateTime(r.GetDateTime(5)), r.GetDateTime(6), r.IsDBNull(7) ? null : r.GetString(7)));
        await r.NextResultAsync();
        var highlights = new List<BackupHighlight>();
        while (await r.ReadAsync())
            highlights.Add(new(r.GetString(0), r.GetInt32(1), r.GetString(2), r.GetInt32(3), r.GetString(4), r.GetDateTime(5)));
        await r.NextResultAsync();
        var vocab = new List<BackupVocab>();
        while (await r.ReadAsync())
            vocab.Add(new(r.GetString(0), r.GetString(1), r.GetString(2), r.GetString(3), r.GetString(4), r.IsDBNull(5) ? null : r.GetInt32(5),
                r.GetFieldValue<DateOnly>(6), r.GetDateTime(7), r.IsDBNull(8) ? null : r.GetString(8)));
        await r.NextResultAsync();
        var englishLog = new List<BackupEnglishLog>();
        while (await r.ReadAsync()) englishLog.Add(new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetDateTime(3)));
        await r.NextResultAsync();
        var englishTests = new List<BackupEnglishTest>();
        while (await r.ReadAsync())
            englishTests.Add(new(r.GetInt32(0), r.GetInt32(1), r.GetInt32(2), r.GetInt32(3), r.GetInt32(4), r.GetInt32(5), r.GetInt32(6),
                r.GetInt32(7), r.GetInt32(8), r.GetInt32(9), r.GetInt32(10), r.GetInt32(11), r.GetDateTime(12)));
        await r.NextResultAsync();
        var toeic = new List<BackupToeicAttempt>();
        while (await r.ReadAsync())
            toeic.Add(new(r.GetString(0), r.GetString(1), r.GetString(2), r.GetInt32(3), r.GetInt32(4), r.IsDBNull(5) ? null : r.GetInt32(5), r.IsDBNull(6) ? null : r.GetInt32(6),
                JsonSerializer.Deserialize<List<Domain.English.ToeicPartScore>>(r.GetString(7), Web) ?? [],
                JsonSerializer.Deserialize<Dictionary<string, int>>(r.GetString(8)) ?? new(), r.GetInt32(9), r.GetDateTime(10)));
        await r.NextResultAsync();
        var reviewCards = new List<BackupReviewCard>();
        while (await r.ReadAsync())
            reviewCards.Add(new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetFieldValue<DateOnly>(3), r.IsDBNull(4) ? null : r.GetBoolean(4), r.GetDateTime(5), r.IsDBNull(6) ? null : r.GetString(6)));
        await r.NextResultAsync();
        var mocks = new List<BackupMockAttempt>();
        while (await r.ReadAsync())
            mocks.Add(new(r.GetString(0), r.GetInt32(1), r.GetInt32(2), r.GetInt32(3), r.GetInt32(4),
                JsonSerializer.Deserialize<List<BackupMockWeek>>(r.GetString(5)) ?? [], r.GetDateTime(6)));
        await r.NextResultAsync();
        var mistakes = new List<BackupEnglishMistake>();
        while (await r.ReadAsync())
            mistakes.Add(new(r.GetString(0), r.GetString(1), r.GetInt32(2), r.GetFieldValue<DateOnly>(3), r.GetBoolean(4), r.GetInt32(5), r.GetDateTime(6), r.IsDBNull(7) ? null : r.GetString(7)));
        await r.NextResultAsync();
        var ielts = new List<BackupIeltsAttempt>();
        while (await r.ReadAsync())
            ielts.Add(new(r.GetString(0), r.GetString(1), r.GetString(2), r.GetInt32(3), r.GetInt32(4),
                JsonSerializer.Deserialize<Dictionary<string, string>>(r.GetString(5)) ?? new(), r.GetInt32(6), r.GetDateTime(7)));
        return new BackupData("devpath", 1, DateTime.UtcNow, progress, attempts, activity, cards, highlights, vocab, englishLog, englishTests, toeic,
            reviewCards, mocks, mistakes, ielts);
    }

    public async Task ImportAsync(int user, BackupData data)
    {
        await using var connection = await source.OpenConnectionAsync();
        await using var transaction = await connection.BeginTransactionAsync();
        // Mỗi bảng một câu INSERT ... unnest(mảng): gửi cả bảng trong một lượt
        await using var batch = new NpgsqlBatch(connection, transaction);
        foreach (var table in new[] { "progress", "quiz_attempts", "activity" })
            batch.BatchCommands.Add(Command($"DELETE FROM {table} WHERE user_id = $1", user));
        batch.BatchCommands.Add(Command("""
            INSERT INTO progress (user_id, topic_id, day, theory_done, practice_done, note, bookmarked, updated_at)
            SELECT $8, * FROM unnest($1::text[], $2::int[], $3::bool[], $4::bool[], $5::text[], $6::bool[], $7::timestamptz[])
            """, data.Progress.Select(p => p.TopicId).ToArray(), data.Progress.Select(p => p.Day).ToArray(),
            data.Progress.Select(p => p.Theory).ToArray(), data.Progress.Select(p => p.Practice).ToArray(),
            data.Progress.Select(p => p.Note).ToArray(), data.Progress.Select(p => p.Bookmarked).ToArray(),
            data.Progress.Select(p => Utc(p.UpdatedAt)).ToArray(), user));
        batch.BatchCommands.Add(Command("""
            INSERT INTO quiz_attempts (user_id, topic_id, quiz_id, attempt_no, score, total, passed, answers, created_at, wrong)
            SELECT $9, t, q, n, s, c, p, a::jsonb, d, w::jsonb FROM unnest($1::text[], $2::text[], $3::int[], $4::int[], $5::int[], $6::bool[], $7::text[], $8::timestamptz[], $10::text[])
                AS x(t, q, n, s, c, p, a, d, w)
            """, data.Attempts.Select(a => a.TopicId).ToArray(), data.Attempts.Select(a => a.QuizId).ToArray(),
            data.Attempts.Select(a => a.AttemptNo).ToArray(), data.Attempts.Select(a => a.Score).ToArray(),
            data.Attempts.Select(a => a.Total).ToArray(), data.Attempts.Select(a => a.Passed).ToArray(),
            data.Attempts.Select(a => JsonSerializer.Serialize(a.Answers)).ToArray(), data.Attempts.Select(a => Utc(a.CreatedAt)).ToArray(), user,
            data.Attempts.Select(a => a.Wrong is null ? null : JsonSerializer.Serialize(a.Wrong)).ToArray()));
        batch.BatchCommands.Add(Command("""
            INSERT INTO activity (user_id, topic_id, kind, ref, created_at)
            SELECT $5, * FROM unnest($1::text[], $2::text[], $3::text[], $4::timestamptz[])
            """, data.Activity.Select(a => a.TopicId).ToArray(), data.Activity.Select(a => a.Kind).ToArray(),
            data.Activity.Select(a => a.Ref).ToArray(), data.Activity.Select(a => Utc(a.CreatedAt)).ToArray(), user));
        // Bản sao lưu cũ không có thẻ/highlight: giữ nguyên dữ liệu hiện có
        if (data.Cards is not null)
        {
            batch.BatchCommands.Add(Command("DELETE FROM cards WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO cards (user_id, topic_id, day, front, back, box, due, created_at, memory)
                SELECT $8, t, d, f, b, x, u, c, k FROM unnest($1::text[], $2::int[], $3::text[], $4::text[], $5::int[], $6::date[], $7::timestamptz[], $9::text[])
                    AS y(t, d, f, b, x, u, c, k)
                """, data.Cards.Select(c => c.TopicId).ToArray(), data.Cards.Select(c => c.Day).ToArray(),
                data.Cards.Select(c => c.Front).ToArray(), data.Cards.Select(c => c.Back).ToArray(),
                data.Cards.Select(c => c.Box).ToArray(), data.Cards.Select(c => c.Due).ToArray(),
                data.Cards.Select(c => Utc(c.CreatedAt)).ToArray(), user, data.Cards.Select(c => c.Memory).ToArray()));
        }
        if (data.Highlights is not null)
        {
            batch.BatchCommands.Add(Command("DELETE FROM highlights WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO highlights (user_id, topic_id, day, quote, occurrence, color, created_at)
                SELECT $7, * FROM unnest($1::text[], $2::int[], $3::text[], $4::int[], $5::text[], $6::timestamptz[])
                ON CONFLICT DO NOTHING
                """, data.Highlights.Select(h => h.TopicId).ToArray(), data.Highlights.Select(h => h.Day).ToArray(),
                data.Highlights.Select(h => h.Quote).ToArray(), data.Highlights.Select(h => h.Occurrence).ToArray(),
                data.Highlights.Select(h => h.Color).ToArray(), data.Highlights.Select(h => Utc(h.CreatedAt)).ToArray(), user));
        }
        // Phần tiếng Anh: bản sao lưu cũ không có thì giữ nguyên
        if (data.Vocab is not null)
        {
            batch.BatchCommands.Add(Command("DELETE FROM vocab_words WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO vocab_words (user_id, word, pos, meaning, example, source, box, due, created_at, memory)
                SELECT $9, w, p, m, e, s, b, d, c, k FROM unnest($1::text[], $2::text[], $3::text[], $4::text[], $5::text[], $6::int[], $7::date[], $8::timestamptz[], $10::text[])
                    AS x(w, p, m, e, s, b, d, c, k)
                ON CONFLICT (user_id, word_key) DO NOTHING
                """, data.Vocab.Select(v => v.Word).ToArray(), data.Vocab.Select(v => v.Pos).ToArray(), data.Vocab.Select(v => v.Meaning).ToArray(),
                data.Vocab.Select(v => v.Example).ToArray(), data.Vocab.Select(v => v.Source).ToArray(), data.Vocab.Select(v => v.Box).ToArray(),
                data.Vocab.Select(v => v.Due).ToArray(), data.Vocab.Select(v => Utc(v.CreatedAt)).ToArray(), user, data.Vocab.Select(v => v.Memory).ToArray()));
        }
        if (data.EnglishLog is not null)
        {
            batch.BatchCommands.Add(Command("DELETE FROM english_log WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO english_log (user_id, kind, ref, score, created_at)
                SELECT $5, * FROM unnest($1::text[], $2::text[], $3::int[], $4::timestamptz[])
                """, data.EnglishLog.Select(l => l.Kind).ToArray(), data.EnglishLog.Select(l => l.Ref).ToArray(),
                data.EnglishLog.Select(l => l.Score).ToArray(), data.EnglishLog.Select(l => Utc(l.CreatedAt)).ToArray(), user));
        }
        if (data.EnglishTests is not null)
        {
            var t = data.EnglishTests;
            batch.BatchCommands.Add(Command("DELETE FROM english_tests WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO english_tests (user_id, seed, score, total, vocab_score, vocab_total, grammar_score, grammar_total, reading_score, reading_total, listening_score, listening_total, seconds, created_at)
                SELECT $14, * FROM unnest($1::int[], $2::int[], $3::int[], $4::int[], $5::int[], $6::int[], $7::int[], $8::int[], $9::int[], $10::int[], $11::int[], $12::int[], $13::timestamptz[])
                ON CONFLICT (user_id, seed) DO NOTHING
                """, t.Select(x => x.Seed).ToArray(), t.Select(x => x.Score).ToArray(), t.Select(x => x.Total).ToArray(),
                t.Select(x => x.VocabScore).ToArray(), t.Select(x => x.VocabTotal).ToArray(), t.Select(x => x.GrammarScore).ToArray(), t.Select(x => x.GrammarTotal).ToArray(),
                t.Select(x => x.ReadingScore).ToArray(), t.Select(x => x.ReadingTotal).ToArray(), t.Select(x => x.ListeningScore).ToArray(), t.Select(x => x.ListeningTotal).ToArray(),
                t.Select(x => x.Seconds).ToArray(), t.Select(x => Utc(x.CreatedAt)).ToArray(), user));
        }
        if (data.Toeic is not null)
        {
            var t = data.Toeic;
            batch.BatchCommands.Add(Command("DELETE FROM toeic_attempts WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO toeic_attempts (user_id, token, test_id, mode, score, total, listening, reading, parts, answers, seconds, created_at)
                SELECT $12, k, i, m, s, c, l, r, p::jsonb, a::jsonb, x, d
                FROM unnest($1::text[], $2::text[], $3::text[], $4::int[], $5::int[], $6::int[], $7::int[], $8::text[], $9::text[], $10::int[], $11::timestamptz[])
                    AS y(k, i, m, s, c, l, r, p, a, x, d)
                ON CONFLICT (user_id, token) DO NOTHING
                """, t.Select(x => x.Token).ToArray(), t.Select(x => x.TestId).ToArray(), t.Select(x => x.Mode).ToArray(),
                t.Select(x => x.Score).ToArray(), t.Select(x => x.Total).ToArray(), t.Select(x => x.Listening).ToArray(), t.Select(x => x.Reading).ToArray(),
                t.Select(x => JsonSerializer.Serialize(x.Parts, Web)).ToArray(), t.Select(x => JsonSerializer.Serialize(x.Answers)).ToArray(),
                t.Select(x => x.Seconds).ToArray(), t.Select(x => Utc(x.CreatedAt)).ToArray(), user));
        }
        if (data.Ielts is not null)
        {
            var t = data.Ielts;
            batch.BatchCommands.Add(Command("DELETE FROM ielts_attempts WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO ielts_attempts (user_id, token, test_id, mode, score, total, answers, seconds, created_at)
                SELECT $9, k, i, m, s, c, a::jsonb, x, d
                FROM unnest($1::text[], $2::text[], $3::text[], $4::int[], $5::int[], $6::text[], $7::int[], $8::timestamptz[])
                    AS y(k, i, m, s, c, a, x, d)
                ON CONFLICT (user_id, token) DO NOTHING
                """, t.Select(x => x.Token).ToArray(), t.Select(x => x.TestId).ToArray(), t.Select(x => x.Mode).ToArray(),
                t.Select(x => x.Score).ToArray(), t.Select(x => x.Total).ToArray(), t.Select(x => JsonSerializer.Serialize(x.Answers)).ToArray(),
                t.Select(x => x.Seconds).ToArray(), t.Select(x => Utc(x.CreatedAt)).ToArray(), user));
        }
        if (data.ReviewCards is not null)
        {
            var c = data.ReviewCards;
            batch.BatchCommands.Add(Command("DELETE FROM review_cards WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO review_cards (user_id, topic_id, question_id, box, due, last_correct, reviewed_at, memory)
                SELECT $7, * FROM unnest($1::text[], $2::text[], $3::int[], $4::date[], $5::bool[], $6::timestamptz[], $8::text[])
                ON CONFLICT DO NOTHING
                """, c.Select(x => x.TopicId).ToArray(), c.Select(x => x.QuestionId).ToArray(), c.Select(x => x.Box).ToArray(),
                c.Select(x => x.Due).ToArray(), c.Select(x => x.LastCorrect).ToArray(), c.Select(x => Utc(x.ReviewedAt)).ToArray(), user, c.Select(x => x.Memory).ToArray()));
        }
        if (data.MockAttempts is not null)
        {
            var m = data.MockAttempts;
            batch.BatchCommands.Add(Command("DELETE FROM mock_attempts WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO mock_attempts (user_id, topic_id, seed, score, total, seconds, by_week, created_at)
                SELECT $8, t, e, s, c, x, w::jsonb, d FROM unnest($1::text[], $2::int[], $3::int[], $4::int[], $5::int[], $6::text[], $7::timestamptz[])
                    AS y(t, e, s, c, x, w, d)
                ON CONFLICT DO NOTHING
                """, m.Select(x => x.TopicId).ToArray(), m.Select(x => x.Seed).ToArray(), m.Select(x => x.Score).ToArray(), m.Select(x => x.Total).ToArray(),
                m.Select(x => x.Seconds).ToArray(), m.Select(x => JsonSerializer.Serialize(x.ByWeek)).ToArray(), m.Select(x => Utc(x.CreatedAt)).ToArray(), user));
        }
        if (data.EnglishMistakes is not null)
        {
            var m = data.EnglishMistakes;
            batch.BatchCommands.Add(Command("DELETE FROM english_mistakes WHERE user_id = $1", user));
            batch.BatchCommands.Add(Command("""
                INSERT INTO english_mistakes (user_id, source, ref, box, due, last_correct, wrong_count, reviewed_at, memory)
                SELECT $8, * FROM unnest($1::text[], $2::text[], $3::int[], $4::date[], $5::bool[], $6::int[], $7::timestamptz[], $9::text[])
                ON CONFLICT DO NOTHING
                """, m.Select(x => x.Source).ToArray(), m.Select(x => x.Ref).ToArray(), m.Select(x => x.Box).ToArray(), m.Select(x => x.Due).ToArray(),
                m.Select(x => x.LastCorrect).ToArray(), m.Select(x => x.WrongCount).ToArray(), m.Select(x => Utc(x.ReviewedAt)).ToArray(), user, m.Select(x => x.Memory).ToArray()));
        }
        await batch.ExecuteNonQueryAsync();
        await transaction.CommitAsync();
    }

    public async Task ResetTopicAsync(int user, string topicId)
    {
        await using var batch = source.CreateBatch();
        foreach (var table in new[] { "progress", "quiz_attempts", "activity", "review_cards", "highlights", "mock_attempts" })
            batch.BatchCommands.Add(Command($"DELETE FROM {table} WHERE user_id = $1 AND topic_id = $2", user, topicId));
        await batch.ExecuteNonQueryAsync();   // một lô chạy trong một giao dịch ngầm
    }

    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);

    // timestamptz chỉ nhận DateTime dạng UTC
    private static DateTime Utc(DateTime d) => d.Kind switch
    {
        DateTimeKind.Utc => d,
        DateTimeKind.Local => d.ToUniversalTime(),
        _ => DateTime.SpecifyKind(d, DateTimeKind.Utc),
    };

    private static NpgsqlBatchCommand Command(string sql, params object?[] values)
    {
        var command = new NpgsqlBatchCommand(sql);
        foreach (var v in values) command.Parameters.Add(new NpgsqlParameter { Value = v });
        return command;
    }
}
