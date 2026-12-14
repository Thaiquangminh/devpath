using System.Text.RegularExpressions;

namespace DevPath.Api;

public record Lab(string Id, string Title, string Task, string Answer);
public record Day(int Number, string Title, string Goal, string Output, string Theory, string Exercise, string Answer, List<Lab> Labs);
public record Question(string Id, string Text, List<string> Options, int Correct, string Explain);
public record Exam(string Title, string Exercise, string Answer);
public record Week(int Number, string Title, string Focus, List<Day> Days, List<Question> Quiz, Exam? Exam);
public record Topic(string Id, string Title, string Description, int Order, string Status, List<Week> Weeks);

/// <summary>Đọc toàn bộ nội dung học từ thư mục content/ (file .md và .sql).</summary>
public static class ContentLoader
{
    public static List<Topic> Load(string root)
    {
        if (!Directory.Exists(root)) throw new DirectoryNotFoundException($"Không thấy thư mục nội dung: {root}");
        return Directory.GetDirectories(root)
            .Where(d => File.Exists(Path.Combine(d, "topic.md")))
            .Select(LoadTopic)
            .OrderBy(t => t.Order)
            .ToList();
    }

    private static Topic LoadTopic(string dir)
    {
        var (meta, _) = Parse(Path.Combine(dir, "topic.md"));
        var weeks = Directory.GetDirectories(dir, "week-*").Select(LoadWeek).OrderBy(w => w.Number).ToList();
        return new Topic(Path.GetFileName(dir), meta["title"], meta.GetValueOrDefault("description", ""),
            int.Parse(meta.GetValueOrDefault("order", "99")), meta.GetValueOrDefault("status", "ready"), weeks);
    }

    private static Week LoadWeek(string dir)
    {
        var (meta, _) = Parse(Path.Combine(dir, "week.md"));
        var days = Directory.GetFiles(dir, "day-*.md").Select(LoadDay).OrderBy(d => d.Number).ToList();
        var number = int.Parse(meta["week"]);
        var examFile = new[] { "big-exam.md", "final-exam.md" }.Select(f => Path.Combine(dir, f)).FirstOrDefault(File.Exists);
        Exam? exam = null;
        if (examFile is not null)
        {
            var (m, body) = Parse(examFile);
            var s = Sections(body);
            exam = new Exam(m["title"], s.GetValueOrDefault("exercise", ""), s.GetValueOrDefault("answer", ""));
        }
        var quizFile = Path.Combine(dir, "quiz.md");
        var quiz = File.Exists(quizFile) ? LoadQuiz(quizFile, number) : new List<Question>();
        return new Week(number, meta["title"], meta.GetValueOrDefault("focus", ""), days, quiz, exam);
    }

    private static Day LoadDay(string file)
    {
        var (meta, body) = Parse(file);
        var s = Sections(body);
        var stem = file[..^3];
        var labs = new List<Lab>();
        foreach (var (id, title) in new[] { ("notebook", "Thực hành theo sổ tay SQL"), ("big", "Bộ bài SQL lớn") })
        {
            var task = $"{stem}.{id}.task.sql";
            var answer = $"{stem}.{id}.answer.sql";
            if (File.Exists(task) && File.Exists(answer))
                labs.Add(new Lab(id, title, File.ReadAllText(task), File.ReadAllText(answer)));
        }
        return new Day(int.Parse(meta["day"]), meta["title"], meta.GetValueOrDefault("goal", ""), meta.GetValueOrDefault("output", ""),
            s.GetValueOrDefault("theory", ""), s.GetValueOrDefault("exercise", ""), s.GetValueOrDefault("answer", ""), labs);
    }

    // Định dạng: "## câu hỏi", các dòng "- [x] đúng" / "- [ ] sai", dòng "> giải thích".
    private static List<Question> LoadQuiz(string file, int week)
    {
        var (_, body) = Parse(file);
        var list = new List<Question>();
        foreach (var block in Regex.Split(body, @"^## ", RegexOptions.Multiline).Skip(1))
        {
            var lines = block.Split('\n').Select(l => l.TrimEnd()).ToList();
            var options = lines.Where(l => l.StartsWith("- [")).ToList();
            var correct = options.FindIndex(l => l.StartsWith("- [x]"));
            if (options.Count < 2 || correct < 0)
                throw new FormatException($"{file}: câu '{lines[0]}' thiếu lựa chọn hoặc chưa đánh dấu [x]");
            var explain = string.Join(" ", lines.Where(l => l.StartsWith("> ")).Select(l => l[2..]));
            list.Add(new Question($"w{week}-{list.Count + 1}", lines[0], options.Select(o => o[6..]).ToList(), correct, explain));
        }
        return list;
    }

    private static (Dictionary<string, string> Meta, string Body) Parse(string file)
    {
        var text = File.ReadAllText(file).Replace("\r\n", "\n");
        var meta = new Dictionary<string, string>();
        var m = Regex.Match(text, @"\A---\n(.*?)\n---\n", RegexOptions.Singleline);
        if (!m.Success) throw new FormatException($"{file}: thiếu phần đầu ---");
        foreach (var line in m.Groups[1].Value.Split('\n'))
        {
            var i = line.IndexOf(':');
            if (i > 0) meta[line[..i].Trim()] = line[(i + 1)..].Trim();
        }
        return (meta, text[m.Length..]);
    }

    private static Dictionary<string, string> Sections(string body)
    {
        var parts = Regex.Split(body, @"^<!-- (theory|exercise|answer) -->$", RegexOptions.Multiline);
        var result = new Dictionary<string, string>();
        for (var i = 1; i + 1 < parts.Length; i += 2) result[parts[i]] = parts[i + 1].Trim();
        return result;
    }
}
