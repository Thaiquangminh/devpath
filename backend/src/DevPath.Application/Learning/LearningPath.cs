using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Learning;

/// <summary>Quy tắc khóa bài: lộ trình là một đường thẳng, chặng sau chỉ mở khi mọi chặng trước đã xong.</summary>
public static class LearningPath
{
    /// <param name="openAll">Quản trị viên: xem được mọi chặng, không cần xong chặng trước.</param>
    public static List<Node> Build(Topic topic, IReadOnlyDictionary<int, Progress> progress, IReadOnlySet<string> passed, bool openAll = false)
    {
        var nodes = new List<Node>();
        var blocked = false;

        void Add(string id, string type, int week, int? day, string title, bool done, bool theory = false, bool practice = false)
        {
            var status = done ? "done" : blocked && !openAll ? "locked" : "open";
            if (!done) blocked = true;
            nodes.Add(new Node(id, type, week, day, title, status, theory, practice));
        }

        var lastWeek = topic.Weeks.Count == 0 ? 0 : topic.Weeks[^1].Number;
        foreach (var w in topic.Weeks)
        {
            // Thi đạt test tuần (kể cả thi vượt) thì mọi ngày trong tuần được tính là xong.
            var weekPassed = passed.Contains($"week-{w.Number}");
            foreach (var d in w.Days)
            {
                var p = progress.GetValueOrDefault(d.Number) ?? Progress.Empty;
                Add($"day-{d.Number}", "day", w.Number, d.Number, d.Title,
                    weekPassed || (p.Theory && (p.Practice || (d.Exercise.Trim().Length == 0 && d.Labs.Count == 0))), p.Theory, p.Practice);
            }
            if (w.Quiz.Count > 0)
                Add($"week-{w.Number}", "week", w.Number, null, $"Test tuần {w.Number}", weekPassed);
            if (w.Number % 4 == 0 && topic.Weeks.Any(x => x.Number > w.Number - 4 && x.Number <= w.Number && x.Quiz.Count > 0))
                Add($"big-{w.Number}", "big", w.Number, null, $"Test lớn: tuần {w.Number - 3}–{w.Number}", passed.Contains($"big-{w.Number}"));
            if (w.Number == lastWeek && topic.Weeks.Any(x => x.Quiz.Count > 0))
                Add("final", "final", w.Number, null, "Test cuối khóa", passed.Contains("final"));
        }
        return nodes;
    }
}
