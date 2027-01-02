using DevPath.Domain.Catalog;

namespace DevPath.Tests.Support;

/// <summary>Chủ đề giả cho test. Đáp án đúng của mọi câu luôn bắt đầu bằng "Đúng", nên test nhận ra được sau khi đề bị xáo.</summary>
public static class Sample
{
    public const string TopicId = "demo";

    public static Topic Topic(int weeks = 5, int daysPerWeek = 2, int questions = 20, string exercise = "Đề bài") =>
        new(TopicId, "Chủ đề mẫu", "", 1, "ready", Enumerable.Range(1, weeks).Select(w =>
            new Week(w, $"Tuần {w}", "", Enumerable.Range(1, daysPerWeek).Select(d => Day((w - 1) * daysPerWeek + d, exercise)).ToList(),
                Enumerable.Range(1, questions).Select(i => Question(w, i)).ToList(), null)).ToList());

    public static Day Day(int number, string exercise = "Đề bài") => new(number, $"Bài {number}", "", "", "Lý thuyết", exercise, "Đáp án", [], []);

    public static Question Question(int week, int i) =>
        new($"w{week}-{i}", $"Câu {i} tuần {week}?", [$"Sai A {i}", $"Đúng {i}", $"Sai B {i}", $"Sai C {i}"], 1, "Giải thích");

    /// <summary>Phần trắc nghiệm của một ngày, mỗi câu kèm một đoạn code.</summary>
    public static string DayQuiz(int day, int questions) => string.Join("\n", Enumerable.Range(1, questions).Select(i =>
        $"## Câu {i} ngày {day}?\n\n```csharp\n## không phải câu mới {i}\n- [x] không phải đáp án\n```\n\n- [ ] Sai A\n- [x] Đúng của ngày {i}\n- [ ] Sai B\n> Vì thế\n"));

    /// <summary>Chủ đề mẫu ở dạng file, để nạp qua ContentSeeder như thật.</summary>
    public static Dictionary<string, string> Files(int weeks = 5, int daysPerWeek = 2, int questions = 20)
    {
        var files = new Dictionary<string, string> { ["topic.md"] = "---\ntitle: Chủ đề mẫu\norder: 1\nstatus: ready\n---\n" };
        foreach (var w in Topic(weeks, daysPerWeek, questions).Weeks)
        {
            var dir = $"week-{w.Number:00}";
            files[$"{dir}/week.md"] = $"---\nweek: {w.Number}\ntitle: {w.Title}\n---\n";
            foreach (var d in w.Days)
                files[$"{dir}/day-{d.Number:000}.md"] = $"---\nday: {d.Number}\ntitle: {d.Title}\n---\n\n<!-- theory -->\n{d.Theory}\n\n<!-- exercise -->\n{d.Exercise}\n\n<!-- answer -->\n{d.Answer}\n";
            files[$"{dir}/quiz.md"] = "---\ntitle: Test\n---\n\n" + string.Join("\n", w.Quiz.Select(q =>
                $"## {q.Text}\n" + string.Join("\n", q.Options.Select((o, i) => $"- [{(i == q.Correct ? 'x' : ' ')}] {o}")) + $"\n> {q.Explain}\n"));
        }
        return files;
    }

    /// <summary>Nội dung tiếng Anh mẫu (content/english). Đáp án đúng ở vị trí 1, trừ khi ghi khác.</summary>
    public static Dictionary<string, string> English() => new()
    {
        ["vocab.json"] = Json(Enumerable.Range(1, 2).Select(d => new
        {
            id = $"d{d}", title = $"Bộ {d}", level = "B1", description = "", group = "Nhóm",
            // Hai bộ có chung 5 từ (16–20)
            words = Enumerable.Range(d == 1 ? 1 : 16, 20).Select(i => new { word = $"Word{i}", pos = "n", meaning = $"nghĩa {i}", example = $"Example {i}." }),
        })),
        ["reading.json"] = Json(new[] { new { id = "p1", title = "Bài đọc", level = "B1", text = "A short text to read.",
            questions = Enumerable.Range(1, 4).Select(i => new { id = $"q{i}", text = $"Câu {i}", options = new[] { "a", "b", "c" }, correct = 1, explain = "vì" }) } }),
        ["grammar.json"] = Json(new[] { new { id = "g1", title = "Chủ điểm", level = "B1", summary = "", rules = new[] { new { title = "Luật", text = "...", examples = new[] { "I am." } } },
            exercises = new object[] { new { id = "e1", type = "choice", text = "Chọn", options = new[] { "a", "b" }, correct = 1, explain = "vì" }, new { id = "e2", type = "gap", text = "Điền ___", answers = new[] { "have been" }, explain = "vì" } } } }),
        ["dictation.json"] = Json(new[] { new { id = "s1", title = "Bộ câu", level = "B1", sentences = Enumerable.Range(1, 8).Select(i => $"The teacher{i} answered another question quickly.") } }),
        ["writing.json"] = Json(new[] { new { id = "w1", title = "Đề viết", level = "B1", kind = "email", situation = "Tình huống", task = "Write an email.", minWords = 20, maxWords = 60, hints = new[] { "Dear…" }, sample = "Sample." } }),
        ["ielts/test-01.json"] = Json(new
        {
            id = "i1", title = "Đề IELTS mẫu", description = "",
            listening = new[] { new { id = "l1", title = "Part 1", intro = "", lines = new[] { new { s = "W", t = "Hello." } },
                groups = new[] { new { instruction = "Chọn", options = new[] { "TRUE", "FALSE" }, questions = new[] { new { num = 1, text = "Một", accept = new[] { "TRUE" }, explain = "" } } } } } },
            reading = new[] { new { id = "r1", title = "Bài", paragraphs = new[] { "A  Text." },
                groups = new object[]
                {
                    new { instruction = "Chọn", options = new[] { "TRUE", "FALSE" }, questions = new[] { new { num = 1, text = "Một", accept = new[] { "TRUE" }, explain = "" } } },
                    new { instruction = "Điền", questions = new[] { new { num = 2, text = "Hai ______", accept = new[] { "car park" }, explain = "" } } },
                } } },
            writing = new[] { new { task = 1, title = "T1", prompt = "Describe.", minWords = 150, minutes = 20 } },
            speaking = new { part1 = new[] { "Hi?" }, part2 = new { topic = "Describe a book.", points = new[] { "what" } }, part3 = new[] { "Why?" } },
        }),
        ["toeic/test-01.json"] = Json(new { id = "t1", title = "Đề mẫu", description = "", groups = Enumerable.Range(1, 7).Select(part => new
        {
            id = $"part{part}", part, lines = new[] { new { s = "M", t = "Hello." } },
            questions = Enumerable.Range(0, 2).Select(i => new { num = (part <= 4 ? 0 : 96) + part * 1 + (part <= 4 ? (part - 1) : (part - 5) ) + i, text = "?", options = new[] { "a", "b", "c", "d" }, answer = 1, explain = "vì" }),
        }) }),
    };

    private static string Json(object value) => System.Text.Json.JsonSerializer.Serialize(value);
}
