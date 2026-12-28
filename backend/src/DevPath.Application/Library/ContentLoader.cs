using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using DevPath.Domain.Catalog;

namespace DevPath.Application.Library;

/// <summary>
/// Dựng một chủ đề từ bộ file của nó. Khóa là đường dẫn trong chủ đề, ví dụ "week-01/day-001.md".
/// Sai định dạng thì ném FormatException kèm tên file.
/// </summary>
public static class ContentLoader
{
    public static Topic LoadTopic(string id, IReadOnlyDictionary<string, string> files)
    {
        if (!files.ContainsKey("topic.md")) throw new FormatException("Thiếu file topic.md");
        var (meta, _) = Parse(files, "topic.md");
        var weeks = files.Keys.Where(p => p.Contains('/')).Select(p => p[..p.IndexOf('/')]).Distinct()
            .Select(dir => LoadWeek(files, dir)).OrderBy(w => w.Number).ToList();
        var status = meta.GetValueOrDefault("status", "ready");

        for (var i = 0; i < weeks.Count; i++)
            if (weeks[i].Number != i + 1)
                throw new FormatException($"Số tuần phải liên tục từ 1: đang thiếu hoặc trùng ở tuần {i + 1}");
        var repeated = weeks.SelectMany(w => w.Days).GroupBy(d => d.Number).FirstOrDefault(g => g.Count() > 1);
        if (repeated is not null) throw new FormatException($"Ngày {repeated.Key} bị trùng");
        if (status == "ready" && weeks.Count == 0)
            throw new FormatException("Chủ đề chưa có tuần nào. Thêm week-01/ hoặc đặt status: soon trong topic.md");

        return new Topic(id, Required(meta, "title", "topic.md"), meta.GetValueOrDefault("description", ""),
            Number(meta.GetValueOrDefault("order", "99"), "topic.md"), status, weeks);
    }

    private static Week LoadWeek(IReadOnlyDictionary<string, string> files, string dir)
    {
        var weekFile = $"{dir}/week.md";
        if (!files.ContainsKey(weekFile)) throw new FormatException($"Thiếu file {weekFile}");
        var (meta, _) = Parse(files, weekFile);
        var number = Number(Required(meta, "week", weekFile), weekFile);
        // Kho câu của tuần: quiz.md đứng trước (QuestionIdUpgrade dựa vào thứ tự này), rồi tới trắc nghiệm từng ngày
        var quiz = new List<Question>();
        var quizFile = $"{dir}/quiz.md";
        if (files.ContainsKey(quizFile)) AddQuestions(quiz, Parse(files, quizFile).Body, quizFile, number);
        var days = files.Keys.Where(p => p.StartsWith($"{dir}/day-") && p.EndsWith(".md")).Order(StringComparer.Ordinal)
            .Select(p => LoadDay(files, p, number, quiz)).OrderBy(d => d.Number).ToList();
        if (days.Count == 0) throw new FormatException($"{dir}: chưa có file day-NNN.md nào");

        Exam? exam = null;
        var examFile = new[] { $"{dir}/big-exam.md", $"{dir}/final-exam.md" }.FirstOrDefault(files.ContainsKey);
        if (examFile is not null)
        {
            var (m, body) = Parse(files, examFile);
            var s = Sections(body);
            exam = new Exam(Required(m, "title", examFile), s.GetValueOrDefault("exercise", ""), s.GetValueOrDefault("answer", ""));
        }
        return new Week(number, Required(meta, "title", weekFile), meta.GetValueOrDefault("focus", ""), days, quiz, exam);
    }

    private static Day LoadDay(IReadOnlyDictionary<string, string> files, string file, int week, List<Question> pool)
    {
        var (meta, body) = Parse(files, file);
        var s = Sections(body);
        if (!s.ContainsKey("theory")) throw new FormatException($"{file}: thiếu dòng <!-- theory -->");
        var stem = file[..^3];
        var labs = new List<Lab>();
        foreach (var (id, title) in new[] { ("notebook", "Thực hành theo sổ tay SQL"), ("big", "Bộ bài SQL lớn") })
        {
            if (files.TryGetValue($"{stem}.{id}.task.sql", out var task) &&
                files.TryGetValue($"{stem}.{id}.answer.sql", out var answer))
                labs.Add(new Lab(id, title, task, answer));
        }
        var quiz = s.TryGetValue("quiz", out var questions) ? AddQuestions(pool, questions, file, week) : [];
        return new Day(Number(Required(meta, "day", file), file), Required(meta, "title", file),
            meta.GetValueOrDefault("goal", ""), meta.GetValueOrDefault("output", ""),
            s["theory"], s.GetValueOrDefault("exercise", ""), s.GetValueOrDefault("answer", ""), labs, quiz);
    }

    private static string Required(Dictionary<string, string> meta, string key, string file) =>
        meta.TryGetValue(key, out var v) && v.Length > 0 ? v : throw new FormatException($"{file}: thiếu dòng '{key}:'");

    private static int Number(string value, string file) =>
        int.TryParse(value, out var n) ? n : throw new FormatException($"{file}: '{value}' không phải số");

    /// <summary>
    /// Đọc các câu trong <paramref name="body"/>, thêm vào kho câu của tuần và trả về riêng các câu vừa đọc.
    /// Định dạng: "## câu hỏi", phần thêm tùy ý (đoạn code, bảng), các dòng "- [x] đúng" / "- [ ] sai", dòng "> giải thích".
    /// Dòng nằm trong khối ``` luôn là phần thêm, nên code chứa "## " hay "- [" không bị hiểu nhầm.
    /// </summary>
    private static List<Question> AddQuestions(List<Question> pool, string body, string file, int week)
    {
        var added = new List<Question>();
        foreach (var lines in Blocks(body))
        {
            var options = new List<string>();
            var explain = new List<string>();
            var extra = new List<string>();
            var inCode = false;
            foreach (var line in lines.Skip(1))
            {
                var fence = line.StartsWith("```");
                if (!inCode && !fence && line.StartsWith("- [")) options.Add(line);
                else if (!inCode && !fence && line.StartsWith("> ")) explain.Add(line[2..]);
                else if (options.Count == 0) extra.Add(line);
                if (fence) inCode = !inCode;
            }
            if (inCode) throw new FormatException($"{file}: câu '{lines[0]}' có khối ``` chưa đóng");
            var correct = options.FindIndex(l => l.StartsWith("- [x]"));
            if (options.Count < 2 || correct < 0)
                throw new FormatException($"{file}: câu '{lines[0]}' thiếu lựa chọn hoặc chưa đánh dấu [x]");
            if (options.Any(o => o.Length <= 6)) throw new FormatException($"{file}: câu '{lines[0]}' có đáp án để trống");
            var texts = options.Select(o => o[6..]).ToList();
            var more = string.Join("\n", extra).Trim();
            // Mã câu theo nội dung, không theo vị trí: thêm, bớt, đổi chỗ câu khác không làm lệch lịch sử thi và lịch ôn.
            // Câu không có phần thêm phải băm y như cũ
            var id = $"w{week}-q{Hash($"{lines[0]}\n{texts[correct]}{(more.Length > 0 ? $"\n{more}" : "")}")}";
            var same = pool.Count(q => q.Id == id || q.Id.StartsWith(id + "-"));
            var question = new Question(same == 0 ? id : $"{id}-{same + 1}", lines[0], texts, correct, string.Join(" ", explain), more);
            pool.Add(question);
            added.Add(question);
        }
        return added;
    }

    /// <summary>Cắt thành từng câu, dòng đầu là chữ sau "## ".</summary>
    private static List<List<string>> Blocks(string body)
    {
        var blocks = new List<List<string>>();
        var inCode = false;
        foreach (var line in body.Split('\n').Select(l => l.TrimEnd()))
        {
            if (line.StartsWith("```")) inCode = !inCode;
            if (!inCode && line.StartsWith("## ")) blocks.Add([line[3..]]);
            else blocks.LastOrDefault()?.Add(line);
        }
        return blocks;
    }

    private static string Hash(string text) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text)), 0, 4).ToLowerInvariant();

    private static (Dictionary<string, string> Meta, string Body) Parse(IReadOnlyDictionary<string, string> files, string file)
    {
        var text = files[file].TrimStart('\uFEFF').Replace("\r\n", "\n");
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
        var parts = Regex.Split(body, @"^<!-- (theory|exercise|answer|quiz) -->$", RegexOptions.Multiline);
        var result = new Dictionary<string, string>();
        for (var i = 1; i + 1 < parts.Length; i += 2) result[parts[i]] = parts[i + 1].Trim();
        return result;
    }
}
