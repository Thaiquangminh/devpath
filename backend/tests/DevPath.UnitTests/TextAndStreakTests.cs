using System.Text.Json;
using DevPath.Api.Extensions;
using DevPath.Api.Serialization;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English;
using DevPath.Application.Library;
using DevPath.Application.Stats;

namespace DevPath.UnitTests;

public class StreakTests
{
    private static readonly DateOnly Today = new(2026, 3, 10);

    [Theory]
    [InlineData("", 0, 0)]
    [InlineData("0", 1, 1)]
    [InlineData("1", 1, 1)]              // hôm nay chưa học: chuỗi tới hôm qua vẫn còn
    [InlineData("2", 0, 1)]
    [InlineData("0,1,2,4,5,6,7", 3, 4)]
    [InlineData("1,2,3,9,10", 3, 3)]
    public void Chuoi_ngay_hoc(string daysAgo, int current, int longest)
    {
        var days = daysAgo.Split(',', StringSplitOptions.RemoveEmptyEntries).Select(d => Today.AddDays(-int.Parse(d))).ToHashSet();
        Assert.Equal((current, longest), StatsService.Streaks(days, Today));
    }

    [Theory]
    [InlineData("0,1,2,3,4,5,6", 7, 1)]               // đủ 7 ngày: được một lượt
    [InlineData("0,2,3,4,5,6,7,8", 8, 0)]             // lỡ hôm qua: dùng lượt, chuỗi còn nguyên
    [InlineData("0,3,4,5,6,7,8,9", 1, 0)]             // lỡ hai ngày mà chỉ có một lượt: đứt
    [InlineData("2,3,4,5,6,7,8", 7, 0)]               // lỡ hôm qua, hôm nay chưa học: vẫn còn chuỗi
    [InlineData("0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20", 21, 2)]   // giữ tối đa hai lượt
    public void Dong_bang_chuoi(string daysAgo, int current, int freezes)
    {
        var days = daysAgo.Split(',').Select(d => Today.AddDays(-int.Parse(d))).ToHashSet();
        var state = StatsService.StreakState(days, Today);
        Assert.Equal((current, freezes), (state.Current, state.Freezes));
    }
}

public class EnglishTextTests
{
    [Theory]
    [InlineData("  Hello   World ", "hello world")]
    [InlineData("hello .", "hello")]
    [InlineData("Don’t!", "don't")]
    [InlineData("a\tb\n", "a b")]
    [InlineData(null, "")]
    [InlineData("?!", "")]
    public void Chuan_hoa(string? given, string expected) => Assert.Equal(expected, EnglishText.Normalize(given));

    [Fact]
    public void Cat_khong_lam_vo_emoji() => Assert.Equal("a", EnglishText.Cut("a😀", 2));
}

public class CleanStringTests
{
    private static readonly JsonSerializerOptions Options = new() { Converters = { new CleanStringConverter() } };

    [Fact]
    public void Bo_ky_tu_null_ca_o_khoa_cua_tu_dien()
    {
        var value = JsonSerializer.Deserialize<Dictionary<string, string?>>("""{"a\u0000b":"c\u0000d","n":null}""", Options)!;
        Assert.Equal("cd", value["ab"]);
        Assert.Null(value["n"]);
    }

    [Theory]
    [InlineData("\"\\ud83d\"")]
    [InlineData("5")]
    public void Chuoi_hong_hoac_sai_kieu_nem_JsonException(string json) =>
        Assert.Throws<JsonException>(() => JsonSerializer.Deserialize<string>(json, Options));

    [Fact]
    public void Ghi_ra_roi_doc_lai_y_nguyen()
    {
        var text = "Tiếng Việt “😀” <b> \n";
        Assert.Equal(text, JsonSerializer.Deserialize<string>(JsonSerializer.Serialize(text, Options), Options));
    }
}

public class SecurityHeaderTests
{
    [Fact]
    public void Chi_bam_script_nam_san_trong_trang()
    {
        Assert.Equal("", SecurityHeadersExtensions.ScriptHashes("<script type=\"module\" src=\"/a.js\"></script>"));
        // printf 'a' | openssl dgst -sha256 -binary | base64
        Assert.Equal(" 'sha256-ypeBEsobvcr6wjGzmiPcTaeG7/gUfE5yuYB3ha/uSLs='", SecurityHeadersExtensions.ScriptHashes("<head><script>a</script></head>"));
    }
}

public class UploadReaderTests
{
    private static UploadFile File(string name, string body)
    {
        var bytes = System.Text.Encoding.UTF8.GetBytes(body);
        return new UploadFile(name, () => new MemoryStream(bytes));
    }

    private static UploadFile Zip(params (string Path, string Body)[] entries)
    {
        var buffer = new MemoryStream();
        using (var zip = new System.IO.Compression.ZipArchive(buffer, System.IO.Compression.ZipArchiveMode.Create, true))
            foreach (var (path, body) in entries)
            {
                using var w = new StreamWriter(zip.CreateEntry(path).Open());
                w.Write(body);
            }
        return new UploadFile("bai.zip", () => new MemoryStream(buffer.ToArray()));
    }

    [Fact]
    public async Task Bo_thu_muc_boc_ngoai_file_rac_bom_va_ky_tu_null()
    {
        var result = await UploadReader.ReadAsync([Zip(("chu-de/topic.md", "\uFEFFa\0b"), ("chu-de/week-01/week.md", "w"), ("__MACOSX/chu-de/topic.md", "rác"),
            ("chu-de/.DS_Store", "rác"), ("chu-de/anh.png", "rác"))]);
        Assert.Equal("chu-de", result.FolderName);
        Assert.Equal(["topic.md", "week-01/week.md"], result.Files.Keys.Order());
        Assert.Equal("ab", result.Files["topic.md"]);
    }

    [Fact]
    public async Task Duong_dan_trung_file_hong_hoac_khong_co_file_deu_bao_400()
    {
        foreach (var files in new[]
                 {
                     new[] { Zip(("a/topic.md", "1"), ("a/week-01/week.md", "2"), ("week-01/week.md", "3")) },
                     [Zip(("topic.md", "1"), ("topic.md", "2"))],
                     [Zip(("a/topic.md", "1"), ("b/topic.md", "2"))],
                     [File("day-001.md", "1"), File("day-001.md", "2")],
                     [File("x.zip", "không phải zip")],
                     [],
                 })
            await Assert.ThrowsAsync<BadRequestException>(() => UploadReader.ReadAsync(files));
    }

    [Theory]
    [InlineData("topic.md", true)]
    [InlineData("week-01/day-001.md", true)]
    [InlineData("week-01/day-001.big.task.sql", true)]
    [InlineData("week-1/day-001.md", false)]
    [InlineData("../topic.md", false)]
    [InlineData("week-01/../../etc.md", false)]
    public void Chi_nhan_duong_dan_dung_quy_uoc(string path, bool ok) => Assert.Equal(ok, UploadReader.IsContentPath(path));

    [Fact]
    public void Mot_file_md_thanh_chu_de_du_tuan()
    {
        var text = "# Nhập môn Đồ thị\nMô tả\n" + string.Concat(Enumerable.Range(1, 9).Select(i => $"## Bài {i}: Bài số {i}\nLý thuyết\n```\n## Bài: trong mã\n```\n### Bài tập\nLàm\n### Đáp án\nXong\n"))
            + "## Test\n### Câu 1?\n- [x] a\n- [ ] b\n> vì\n";
        var (id, files) = SingleFile.Convert(text);
        var topic = DevPath.Application.Library.ContentLoader.LoadTopic(id, files);
        Assert.Equal(("nhap-mon-do-thi", 2, 9), (id, topic.Weeks.Count, topic.Weeks.Sum(w => w.Days.Count)));
        Assert.Equal("Câu 1?", Assert.Single(topic.Weeks[1].Quiz).Text);
        Assert.Contains("## Bài: trong mã", topic.Weeks[0].Days[0].Theory);
        Assert.Equal("Xong", topic.Weeks[1].Days[1].Answer);
    }

    [Fact]
    public void Mot_file_md_co_trac_nghiem_tung_bai()
    {
        var (id, files) = SingleFile.Convert("# Tên\n## Bài: A\nx\n### Đáp án\nXong\n### Trắc nghiệm\n#### Câu 1?\n- [x] a\n- [ ] b\n> vì\n#### Câu 2?\n- [ ] a\n- [x] b\n## Bài: B\ny\n");
        var days = DevPath.Application.Library.ContentLoader.LoadTopic(id, files).Weeks[0].Days;
        Assert.Equal(["Câu 1?", "Câu 2?"], days[0].Quiz.Select(q => q.Text));
        Assert.Equal("Xong", days[0].Answer);
        Assert.Empty(days[1].Quiz);
    }

    [Theory]
    [InlineData("# Tên\n## Bài: A\nx\n### Trắc nghiệm\nkhông có câu")]
    [InlineData("không có tiêu đề")]
    [InlineData("# Tên\nkhông có bài")]
    [InlineData("# Tên\n## Test\n### A?\n- [x] a\n- [ ] b")]
    [InlineData("# Tên\n## Bài: A\nx\n## Test\n### A?\n- [x] a\n- [x] b")]
    [InlineData("# ???\n## Bài: A\nx")]
    public void Mot_file_md_sai_thi_bao_400(string text) => Assert.Throws<BadRequestException>(() => SingleFile.Convert(text));
}
