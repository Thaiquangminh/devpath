using System.Text.RegularExpressions;
using DevPath.Application.English;
using DevPath.Application.English.Mistakes;
using DevPath.Application.English.Test;
using DevPath.Application.Learning;
using DevPath.Application.Library;
using DevPath.Application.Quizzes;
using DevPath.Domain.Catalog;
using DevPath.Domain.English;
using DevPath.Domain.Learning;
using DevPath.Infrastructure.Content;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace DevPath.UnitTests;

/// <summary>Kiểm tra nội dung thật trong thư mục content/: mọi chủ đề nạp được, mọi câu hỏi có đáp án hợp lệ.</summary>
public class RealContentTests
{
    private static readonly string Root = Find();

    private static string Find()
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
            if (Directory.Exists(Path.Combine(dir.FullName, "content", "english"))) return Path.Combine(dir.FullName, "content");
        // Bản build nằm ngoài repo (--artifacts-path): lần theo đường dẫn của file này
        return Path.GetFullPath(Path.Combine(Path.GetDirectoryName(Here())!, "../../../content"));
    }

    private static string Here([System.Runtime.CompilerServices.CallerFilePath] string path = "") => path;

    public static TheoryData<string> Topics()
    {
        var data = new TheoryData<string>();
        foreach (var dir in Directory.GetDirectories(Root).Where(d => File.Exists(Path.Combine(d, "topic.md")))) data.Add(Path.GetFileName(dir));
        return data;
    }

    private static Topic Load(string id)
    {
        var dir = Path.Combine(Root, id);
        return ContentLoader.LoadTopic(id, Directory.EnumerateFiles(dir, "*", SearchOption.AllDirectories)
            .Where(f => f.EndsWith(".md") || f.EndsWith(".sql")).ToDictionary(f => Path.GetRelativePath(dir, f).Replace('\\', '/'), File.ReadAllText));
    }

    [Theory]
    [MemberData(nameof(Topics))]
    public void Chu_de_nap_duoc_va_ra_duoc_moi_de(string id)
    {
        var topic = Load(id);
        Assert.All(topic.Weeks.SelectMany(w => w.Days), d => Assert.False(string.IsNullOrWhiteSpace(d.Theory), $"Ngày {d.Number} trống"));
        var questions = topic.Weeks.SelectMany(w => w.Quiz).ToList();
        Assert.Equal(questions.Count, questions.Select(q => q.Id).Distinct().Count());
        Assert.All(questions, q => Assert.True(q.Options.Distinct().Count() == q.Options.Count, $"Đáp án trùng nhau: {q.Text}"));
        foreach (var node in LearningPath.Build(topic, new Dictionary<int, Progress>(), new HashSet<string>()).Where(n => n.Type != "day"))
            Assert.NotEmpty(QuizBuilder.Build(topic, node.Id, 1));
    }

    private static readonly Lazy<EnglishCatalog> English = new(() => new EnglishCatalog(new ContentFolder(Root), NullLogger<EnglishCatalog>.Instance));

    [Fact]
    public void Tu_vung_du_nghia_va_ma_bo_khong_trung()
    {
        var decks = English.Value.Decks;
        Assert.NotEmpty(decks);
        Assert.Equal(decks.Count, decks.Select(d => d.Id).Distinct().Count());
        // Giới hạn trùng với VocabService và bản sao lưu: vượt thì khôi phục sẽ bị từ chối
        Assert.All(decks.SelectMany(d => d.Words), w => Assert.True(w.Word is { Length: > 0 and <= 60 } && w.Meaning is { Length: > 0 and <= 300 }
            && w.Pos is { Length: <= 20 } && w.Example is { Length: <= 300 }, w.Word));
        Assert.All(decks, d => Assert.True(d.Words.Select(w => w.Word.ToLowerInvariant()).Distinct().Count() == d.Words.Count, $"Bộ {d.Id} có từ lặp"));
    }

    [Fact]
    public void Bai_doc_ngu_phap_nghe_chep_co_dap_an_hop_le()
    {
        var c = English.Value;
        Assert.All(c.Passages.SelectMany(p => p.Questions), q => Assert.InRange(q.Correct, 0, q.Options.Count - 1));
        Assert.All(c.Passages, p => Assert.Equal(p.Questions.Count, p.Questions.Select(q => q.Id).Distinct().Count()));
        Assert.All(c.Grammar, u => Assert.Equal(u.Exercises.Count, u.Exercises.Select(e => e.Id).Distinct().Count()));
        foreach (var e in c.Grammar.SelectMany(u => u.Exercises))
        {
            if (e.Type == "choice")
            {
                Assert.InRange(e.Correct, 0, e.Options!.Count - 1);
                Assert.True(e.Options.Distinct().Count() == e.Options.Count, $"Đáp án trùng: {e.Text}");
            }
            else
            {
                Assert.Equal("gap", e.Type);
                Assert.True(e.Answers is { Count: > 0 } && e.Answers.All(a => EnglishText.Normalize(a).Length > 0), $"Thiếu đáp án: {e.Text}");
            }
        }
        Assert.All(c.Dictation, s => Assert.NotEmpty(s.Sentences));
        foreach (var ids in new[] { c.Passages.Select(p => p.Id), c.Grammar.Select(u => u.Id), c.Dictation.Select(s => s.Id) })
            Assert.Equal(ids.Count(), ids.Distinct().Count());
    }

    [Fact]
    public void De_toeic_du_200_cau_dung_so_cau_tung_part()
    {
        var files = Directory.GetFiles(Path.Combine(Root, "english", "toeic"), "*.json").Length;
        Assert.Equal(files, English.Value.Toeic.Count);   // file hỏng bị bỏ qua khi nạp
        foreach (var test in English.Value.Toeic)
        {
            Assert.Equal(Enumerable.Range(1, 200), test.Groups.SelectMany(g => g.Questions).Select(q => q.Num).Order());
            Assert.Equal([6, 25, 39, 30, 30, 16, 54], Enumerable.Range(1, 7).Select(p => test.Groups.Where(g => g.Part == p).Sum(g => g.Questions.Count)));
            foreach (var g in test.Groups)
            {
                Assert.All(g.Questions, q => Assert.Equal(g.Part == 2 ? 3 : 4, q.Options.Count));
                if (g.Part is 3 or 4) Assert.NotEmpty(g.Lines!);
                if (g.Part is 6 or 7) Assert.NotEmpty(g.Texts!);
                if (g.Part == 6)
                    Assert.Equal(g.Questions.Select(q => q.Num), g.Texts!.SelectMany(t => Regex.Matches(t.Body, @"\[\[(\d+)\]\]")).Select(m => int.Parse(m.Groups[1].Value)));
            }
        }
    }

    [Fact]
    public void De_ielts_du_40_cau_nghe_40_cau_doc_va_dap_an_dien_tu_co_trong_bai()
    {
        var files = Directory.GetFiles(Path.Combine(Root, "english", "ielts"), "*.json").Length;
        Assert.Equal(files, English.Value.Ielts.Count);   // file hỏng bị bỏ qua khi nạp
        Assert.All(English.Value.Ielts, test =>
        {
            Assert.Equal((4, 3), (test.Listening.Count, test.Reading.Count));
            Assert.Equal([1, 2], test.Writing.Select(w => w.Task));
            foreach (var paper in new[]
            {
                test.Listening.Select(p => (Text: string.Join(" ", p.Lines.Select(l => l.T)), p.Groups)),
                test.Reading.Select(p => (Text: string.Join(" ", p.Paragraphs), p.Groups)),
            })
            {
                var sections = paper.ToList();
                Assert.Equal(Enumerable.Range(1, 40), sections.SelectMany(s => s.Groups).SelectMany(g => g.Questions).Select(q => q.Num));
                foreach (var (text, groups) in sections)
                    foreach (var g in groups)
                        foreach (var q in g.Questions.Where(q => (q.Options ?? g.Options) is null))
                        {
                            Assert.Contains("______", q.Text);
                            Assert.True(q.Accept.Any(a => text.Contains(a, StringComparison.OrdinalIgnoreCase)), $"{test.Id} câu {q.Num}: không thấy \"{q.Accept[0]}\" trong bài");
                        }
            }
        });
    }

    [Fact]
    public void De_luyen_viet_du_truong_va_bai_mau_dung_so_tu()
    {
        Assert.NotEmpty(English.Value.Writing);
        Assert.Distinct(English.Value.Writing.Select(w => w.Id));
        Assert.All(English.Value.Writing, w =>
        {
            Assert.All(new[] { w.Id, w.Title, w.Level, w.Situation, w.Task }, s => Assert.False(string.IsNullOrWhiteSpace(s)));
            Assert.Contains(w.Kind, new[] { "email", "message", "paragraph" });
            Assert.NotEmpty(w.Hints);
            Assert.InRange(EnglishText.WordCount(w.Sample), w.MinWords, w.MaxWords);
        });
    }

    [Fact]
    public void De_thi_thu_tieng_anh_luon_du_bon_phan_va_khong_co_dap_an_trung()
    {
        for (var seed = 1; seed <= 300; seed++)
        {
            var parts = EnglishTestBuilder.Build(English.Value, seed);
            Assert.Equal(["vocab", "grammar", "reading", "listening"], parts.Select(p => p.Kind));
            Assert.All(parts.SelectMany(p => p.Questions), q =>
            {
                Assert.InRange(q.Correct, 0, q.Options.Count - 1);
                Assert.True(q.Options.Distinct(StringComparer.OrdinalIgnoreCase).Count() == q.Options.Count, $"seed {seed}: {q.Text} → {string.Join(" | ", q.Options)}");
            });
            Assert.All(parts[3].Questions, q => Assert.Contains("_____", q.Text));
            // Làm sai câu nào thì phải dựng lại được câu đó để ôn
            Assert.All(parts[0].Questions, q => Assert.NotNull(q.Word));
            Assert.All(parts.Skip(1).SelectMany(p => p.Questions), q =>
            {
                var again = MistakeResolver.Resolve(English.Value, new EnglishMistake(q.Key!.Source, q.Key.Ref, 0, default, false, 1, default));
                Assert.NotNull(again);
                Assert.Equal(q.Options[q.Correct], again.Type == "gap" ? again.Answers![0] : again.Options![again.Correct!.Value]);
            });
        }
    }

}
