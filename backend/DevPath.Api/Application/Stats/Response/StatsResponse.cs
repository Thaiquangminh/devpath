using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Stats.Response;

/// <param name="Days">Ngày (yyyy-MM-dd, giờ địa phương) → số việc đã làm trong ngày.</param>
public record StatsResponse(int Streak, int LongestStreak, int Today, int ActiveDays, Dictionary<string, int> Days,
    int LessonsDone, int Lessons, int QuizzesTaken, int QuizzesPassed, int AverageScore,
    List<TopicStatsResponse> Topics, List<RecentResponse> Recent, List<BadgeResponse> Badges);

/// <summary>Huy hiệu thành tích. Progress/Target để vẽ thanh tiến độ cho huy hiệu chưa có.</summary>
public record BadgeResponse(string Id, string Icon, string Title, string Description, bool Earned, int Progress, int Target);

/// <param name="Week">Số việc trong 7 ngày gần nhất.</param>
/// <param name="ActiveDays">Số ngày có học trong 30 ngày gần nhất.</param>
public record LeaderboardEntryResponse(int Rank, string DisplayName, int Week, int Streak, int ActiveDays, bool IsMe);

/// <param name="PerWeek">Số bài học xong mỗi tuần, tính trên 14 ngày gần nhất.</param>
/// <param name="Finish">Ngày dự kiến học xong mọi bài nếu giữ tốc độ này; null nếu chưa đủ dữ liệu hoặc đã xong.</param>
public record TopicStatsResponse(string Id, string Title, int Done, int Total, int LessonsDone, int Lessons,
    int AverageScore, Node? Next, DateTime? LastActive, double PerWeek = 0, DateOnly? Finish = null);

/// <param name="Kind">theory, practice hoặc quiz.</param>
/// <param name="Ref">Id chặng: day-3, week-1, big-4, final.</param>
public record RecentResponse(string TopicId, string TopicTitle, string Kind, string Ref, string Title, DateTime At);
