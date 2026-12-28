using DevPath.Application.Learning;
using DevPath.Domain.Learning;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

/// <summary>Luật khóa bài: lộ trình là một đường thẳng, chặng sau chỉ mở khi mọi chặng trước đã xong.</summary>
public class LearningPathTests
{
    private static readonly Progress Done = new(true, true, "");

    private static List<Node> Build(int[] finished, params string[] passed) =>
        LearningPath.Build(Sample.Topic(), finished.ToDictionary(d => d, _ => Done), passed.ToHashSet());

    private static string Status(List<Node> nodes, string id) => nodes.Single(n => n.Id == id).Status;

    [Fact]
    public void Nguoi_moi_chi_mo_bai_dau()
    {
        var nodes = Build([]);
        Assert.Equal("open", nodes[0].Status);
        Assert.All(nodes.Skip(1), n => Assert.Equal("locked", n.Status));
    }

    [Fact]
    public void Quan_tri_vien_khong_bi_khoa_chang_nao()
    {
        var nodes = LearningPath.Build(Sample.Topic(), new Dictionary<int, Progress> { [1] = Done }, new HashSet<string>(), openAll: true);
        Assert.Equal("done", nodes[0].Status);
        Assert.All(nodes.Skip(1), n => Assert.Equal("open", n.Status));
    }

    [Fact]
    public void Xong_bai_truoc_thi_mo_dung_mot_bai_tiep()
    {
        var nodes = Build([1]);
        Assert.Equal("done", Status(nodes, "day-1"));
        Assert.Equal("day-2", Assert.Single(nodes, n => n.Status == "open").Id);
    }

    [Fact]
    public void Xong_het_bai_trong_tuan_van_phai_dat_test_tuan()
    {
        Assert.Equal("open", Status(Build([1, 2]), "week-1"));
        Assert.Equal("locked", Status(Build([1, 2]), "day-3"));
        Assert.Equal("open", Status(Build([1, 2], "week-1"), "day-3"));
    }

    [Theory]
    [InlineData(true, false)]
    [InlineData(false, true)]
    public void Moi_tick_mot_phan_thi_chua_xong(bool theory, bool practice)
    {
        var nodes = LearningPath.Build(Sample.Topic(), new Dictionary<int, Progress> { [1] = new(theory, practice, "") }, new HashSet<string>());
        Assert.Equal("open", nodes[0].Status);
        Assert.Equal("locked", nodes[1].Status);
    }

    [Fact]
    public void Bai_khong_co_bai_tap_chi_can_tick_ly_thuyet()
    {
        var nodes = LearningPath.Build(Sample.Topic(exercise: "  "), new Dictionary<int, Progress> { [1] = new(true, false, "") }, new HashSet<string>());
        Assert.Equal("done", nodes[0].Status);
    }

    [Fact]
    public void Dat_test_tuan_thi_moi_bai_trong_tuan_tinh_la_xong()
    {
        var nodes = Build([], "week-1");
        Assert.All(nodes.Where(n => n.Week == 1), n => Assert.Equal("done", n.Status));
        Assert.Equal("open", Status(nodes, "day-3"));
    }

    [Fact]
    public void Bo_do_o_giua_thi_cac_bai_chua_xong_phia_sau_bi_khoa()
    {
        var nodes = Build([1, 3]);   // bỏ sót bài 2
        Assert.Equal("open", Status(nodes, "day-2"));
        Assert.Equal("done", Status(nodes, "day-3"));
        Assert.Equal("locked", Status(nodes, "day-4"));
    }

    [Fact]
    public void Test_lon_o_tuan_4_va_test_cuoi_khoa_o_tuan_cuoi()
    {
        var ids = Build([]).Select(n => n.Id).ToList();
        Assert.Equal(["day-7", "day-8", "week-4", "big-4", "day-9", "day-10", "week-5", "final"], ids.SkipWhile(i => i != "day-7"));
    }

    [Fact]
    public void Chua_dat_test_lon_thi_tuan_5_bi_khoa()
    {
        string[] weeks = ["week-1", "week-2", "week-3", "week-4"];
        Assert.Equal("locked", Status(Build([], weeks), "day-9"));
        Assert.Equal("open", Status(Build([], [.. weeks, "big-4"]), "day-9"));
    }

    [Fact]
    public void Chu_de_khong_co_cau_hoi_thi_khong_co_chang_test()
    {
        var nodes = LearningPath.Build(Sample.Topic(weeks: 4, questions: 0), new Dictionary<int, Progress>(), new HashSet<string>());
        Assert.All(nodes, n => Assert.Equal("day", n.Type));
    }
}
