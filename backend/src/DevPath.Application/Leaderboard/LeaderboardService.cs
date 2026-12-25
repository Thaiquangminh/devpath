using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Leaderboard.Response;
using DevPath.Domain.Leaderboard;

namespace DevPath.Application.Leaderboard;

/// <summary>Bảng xếp hạng theo điểm test. Điểm ghi ở <see cref="ScoreBook"/>, luật ở <see cref="PointRules"/>.</summary>
public sealed class LeaderboardService(IScoreRepository scores, ICurrentUser user, TimeProvider clock) : ILeaderboardService
{
    private const int Shown = 50;
    private static readonly DateTime Beginning = new(2000, 1, 1, 0, 0, 0, DateTimeKind.Utc);

    public async Task<LeaderboardResponse> GetAsync(string? period, string? subject, int offsetMinutes)
    {
        subject = subject switch { null or "" or "all" => "", ScoreBook.Tech or ScoreBook.English => subject, _ => throw new BadRequestException("Môn không hợp lệ.") };
        var now = clock.GetUtcNow().UtcDateTime;
        if (period is "all") return Build(await scores.RankAsync(Beginning, now.AddDays(1), subject), null, []);

        var (before, start, end) = Bounds(period ?? "week", now, offsetMinutes);
        return Build(await scores.RankAsync(start, end, subject), end, await scores.RankAsync(before, start, subject));
    }

    /// <summary>Đầu kỳ trước, đầu kỳ này và cuối kỳ này, theo giờ UTC.</summary>
    public static (DateTime Before, DateTime Start, DateTime End) Bounds(string period, DateTime now, int offsetMinutes)
    {
        var offset = TimeSpan.FromMinutes(-Math.Clamp(offsetMinutes, -14 * 60, 14 * 60));
        var today = (now + offset).Date;
        var (start, before, end) = period switch
        {
            "week" => Shift(today.AddDays(-(((int)today.DayOfWeek + 6) % 7)), d => d.AddDays(-7), d => d.AddDays(7)),
            "month" => Shift(new DateTime(today.Year, today.Month, 1), d => d.AddMonths(-1), d => d.AddMonths(1)),
            _ => throw new BadRequestException("Kỳ xếp hạng không hợp lệ."),
        };
        DateTime Utc(DateTime local) => DateTime.SpecifyKind(local - offset, DateTimeKind.Utc);
        return (Utc(before), Utc(start), Utc(end));

        static (DateTime, DateTime, DateTime) Shift(DateTime d, Func<DateTime, DateTime> back, Func<DateTime, DateTime> next) => (d, back(d), next(d));
    }

    private LeaderboardResponse Build(List<BoardRow> rows, DateTime? end, List<BoardRow> previous)
    {
        var all = Rank(rows);
        return new LeaderboardResponse(end, all.Count, all.Take(Shown).ToList(), all.FirstOrDefault(e => e.IsMe), Rank(previous).Take(3).ToList());
    }

    // Bằng điểm thì cùng hạng (1, 2, 2, 4…)
    private List<LeaderResponse> Rank(List<BoardRow> rows)
    {
        var result = new List<LeaderResponse>(rows.Count);
        for (var i = 0; i < rows.Count; i++)
        {
            var r = rows[i];
            var rank = i > 0 && rows[i - 1].Points == r.Points ? result[i - 1].Rank : i + 1;
            result.Add(new LeaderResponse(rank, r.UserId, r.DisplayName, r.AvatarVersion, r.Points, r.Tests, r.Accuracy, r.UserId == user.Id));
        }
        return result;
    }
}
