using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Learning;
using DevPath.Application.Stats.Response;
using DevPath.Domain.Learning;

namespace DevPath.Application.Stats;

public sealed class StatsService(ITopicCatalog catalog, ILearningStateService learning, IUserDataRepository repository,
    ICurrentUser user) : IStatsService
{
    private const int RecentCount = 12;

    public async Task<StatsResponse> GetAsync(int offsetMinutes)
    {
        var offset = Offset(offsetMinutes);
        var activity = await repository.GetActivityAsync(user.Id);
        DateOnly Local(DateTime utc) => DateOnly.FromDateTime(utc + offset);

        var days = activity.GroupBy(a => Local(a.CreatedAt)).ToDictionary(g => g.Key, g => g.Count());
        var today = Local(DateTime.UtcNow);
        var (streak, longest, freezes) = StreakState(days.Keys.ToHashSet(), today);

        var topics = new List<TopicStatsResponse>();
        var titles = new Dictionary<(string, string), string>();
        var allAttempts = new List<Attempt>();
        var states = await learning.GetAllAsync();
        var byTopic = activity.ToLookup(a => a.TopicId);
        foreach (var topic in catalog.All)
        {
            if (!states.TryGetValue(topic.Id, out var state)) continue;
            foreach (var n in state.Nodes) titles[(topic.Id, n.Id)] = n.Day is null ? n.Title : $"Ngày {n.Day}. {n.Title}";
            allAttempts.AddRange(state.Attempts);
            var lessons = state.Nodes.Where(n => n.Type == "day").ToList();
            var last = byTopic[topic.Id].LastOrDefault()?.CreatedAt;
            var doneHere = lessons.Count(n => n.Status == "done");
            // Tốc độ: số bài khác nhau có tick trong 14 ngày qua, quy ra mỗi tuần
            var since = DateTime.UtcNow.AddDays(-14);
            var perWeek = byTopic[topic.Id].Where(a => a.Kind != "quiz" && a.CreatedAt >= since)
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
            allAttempts.Count, allAttempts.Count(a => a.Passed), Average(allAttempts), topics, recent, badges, freezes);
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

    private const int DaysPerFreeze = 7, MaxFreezes = 2;

    /// <summary>Chuỗi hiện tại tính tới hôm nay; hôm nay chưa học thì chuỗi tới hôm qua vẫn còn giữ.</summary>
    public static (int Current, int Longest) Streaks(HashSet<DateOnly> active, DateOnly today)
    {
        var (current, longest, _) = StreakState(active, today);
        return (current, longest);
    }

    /// <summary>
    /// Cứ <see cref="DaysPerFreeze"/> ngày học trong một chuỗi được thêm một lượt đóng băng (giữ tối đa <see cref="MaxFreezes"/>).
    /// Lỡ một ngày thì tự dùng một lượt để chuỗi không đứt; ngày đó không được cộng vào độ dài chuỗi.
    /// Tính lại từ lịch sử học nên không cần lưu gì thêm.
    /// </summary>
    public static (int Current, int Longest, int Freezes) StreakState(HashSet<DateOnly> active, DateOnly today)
    {
        if (active.Count == 0) return (0, 0, 0);
        int run = 0, longest = 0, freezes = 0;
        var last = active.Max() > today ? active.Max() : today;
        for (var day = active.Min(); day <= last; day = day.AddDays(1))
        {
            if (active.Contains(day))
            {
                if (++run % DaysPerFreeze == 0 && freezes < MaxFreezes) freezes++;
                longest = Math.Max(longest, run);
            }
            else if (day < today)   // hôm nay chưa hết nên chưa tính là lỡ
            {
                if (freezes > 0) freezes--;
                else run = 0;
            }
        }
        return (run, longest, freezes);
    }
}
