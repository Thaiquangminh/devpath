using DevPath.Application.Abstractions.Persistence;
using DevPath.Domain.Leaderboard;
using Npgsql;

namespace DevPath.Infrastructure.Persistence.Repositories;

public sealed class ScoreRepository(NpgsqlDataSource source) : IScoreRepository
{
    public async Task AddAsync(int user, string subject, string reference, int score, int total, int points, int repeatPoints)
    {
        await using var cmd = source.CreateCommand("""
            INSERT INTO test_points (user_id, subject, ref, score, total, points)
            SELECT $1, $2, $3, $4, $5, CASE WHEN EXISTS (SELECT 1 FROM test_points WHERE user_id = $1 AND ref = $3) THEN $7 ELSE $6 END
            """);
        foreach (var v in new object[] { user, subject, reference, score, total, points, repeatPoints }) cmd.Parameters.AddWithValue(v);
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task<List<BoardRow>> RankAsync(DateTime since, DateTime until, string subject)
    {
        await using var cmd = source.CreateCommand("""
            WITH best AS (
                SELECT user_id, ref, max(points) AS points, sum(score) AS score, sum(total) AS total, max(created_at) AS last
                FROM test_points WHERE created_at >= $1 AND created_at < $2 AND ($3 = '' OR subject = $3) GROUP BY user_id, ref
            )
            SELECT u.id, u.display_name, u.avatar_version, sum(b.points)::int, count(*)::int, round(sum(b.score) * 100.0 / sum(b.total))::int
            FROM best b JOIN users u ON u.id = b.user_id
            GROUP BY u.id HAVING sum(b.points) > 0
            ORDER BY 4 DESC, 6 DESC, max(b.last), u.id
            """);
        cmd.Parameters.AddWithValue(since);
        cmd.Parameters.AddWithValue(until);
        cmd.Parameters.AddWithValue(subject);
        await using var r = await cmd.ExecuteReaderAsync();
        var result = new List<BoardRow>();
        while (await r.ReadAsync()) result.Add(new BoardRow(r.GetInt32(0), r.GetString(1), r.GetInt32(2), r.GetInt32(3), r.GetInt32(4), r.GetInt32(5)));
        return result;
    }
}
