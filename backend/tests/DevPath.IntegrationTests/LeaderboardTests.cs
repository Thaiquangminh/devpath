using System.Net;
using System.Text.Json.Nodes;
using DevPath.Application.Leaderboard;
using DevPath.Infrastructure.Persistence;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

[Collection(ApiCollection.Name)]
public class LeaderboardTests(ApiFixture api)
{
    private static async Task<JsonNode?> Mine(Client user, string query = "period=all") => (await user.Get($"/api/leaderboard?{query}"))["me"];
    private static async Task<int> Points(Client user, string query = "period=all") => (int?)(await Mine(user, query))?["points"] ?? 0;
    private static async Task<int> Id(Client user) => (int)(await user.Get("/api/auth/me"))["user"]!["id"]!;

    [DbFact]
    public async Task Bai_test_co_diem_lam_lai_chi_tinh_lan_cao_nhat()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        Assert.Null(await Mine(user));
        await user.TakeQuiz("week-1", 8);   // dưới một nửa: 0 điểm
        Assert.Null(await Mine(user));
        await user.TakeQuiz("week-1", 20);  // đã xem đáp án: 70%
        Assert.Equal(70, await Points(user));
        await user.TakeQuiz("week-1", 20);
        var me = await Mine(user);
        Assert.Equal((70, 1), ((int)me!["points"]!, (int)me["tests"]!));

        var ace = await api.RegisterAsync();
        await ace.FinishDay(1);
        await ace.TakeQuiz("week-1", 18);
        await ace.TakeQuiz("week-1", 12);
        Assert.Equal(90, await Points(ace));
        Assert.Equal((90, 0), (await Points(ace, "period=week&subject=tech"), await Points(ace, "period=week&subject=english")));
        Assert.True((int)(await Mine(ace))!["rank"]! < (int)(await Mine(user))!["rank"]!);
    }

    [DbFact]
    public async Task Khoi_phuc_sao_luu_khong_them_duoc_diem()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        await user.TakeQuiz("week-1", 12);
        var backup = await user.Get("/api/backup");
        backup["attempts"]![0]!["score"] = 10;
        await user.Ok(HttpMethod.Post, "/api/backup", backup);
        Assert.Equal(60, await Points(user));
        await api.Service<DatabaseInitializer>().InitAsync();   // khởi động lại server cũng không tính lại từ dữ liệu khôi phục
        Assert.Equal(60, await Points(user));
    }

    [DbFact]
    public async Task Ky_truoc_khong_tinh_vao_tuan_nay_va_co_top_ba()
    {
        var user = await api.RegisterAsync();
        var id = await Id(user);
        var (before, start, _) = LeaderboardService.Bounds("week", DateTime.UtcNow, 0);
        await api.Sql($"INSERT INTO test_points (user_id, subject, ref, score, total, points, created_at) VALUES ({id}, 'tech', 'cu', 10, 10, 100000, '{before:O}'), ({id}, 'tech', 'moi', 10, 10, 99999, '{start:O}')");
        var board = await user.Get("/api/leaderboard?period=week&offset=0");
        Assert.Equal((1, 99999, 1), ((int)board["me"]!["rank"]!, (int)board["me"]!["points"]!, (int)board["me"]!["tests"]!));
        Assert.Equal((id, 100000), ((int)board["previous"]![0]!["userId"]!, (int)board["previous"]![0]!["points"]!));
        Assert.Equal(199999, await Points(user));
        await user.Ok(HttpMethod.Delete, "/api/auth/account", new { password = Client.Password });
    }

    [DbFact]
    public async Task Khong_lo_email_va_ten_dang_nhap()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        await user.TakeQuiz("week-1", 20);
        var entry = (await Mine(user))!.AsObject().Select(p => p.Key);
        Assert.DoesNotContain("email", entry);
        Assert.DoesNotContain("username", entry);
    }

    [DbTheory]
    [InlineData("period=year", HttpStatusCode.BadRequest)]
    [InlineData("subject=toan", HttpStatusCode.BadRequest)]
    [InlineData("period=month&offset=-99999999", HttpStatusCode.OK)]
    [InlineData("", HttpStatusCode.OK)]
    public async Task Tham_so_la(string query, HttpStatusCode expected) =>
        Assert.Equal(expected, await api.Admin.Status(HttpMethod.Get, $"/api/leaderboard?{query}"));
}
