using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using DevPath.Application.Common.Exceptions;

namespace DevPath.Application.Library;

/// <summary>
/// Đổi "một file .md là một chủ đề" thành bộ file chuẩn:
/// "# Tên chủ đề", mỗi bài "## Bài: tên" (bên trong có thể có "### Bài tập", "### Đáp án", "### Trắc nghiệm" với mỗi câu là "#### câu hỏi"),
/// và "## Test" với mỗi câu là "### câu hỏi". Không có Test thì cứ 7 bài thành một tuần.
/// </summary>
public static partial class SingleFile
{
    public const string SourceName = "source.md";
    private const int LessonsPerWeek = 7;

    [GeneratedRegex(@"^##\s+Bài(\s+\d+)?\s*[:.\-]\s*(.+?)\s*$", RegexOptions.IgnoreCase)]
    private static partial Regex LessonHeading();

    [GeneratedRegex(@"^##\s+Test\b", RegexOptions.IgnoreCase)]
    private static partial Regex TestHeading();

    public record Result(string Id, Dictionary<string, string> Files);

    private sealed class Lesson(string title)
    {
        public string Title { get; } = title;
        public StringBuilder Theory { get; } = new();
        public StringBuilder Exercise { get; } = new();
        public StringBuilder Answer { get; } = new();
        public StringBuilder Quiz { get; } = new();
    }

    private sealed class Week
    {
        public List<Lesson> Lessons { get; } = [];
        public StringBuilder? Quiz { get; set; }
    }

    public static bool Matches(string text) => text.TrimStart().StartsWith("# ");

    public static Result Convert(string text)
    {
        string? title = null;
        var description = new StringBuilder();
        var weeks = new List<Week>();
        StringBuilder? into = null;
        Lesson? lesson = null;
        var inCode = false;

        foreach (var line in text.Replace("\r\n", "\n").Split('\n'))
        {
            if (line.TrimStart().StartsWith("```")) inCode = !inCode;
            else if (!inCode)
            {
                if (title is null && line.StartsWith("# ")) { title = line[2..].Trim(); into = description; continue; }

                var match = LessonHeading().Match(line);
                if (match.Success)
                {
                    var week = weeks.LastOrDefault();
                    if (week is null || week.Quiz is not null || week.Lessons.Count >= LessonsPerWeek) weeks.Add(week = new Week());
                    week.Lessons.Add(lesson = new Lesson(match.Groups[2].Value));
                    into = lesson.Theory;
                    continue;
                }
                if (TestHeading().IsMatch(line))
                {
                    var week = weeks.LastOrDefault();
                    if (week is null || week.Quiz is not null) throw new BadRequestException("Phần '## Test' phải đứng sau ít nhất một bài.");
                    into = week.Quiz = new StringBuilder();
                    lesson = null;
                    continue;
                }
                if (lesson is not null && line.Trim().Equals("### Bài tập", StringComparison.OrdinalIgnoreCase)) { into = lesson.Exercise; continue; }
                if (lesson is not null && line.Trim().Equals("### Đáp án", StringComparison.OrdinalIgnoreCase)) { into = lesson.Answer; continue; }
                if (lesson is not null && line.Trim().Equals("### Trắc nghiệm", StringComparison.OrdinalIgnoreCase)) { into = lesson.Quiz; continue; }
                if (lesson is not null && into == lesson.Quiz && line.StartsWith("#### ")) { into.Append(line[2..]).Append('\n'); continue; }
                // Trong phần test, "### câu hỏi" là một câu
                if (lesson is null && into is not null && into != description && line.StartsWith("### ")) { into.Append(line[1..]).Append('\n'); continue; }
            }
            into?.Append(line).Append('\n');
        }

        if (string.IsNullOrWhiteSpace(title)) throw new BadRequestException("Dòng đầu tiên phải là '# Tên chủ đề'.");
        if (weeks.Count == 0) throw new BadRequestException("File chưa có bài nào. Mỗi bài bắt đầu bằng dòng '## Bài: Tên bài'.");

        var id = Slug(title);
        var intro = description.ToString().Split('\n').Select(l => l.Trim()).FirstOrDefault(l => l.Length > 0) ?? "";
        var files = new Dictionary<string, string>
        {
            [SourceName] = text,
            ["topic.md"] = $"---\ntitle: {title}\ndescription: {intro}\n---\n",
        };
        var day = 0;
        for (var w = 0; w < weeks.Count; w++)
        {
            var dir = $"week-{w + 1:00}";
            files[$"{dir}/week.md"] = $"---\nweek: {w + 1}\ntitle: {weeks[w].Lessons[0].Title}\n---\n";
            foreach (var l in weeks[w].Lessons)
            {
                day++;
                files[$"{dir}/day-{day:000}.md"] = $"---\nday: {day}\ntitle: {l.Title}\n---\n<!-- theory -->\n{l.Theory}\n<!-- exercise -->\n{l.Exercise}\n<!-- answer -->\n{l.Answer}"
                    + (string.IsNullOrWhiteSpace(l.Quiz.ToString()) ? "" : $"\n<!-- quiz -->\n{Checked(l.Quiz.ToString(), $"Phần '### Trắc nghiệm' của bài {day} chưa có câu nào. Mỗi câu bắt đầu bằng '#### '.")}");
            }
            if (weeks[w].Quiz is { } quiz) files[$"{dir}/quiz.md"] = Quiz(quiz.ToString(), w + 1);
        }
        if (weeks.Count > 99 || day > 999) throw new BadRequestException("Một chủ đề tối đa 999 bài.");
        return new Result(id, files);
    }

    private static string Quiz(string body, int week) =>
        $"---\ntitle: Test tuần {week}\n---\n{Checked(body, $"Phần '## Test' thứ {week} chưa có câu nào. Mỗi câu bắt đầu bằng '### '.")}";

    private static string Checked(string body, string empty)
    {
        var questions = Regex.Split("\n" + body, @"\n## ").Skip(1).ToList();
        if (questions.Count == 0) throw new BadRequestException(empty);
        foreach (var q in questions)
        {
            var lines = q.Split('\n');
            var options = lines.Count(l => l.StartsWith("- [ ]") || l.StartsWith("- [x]"));
            if (options < 2 || lines.Count(l => l.StartsWith("- [x]")) != 1)
                throw new BadRequestException($"Câu '{lines[0]}': cần ít nhất 2 đáp án và đúng một đáp án đánh dấu '- [x]'.");
        }
        return body;
    }

    private static string Slug(string title)
    {
        var plain = new string(title.Normalize(NormalizationForm.FormD)
            .Where(c => CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark).ToArray())
            .ToLowerInvariant().Replace('đ', 'd');
        var slug = Regex.Replace(plain, "[^a-z0-9]+", "-").Trim('-');
        if (slug.Length == 0) throw new BadRequestException("Tên chủ đề cần có chữ cái hoặc số.");
        return slug.Length > 60 ? slug[..60].Trim('-') : slug;
    }
}
