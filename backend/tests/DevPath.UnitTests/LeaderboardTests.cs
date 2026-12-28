using DevPath.Application.Auth;
using DevPath.Application.Leaderboard;

namespace DevPath.UnitTests;

public class PointRulesTests
{
    [Theory]
    [InlineData(100, 10, 10, 100, 70)]
    [InlineData(100, 5, 10, 50, 35)]
    [InlineData(100, 4, 10, 0, 0)]      // dưới một nửa
    [InlineData(300, 29, 30, 290, 203)]
    [InlineData(100, 0, 0, 0, 0)]
    public void Tinh_diem(double max, int score, int total, int first, int repeat) => Assert.Equal((first, repeat), PointRules.Points(max, score, total));

    [Fact]
    public void Bai_kho_hon_duoc_nhieu_diem_hon()
    {
        Assert.Equal(20, PointRules.OfQuiz("day-3"));
        Assert.Equal((100, 300, 500), (PointRules.OfQuiz("week-3"), PointRules.OfQuiz("big-1"), PointRules.OfQuiz("final")));
        Assert.Equal((500, 250, 250, 50), (PointRules.OfToeic("full"), PointRules.OfToeic("listening"), PointRules.OfToeic("reading"), PointRules.OfToeic("part-5")));
    }

    [Fact]
    public void Tuan_bat_dau_thu_hai_theo_gio_nguoi_xem()
    {
        // 18:00 UTC Chủ nhật 7/6/2026 = 1:00 sáng thứ Hai 8/6 ở Việt Nam
        var now = new DateTime(2026, 6, 7, 18, 0, 0, DateTimeKind.Utc);
        Assert.Equal(new DateTime(2026, 6, 7, 17, 0, 0), LeaderboardService.Bounds("week", now, -420).Start);
        Assert.Equal(new DateTime(2026, 6, 1), LeaderboardService.Bounds("week", now, 0).Start);
        var month = LeaderboardService.Bounds("month", now, 0);
        Assert.Equal((new DateTime(2026, 5, 1), new DateTime(2026, 6, 1), new DateTime(2026, 7, 1)), month);
    }
}

public class ImageCheckTests
{
    [Fact]
    public void Doc_kich_thuoc_jpeg_va_webp()
    {
        byte[] jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 0, 4, 0, 0, 0xFF, 0xC0, 0, 17, 8, 1, 0, 0, 200, 3, 1, 1, 1];
        Assert.Equal(("image/jpeg", 200, 256), ImageCheck.Read(jpeg));
        byte[] webp = [.. "RIFF"u8, 0, 0, 0, 0, .. "WEBPVP8X"u8, 10, 0, 0, 0, 0, 0, 0, 0, 255, 0, 0, 99, 0, 0];
        Assert.Equal(("image/webp", 256, 100), ImageCheck.Read(webp));
    }

    [Fact]
    public void File_la_hoac_cut_thi_null()
    {
        Assert.Null(ImageCheck.Read("<html>"u8));
        Assert.Null(ImageCheck.Read([]));
        Assert.Null(ImageCheck.Read([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0, 0, 0, 0, 0, 0]));
        Assert.Null(ImageCheck.Read([0xFF, 0xD8, 0xFF]));
    }
}
