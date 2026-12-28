using DevPath.Application.Library;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

public class ContentLoaderTests
{
    private const string Head = "---\ntitle: Test\n---\n\n";
    private static string Q(string text, string right = "đúng") => $"## {text}\n- [ ] sai\n- [x] {right}\n> vì\n\n";

    private static List<string> Ids(string quiz)
    {
        var files = Sample.Files(weeks: 1);
        files["week-01/quiz.md"] = Head + quiz;
        return ContentLoader.LoadTopic("demo", files).Weeks[0].Quiz.Select(q => q.Id).ToList();
    }

    [Fact]
    public void Ma_cau_hoi_khong_doi_khi_them_bot_doi_cho_cau_khac()
    {
        var before = Ids(Q("A?") + Q("B?") + Q("C?"));
        var after = Ids(Q("Mới?") + Q("C?") + Q("A?"));
        Assert.Equal([before[2], before[0]], after.Skip(1));
        Assert.All(before, id => Assert.Matches("^w1-q[0-9a-f]{8}$", id));
    }

    [Fact]
    public void Sua_cau_hoi_hoac_dap_an_dung_thi_la_cau_moi_sua_giai_thich_thi_khong()
    {
        var id = Ids(Q("A?"))[0];
        Assert.NotEqual(id, Ids(Q("A sửa?"))[0]);
        Assert.NotEqual(id, Ids(Q("A?", "đúng khác"))[0]);
        Assert.Equal(id, Ids(Q("A?").Replace("> vì", "> giải thích dài hơn"))[0]);
        Assert.Equal(id, Ids(Q("A?").Replace("- [ ] sai", "- [ ] sai kiểu khác"))[0]);
    }

    [Fact]
    public void Trac_nghiem_ngay_vao_kho_cau_cua_tuan_va_dung_sau_quiz_md()
    {
        var files = Sample.Files(weeks: 1);
        var before = ContentLoader.LoadTopic("demo", files).Weeks[0].Quiz.Select(q => q.Id).ToList();
        files["week-01/day-002.md"] += "\n<!-- quiz -->\n" + Sample.DayQuiz(2, 3);
        var week = ContentLoader.LoadTopic("demo", files).Weeks[0];
        Assert.Equal(before, week.Quiz.Take(before.Count).Select(q => q.Id));
        Assert.Empty(week.Days[0].Quiz);
        Assert.Equal(week.Days[1].Quiz, week.Quiz.Skip(before.Count));
        Assert.Equal("Đáp án", week.Days[1].Answer);
    }

    [Fact]
    public void Code_trong_cau_hoi_khong_bi_hieu_la_cau_moi_hay_dap_an()
    {
        var files = Sample.Files(weeks: 1);
        files["week-01/quiz.md"] = Head + Sample.DayQuiz(1, 2);
        var questions = ContentLoader.LoadTopic("demo", files).Weeks[0].Quiz;
        Assert.Equal(2, questions.Count);
        Assert.Equal((3, 1, "Vì thế"), (questions[0].Options.Count, questions[0].Correct, questions[0].Explain));
        Assert.Equal("```csharp\n## không phải câu mới 1\n- [x] không phải đáp án\n```", questions[0].Body);

        files["week-01/quiz.md"] = Head + "## A?\n```\ncode\n- [x] a\n- [ ] b\n";
        Assert.Contains("chưa đóng", Assert.Throws<FormatException>(() => ContentLoader.LoadTopic("demo", files)).Message);
    }

    [Fact]
    public void Cung_cau_hoi_khac_doan_code_thi_khac_ma_con_cau_thuong_giu_ma_cu()
    {
        var ids = Ids(Q("Kết quả?") + Q("Kết quả?").Replace("- [ ] sai", "`x = 1`\n- [ ] sai") + Q("Kết quả?").Replace("- [ ] sai", "`x = 2`\n- [ ] sai"));
        Assert.Equal(3, ids.Distinct().Count());
        Assert.All(ids, id => Assert.Matches("^w1-q[0-9a-f]{8}$", id));
        Assert.Equal("w1-q" + Convert.ToHexString(System.Security.Cryptography.SHA256.HashData("Kết quả?\nđúng"u8), 0, 4).ToLowerInvariant(), ids[0]);
    }

    [Fact]
    public void Cau_trung_het_nhau_van_co_ma_rieng()
    {
        var ids = Ids(Q("A?") + Q("A?") + Q("A?"));
        Assert.Equal(3, ids.Distinct().Count());
        Assert.Equal([ids[0], $"{ids[0]}-2", $"{ids[0]}-3"], ids);
    }

    [Theory]
    [InlineData("## A?\n- [x] chỉ một\n")]
    [InlineData("## A?\n- [ ] a\n- [ ] b\n")]
    [InlineData("## A?\n- [ ]\n- [x] b\n")]
    public void Cau_hoi_sai_dinh_dang_bao_ro_ten_file(string quiz)
    {
        var e = Assert.Throws<FormatException>(() => Ids(quiz));
        Assert.Contains("week-01/quiz.md", e.Message);
    }

    [Theory]
    [InlineData("topic.md")]
    [InlineData("week-01/week.md")]
    [InlineData("week-01/day-001.md|week-01/day-002.md")]
    public void Thieu_file_bat_buoc_thi_bao_loi(string missing)
    {
        var files = Sample.Files(weeks: 1);
        foreach (var f in missing.Split('|')) files.Remove(f);
        Assert.Throws<FormatException>(() => ContentLoader.LoadTopic("demo", files));
    }

    [Fact]
    public void Tuan_bi_nhay_so_hoac_ngay_bi_trung_thi_bao_loi()
    {
        var gap = Sample.Files(weeks: 3);
        foreach (var f in gap.Keys.Where(k => k.StartsWith("week-02/")).ToList()) gap.Remove(f);
        Assert.Contains("tuần 2", Assert.Throws<FormatException>(() => ContentLoader.LoadTopic("demo", gap)).Message);

        var twice = Sample.Files(weeks: 1);
        twice["week-01/day-002.md"] = twice["week-01/day-001.md"];
        Assert.Contains("Ngày 1", Assert.Throws<FormatException>(() => ContentLoader.LoadTopic("demo", twice)).Message);
    }

    [Fact]
    public void File_windows_xuong_dong_crlf_va_bom_van_doc_duoc()
    {
        var unix = Sample.Files(weeks: 1);
        var windows = unix.ToDictionary(f => f.Key, f => "\uFEFF" + f.Value.Replace("\n", "\r\n"));
        static string Print(DevPath.Domain.Catalog.Topic t) => System.Text.Json.JsonSerializer.Serialize(t);
        Assert.Equal(Print(ContentLoader.LoadTopic("demo", unix)), Print(ContentLoader.LoadTopic("demo", windows)));
    }
}
