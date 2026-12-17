using DevPath.Api.Models.Learning;
using Npgsql;

namespace DevPath.Api.Data.Repository;

public sealed class LearningDataRepository(NpgsqlDataSource source) : ILearningDataRepository
{
    public async Task<(Dictionary<int, Progress> Progress, List<Attempt> Attempts)> GetAsync(int user, string topic)
    {
        // Một lô hai câu lệnh: một lượt đi về tới database
        await using var batch = source.CreateBatch();
        batch.BatchCommands.Add(Command("SELECT day, theory_done, practice_done, note, bookmarked FROM progress WHERE user_id = $1 AND topic_id = $2", user, topic));
        batch.BatchCommands.Add(Command("SELECT quiz_id, score, total, passed, created_at FROM quiz_attempts WHERE user_id = $1 AND topic_id = $2 ORDER BY id", user, topic));
        await using var r = await batch.ExecuteReaderAsync();

        var progress = new Dictionary<int, Progress>();
        while (await r.ReadAsync()) progress[r.GetInt32(0)] = new Progress(r.GetBoolean(1), r.GetBoolean(2), r.GetString(3), r.GetBoolean(4));

        var attempts = new List<Attempt>();
        await r.NextResultAsync();
        while (await r.ReadAsync()) attempts.Add(new Attempt(r.GetString(0), r.GetInt32(1), r.GetInt32(2), r.GetBoolean(3), r.GetDateTime(4)));
        return (progress, attempts);
    }

    private static NpgsqlBatchCommand Command(string sql, int user, string topic)
    {
        var command = new NpgsqlBatchCommand(sql);
        command.Parameters.Add(new NpgsqlParameter<int> { TypedValue = user });
        command.Parameters.Add(new NpgsqlParameter<string> { TypedValue = topic });
        return command;
    }
}
