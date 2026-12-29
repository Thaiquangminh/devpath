using System.Net;
using System.Text.Json.Nodes;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

/// <summary>Luồng học thật qua HTTP và SQL: khóa bài, làm test, ôn tập, thi thử, sao lưu.</summary>
[Collection(ApiCollection.Name)]
public class LearningFlowTests(ApiFixture api)
{
    private const string T = "/api/topics/demo";

    private static string? StatusOf(JsonNode topic, string id) =>
        (string?)topic["weeks"]!.AsArray().SelectMany(w => w!["nodes"]!.AsArray()).Single(n => (string)n!["id"]! == id)!["status"];

    [DbFact]
    public async Task Quan_tri_vien_mo_duoc_bai_dang_khoa_va_mat_quyen_thi_khoa_lai()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{T}/days/3"));

        await api.SetAdminAsync(user, true);   // có hiệu lực ngay, không cần đăng nhập lại
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, $"{T}/days/3"));
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, $"{T}/quizzes/week-2"));
        Assert.Equal("open", StatusOf(await user.Get(T), "day-3"));

        await api.SetAdminAsync(user, false);
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{T}/days/3"));
        Assert.Equal("locked", StatusOf(await user.Get(T), "day-3"));
    }

    [DbFact]
    public async Task Hoc_xong_tuan_1_roi_moi_vao_duoc_tuan_2()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, $"{T}/days/1"));
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{T}/days/2"));
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Put, $"{T}/days/2/progress", new { theory = true }));

        await user.FinishDay(1);
        await user.FinishDay(2);
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{T}/days/3"));

        Assert.False((bool)(await user.TakeQuiz("week-1", 12))["passed"]!);
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{T}/days/3"));
        Assert.True((bool)(await user.TakeQuiz("week-1", 14))["passed"]!);
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, $"{T}/days/3"));

        var topic = await user.Get(T);
        Assert.Equal("done", StatusOf(topic, "week-1"));
        Assert.Equal("open", StatusOf(topic, "day-3"));
        Assert.Equal(70, (int)topic["best"]!["week-1"]!);
    }

    [DbFact]
    public async Task Di_het_lo_trinh_bang_thi_vuot_test_lon_va_test_cuoi()
    {
        var user = await api.RegisterAsync();
        for (var w = 1; w <= 4; w++) Assert.True((bool)(await user.TakeQuiz($"week-{w}", 16))["passed"]!);
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{T}/days/9"));
        Assert.Equal(80, (int)(await user.TakeQuiz("big-4", 56))["total"]!);
        await user.TakeQuiz("week-5", 16);
        Assert.True((bool)(await user.TakeQuiz("final", 70))["passed"]!);
        Assert.All((await user.Get(T))["weeks"]!.AsArray().SelectMany(w => w!["nodes"]!.AsArray()), n => Assert.Equal("done", (string)n!["status"]!));
    }

    [DbFact]
    public async Task De_thi_khong_kem_dap_an()
    {
        var user = await api.RegisterAsync();
        var body = (await user.Get($"{T}/quizzes/week-1"))["questions"]!.AsArray();
        Assert.All(body, q => Assert.Equal(["body", "id", "options", "text"], q!.AsObject().Select(p => p.Key).Order()));
    }

    [DbFact]
    public async Task Nop_trung_dong_thoi_chi_mot_lan_duoc_tinh()
    {
        var user = await api.RegisterAsync();
        var quiz = await user.Get($"{T}/quizzes/week-1");
        var body = new { attemptNo = 1, answers = Client.Answers(quiz, 10) };
        var codes = await Task.WhenAll(Enumerable.Range(0, 6).Select(_ => user.Status(HttpMethod.Post, $"{T}/quizzes/week-1", body)));
        Assert.Single(codes, HttpStatusCode.OK);
        Assert.Equal(5, codes.Count(c => c == HttpStatusCode.Conflict));
    }

    [DbFact]
    public async Task Tien_do_cua_nguoi_nay_khong_lo_sang_nguoi_khac()
    {
        var (a, b) = (await api.RegisterAsync(), await api.RegisterAsync());
        await a.FinishDay(1);
        await a.Ok(HttpMethod.Put, $"{T}/days/1/progress", new { note = "bí mật của a" });
        Assert.Equal(HttpStatusCode.Forbidden, await b.Status(HttpMethod.Get, $"{T}/days/2"));
        Assert.Equal("", (string)(await b.Get($"{T}/days/1"))["progress"]!["note"]!);
        Assert.Empty((await b.Get("/api/notes")).AsArray());

        var card = await a.Ok(HttpMethod.Post, "/api/cards", new { topicId = "demo", day = 1, front = "f", back = "b", today = Client.Today });
        await b.Send(HttpMethod.Delete, $"/api/cards/{(long)card!["id"]!}");   // trả 204 nhưng không được xóa thẻ của a
        Assert.Equal(1, (int)(await a.Get($"/api/cards/summary?today={Client.Today}"))["total"]!);
    }

    [DbFact]
    public async Task Binh_luan_chi_nguoi_viet_hoac_quan_tri_xoa_duoc()
    {
        var (a, b) = (await api.RegisterAsync(), await api.RegisterAsync());
        var id = (long)(await a.Ok(HttpMethod.Post, $"{T}/days/1/comments", new { body = "chào" }))!["id"]!;
        Assert.NotEqual(HttpStatusCode.NoContent, await b.Status(HttpMethod.Delete, $"/api/comments/{id}"));
        Assert.Equal(HttpStatusCode.NoContent, await api.Admin.Status(HttpMethod.Delete, $"/api/comments/{id}"));
        Assert.Equal(HttpStatusCode.Forbidden, await a.Status(HttpMethod.Post, $"{T}/days/5/comments", new { body = "bài khóa" }));
    }

    [DbFact]
    public async Task Thi_thu_qua_http_va_cau_sai_vao_trang_cau_sai()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Post, $"{T}/mock/start", new { weeks = new[] { 1 }, count = 10 }));
        await user.FinishDay(1);
        await user.FinishDay(2);
        var quiz = (await user.Ok(HttpMethod.Post, $"{T}/mock/start", new { weeks = new[] { 1 }, count = 10 }))!;
        var submit = new { seed = (int)quiz["seed"]!, weeks = new[] { 1 }, count = 10, answers = Client.Answers(quiz, 8), seconds = 30, today = Client.Today };
        Assert.Equal(8, (int)(await user.Ok(HttpMethod.Post, $"{T}/mock/submit", submit))!["score"]!);
        Assert.Equal(HttpStatusCode.Conflict, await user.Status(HttpMethod.Post, $"{T}/mock/submit", submit));
        Assert.Equal(2, (await user.Get("/api/mistakes")).AsArray().Count);
    }

    [DbFact]
    public async Task Sao_luu_hoc_lai_tu_dau_roi_khoi_phuc()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        await user.Ok(HttpMethod.Put, $"{T}/days/1/progress", new { note = "ghi chú", bookmarked = true });
        await user.TakeQuiz("week-1", 18);
        var backup = await user.Get("/api/backup");

        await user.Ok(HttpMethod.Delete, $"{T}/progress");
        Assert.Equal("open", StatusOf(await user.Get(T), "day-1"));

        await user.Ok(HttpMethod.Post, "/api/backup", backup);
        Assert.Equal("done", StatusOf(await user.Get(T), "week-1"));
        Assert.Equal("ghi chú", (string)(await user.Get($"{T}/days/1"))["progress"]!["note"]!);
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Post, "/api/backup", new { app = "khac", version = 1 }));
    }
}
