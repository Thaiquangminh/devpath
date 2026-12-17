using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Stats.Response;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Stats;

public sealed class StatsService(ITopicCatalog catalog, ILearningStateService learning, IUserDataRepository repository,
    IUserRepository users, ICurrentUser user) : IStatsService
{
    private const int RecentCount = 12;

    public async Task<StatsResponse> GetAsync(int offsetMinutes)
    {
        var offset = Offset(offsetMinutes);
        var activity = await repository.GetActivityAsync(user.Id);
        DateOnly Local(DateTime utc) => DateOnly.FromDateTime(utc + offset);

        var days = activity.GroupBy(a => Local(a.CreatedAt)).ToDictionary(g => g.Key, g => g.Count());
        var today = Local(DateTime.UtcNow);
        var (streak, longest) = Streaks(days.Keys.ToHashSet(), today);

        var topics = new List<TopicStatsResponse>();
        var titles = new Dictionary<(string, string), string>();
        var allAttempts = new List<Attempt>();
        foreach (var topic in catalog.All.Where(t => t.Status == "ready"))
        {
            var state = await learning.GetAsync(topic);
            foreach (var n in state.Nodes) titles[(topic.Id, n.Id)] = n.Day is null ? n.Title : $"Ngày {n.Day}. {n.Title}";
            allAttempts.AddRange(state.Attempts);
            var lessons = state.Nodes.Where(n => n.Type == "day").ToList();
            var last = activity.LastOrDefault(a => a.TopicId == topic.Id)?.CreatedAt;
            var doneHere = lessons.Count(n => n.Status == "done");
            // Tốc độ: số bài khác nhau có tick trong 14 ngày qua, quy ra mỗi tuần
            var since = DateTime.UtcNow.AddDays(-14);
            var perWeek = activity.Where(a => a.TopicId == topic.Id && a.Kind != "quiz" && a.CreatedAt >= since)
                .Select(a => a.Ref).Distinct().Count() / 2.0;
            var remaining = lessons.Count - doneHere;
            DateOnly? finish = perWeek > 0 && remaining > 0 ? today.AddDays((int)Math.Ceiling(remaining / perWeek * 7)) : null;
            topics.Add(new TopicStatsResponse(topic.Id, topic.Title, state.Nodes.Count(n => n.Status == "done"), state.Nodes.Count,
                doneHere, lessons.Count, Average(state.Attempts),
                state.Nodes.FirstOrDefault(n => n.Status != "done"), last, Math.Round(perWeek, 1), finish));
        }

        var names = catalog.All.ToDictionary(t => t.Id, t => t.Title);
        var recent = activity.AsEnumerable().Reverse()
            .Where(a => titles.ContainsKey((a.TopicId, a.Ref)))
            .Take(RecentCount)
            .Select(a => new RecentResponse(a.TopicId, names[a.TopicId], a.Kind, a.Ref, titles[(a.TopicId, a.Ref)], a.CreatedAt))
            .ToList();

        var lessonsDone = topics.Sum(t => t.LessonsDone);
        var hours = activity.Select(a => (a.CreatedAt + offset).Hour).ToList();
        var badges = Badges(lessonsDone, longest, days.Count, allAttempts, hours, topics.Any(t => t.Total > 0 && t.Done == t.Total));

        return new StatsResponse(streak, longest, days.GetValueOrDefault(today), days.Count,
            days.ToDictionary(d => d.Key.ToString("yyyy-MM-dd"), d => d.Value),
            lessonsDone, topics.Sum(t => t.Lessons),
            allAttempts.Count, allAttempts.Count(a => a.Passed), Average(allAttempts), topics, recent, badges);
    }

    public async Task<List<LeaderboardEntryResponse>> GetLeaderboardAsync(int offsetMinutes)
    {
        var offset = Offset(offsetMinutes);
        var now = DateTime.UtcNow;
        var today = DateOnly.FromDateTime(now + offset);
        // Chuỗi ngày dài nhất có thể tính được trong 400 ngày là đủ cho bảng xếp hạng
        var rows = await users.ActivitySinceAsync(now.AddDays(-400));
        return rows
            .Select(r =>
            {
                var days = r.Activity.Select(a => DateOnly.FromDateTime(a + offset)).ToHashSet();
                return (r.Id, r.DisplayName,
                    Week: r.Activity.Count(a => a >= now.AddDays(-7)),
                    Streak: Streaks(days, today).Current,
                    Active: days.Count(d => d > today.AddDays(-30)));
            })
            .OrderByDescending(x => x.Week).ThenByDescending(x => x.Streak).ThenByDescending(x => x.Active).ThenBy(x => x.Id)
            .Select((x, i) => new LeaderboardEntryResponse(i + 1, x.DisplayName, x.Week, x.Streak, x.Active, x.Id == user.Id))
            .ToList();
    }

    private static TimeSpan Offset(int minutes) => TimeSpan.FromMinutes(-Math.Clamp(minutes, -14 * 60, 14 * 60));

    private static int Average(List<Attempt> attempts) =>
        attempts.Count == 0 ? 0 : (int)Math.Round(attempts.Average(a => a.Total == 0 ? 0 : a.Score * 100.0 / a.Total));

    private static List<BadgeResponse> Badges(int lessons, int longest, int activeDays, List<Attempt> attempts, List<int> hours, bool topicDone)
    {
        BadgeResponse B(string id, string icon, string title, string description, int progress, int target) =>
            new(id, icon, title, description, progress >= target, Math.Min(progress, target), target);
        return
        [
            B("first-lesson", "🌱", "Bước đầu tiên", "Học xong bài đầu tiên", lessons, 1),
            B("lessons-10", "📘", "Chăm chỉ", "Học xong 10 bài", lessons, 10),
            B("lessons-50", "📚", "Bền bỉ", "Học xong 50 bài", lessons, 50),
            B("lessons-100", "🏛️", "Trăm bài", "Học xong 100 bài", lessons, 100),
            B("streak-3", "🔥", "Khởi động", "Học 3 ngày liên tiếp", longest, 3),
            B("streak-7", "⚡", "Một tuần không nghỉ", "Học 7 ngày liên tiếp", longest, 7),
            B("streak-30", "🌋", "Kỷ luật thép", "Học 30 ngày liên tiếp", longest, 30),
            B("days-60", "📅", "Thói quen", "Có học trong 60 ngày khác nhau", activeDays, 60),
            B("quiz-pass", "✅", "Qua cửa", "Đạt một bài test", attempts.Count(a => a.Passed), 1),
            B("quiz-perfect", "💯", "Điểm tuyệt đối", "Đúng hết một bài test", attempts.Count(a => a.Total > 0 && a.Score == a.Total), 1),
            B("quiz-20", "🎯", "Thi không sợ", "Làm 20 lần test", attempts.Count, 20),
            B("early-bird", "🌅", "Chim sớm", "Học trước 7 giờ sáng", hours.Count(h => h is >= 4 and < 7), 1),
            B("night-owl", "🦉", "Cú đêm", "Học sau 11 giờ đêm", hours.Count(h => h >= 23 || h < 4), 1),
            B("topic-done", "🏆", "Về đích", "Hoàn thành trọn một chủ đề", topicDone ? 1 : 0, 1),
        ];
    }

    /// <summary>Chuỗi hiện tại tính tới hôm nay; hôm nay chưa học thì chuỗi tới hôm qua vẫn còn giữ.</summary>
    public static (int Current, int Longest) Streaks(HashSet<DateOnly> active, DateOnly today)
    {
        var longest = 0;
        foreach (var d in active.Where(d => !active.Contains(d.AddDays(-1))))
        {
            var length = 1;
            while (active.Contains(d.AddDays(length))) length++;
            longest = Math.Max(longest, length);
        }
        var start = active.Contains(today) ? today : today.AddDays(-1);
        var current = 0;
        while (active.Contains(start.AddDays(-current))) current++;
        return (current, longest);
    }
}
