using System.Text.Json;
using Npgsql;

namespace DevPath.Api.Data.Repository;

/// <summary>Một lần thi ghi bởi bản cũ: chưa lưu câu sai, đáp án còn theo mã câu kiểu cũ.</summary>
public record OldAttempt(long Id, string TopicId, string QuizId, int AttemptNo, Dictionary<string, int> Answers);

/// <summary>Đọc và chuyển dữ liệu cũ dùng mã câu hỏi theo vị trí. Chỉ dùng bởi QuestionIdUpgrade.</summary>
public interface IQuestionIdRepository
{
    Task<List<OldAttempt>> GetOldAttemptsAsync(string[] topics);

    /// <summary>Ghi đáp án theo mã mới và danh sách câu sai; đổi mã câu trong lịch ôn. Tất cả trong một giao dịch.</summary>
    Task SaveAsync(IReadOnlyList<(long Id, Dictionary<string, int> Answers, List<string> Wrong)> attempts,
        IReadOnlyList<(string Topic, string Old, string New)> renamed);
}

public sealed class QuestionIdRepository(NpgsqlDataSource source) : IQuestionIdRepository
{
    public async Task<List<OldAttempt>> GetOldAttemptsAsync(string[] topics)
    {
        await using var cmd = source.CreateCommand(
            "SELECT id, topic_id, quiz_id, attempt_no, answers::text FROM quiz_attempts WHERE wrong IS NULL AND topic_id = ANY($1)");
        cmd.Parameters.AddWithValue(topics);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<OldAttempt>();
        while (await r.ReadAsync())
            result.Add(new(r.GetInt64(0), r.GetString(1), r.GetString(2), r.GetInt32(3), JsonSerializer.Deserialize<Dictionary<string, int>>(r.GetString(4)) ?? new()));
        return result;
    }

    public async Task SaveAsync(IReadOnlyList<(long Id, Dictionary<string, int> Answers, List<string> Wrong)> attempts,
        IReadOnlyList<(string Topic, string Old, string New)> renamed)
    {
        await using var batch = source.CreateBatch();   // một lô chạy trong một giao dịch ngầm
        if (attempts.Count > 0)
            Add(batch, """
                UPDATE quiz_attempts q SET answers = x.a::jsonb, wrong = x.w::jsonb
                FROM unnest($1::bigint[], $2::text[], $3::text[]) AS x(id, a, w) WHERE q.id = x.id AND q.wrong IS NULL
                """, attempts.Select(a => a.Id).ToArray(), attempts.Select(a => JsonSerializer.Serialize(a.Answers)).ToArray(),
                attempts.Select(a => JsonSerializer.Serialize(a.Wrong)).ToArray());
        if (renamed.Count > 0)
        {
            object[] map = [renamed.Select(m => m.Topic).ToArray(), renamed.Select(m => m.Old).ToArray(), renamed.Select(m => m.New).ToArray()];
            const string from = "unnest($1::text[], $2::text[], $3::text[]) AS m(t, o, n)";
            // Đã có dòng theo mã mới thì bỏ dòng cũ để khỏi trùng khóa
            Add(batch, $"""
                DELETE FROM review_cards r USING {from} WHERE r.topic_id = m.t AND r.question_id = m.o
                    AND EXISTS (SELECT 1 FROM review_cards e WHERE e.user_id = r.user_id AND e.topic_id = m.t AND e.question_id = m.n)
                """, map);
            Add(batch, $"UPDATE review_cards r SET question_id = m.n FROM {from} WHERE r.topic_id = m.t AND r.question_id = m.o", map);
        }
        if (batch.BatchCommands.Count > 0) await batch.ExecuteNonQueryAsync();
    }

    private static void Add(NpgsqlBatch batch, string sql, params object[] values)
    {
        var command = new NpgsqlBatchCommand(sql);
        foreach (var v in values) command.Parameters.Add(new NpgsqlParameter { Value = v });
        batch.BatchCommands.Add(command);
    }
}
