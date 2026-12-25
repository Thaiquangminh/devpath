using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Learning;
using Npgsql;
using NpgsqlTypes;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class LearningDataRepository(NpgsqlDataSource source) : ILearningDataRepository
{
    public async Task<Dictionary<string, LearningData>> GetAsync(int user, string? topic = null)
    {
        // Một lô hai câu lệnh: một lượt đi về tới database
        await using var batch = source.CreateBatch();
        batch.BatchCommands.Add(Command("SELECT topic_id, day, theory_done, practice_done, note, bookmarked FROM progress WHERE user_id = $1 AND ($2 IS NULL OR topic_id = $2)", user, topic));
        batch.BatchCommands.Add(Command("SELECT topic_id, quiz_id, score, total, passed, created_at, attempt_no FROM quiz_attempts WHERE user_id = $1 AND ($2 IS NULL OR topic_id = $2) ORDER BY id", user, topic));
        await using var r = await batch.ExecuteReaderAsync();

        var result = new Dictionary<string, LearningData>();
        LearningData Of(string id) => result.TryGetValue(id, out var d) ? d : result[id] = new LearningData(new(), []);
        while (await r.ReadAsync())
            Of(r.GetString(0)).Progress[r.GetInt32(1)] = new Progress(r.GetBoolean(2), r.GetBoolean(3), r.GetString(4), r.GetBoolean(5));
        await r.NextResultAsync();
        while (await r.ReadAsync())
            Of(r.GetString(0)).Attempts.Add(new Attempt(r.GetString(1), r.GetInt32(2), r.GetInt32(3), r.GetBoolean(4), r.GetDateTime(5), r.GetInt32(6)));
        return result;
    }

    private static NpgsqlBatchCommand Command(string sql, int user, string? topic)
    {
        var command = new NpgsqlBatchCommand(sql);
        command.Parameters.Add(new NpgsqlParameter<int> { TypedValue = user });
        command.Parameters.Add(new NpgsqlParameter { Value = (object?)topic ?? DBNull.Value, NpgsqlDbType = NpgsqlDbType.Text });
        return command;
    }
}
