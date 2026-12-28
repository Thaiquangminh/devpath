using System.Net;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

[Collection(ApiCollection.Name)]
public class AuthTests(ApiFixture api)
{
    [DbFact]
    public async Task Chua_dang_nhap_thi_401()
    {
        var guest = api.Anonymous();
        foreach (var url in new[] { "/api/topics", "/api/topics/demo/days/1", "/api/topics/demo/quizzes/week-1", "/api/backup", "/api/library", "/api/english/summary", "/api/ai/status" })
            Assert.Equal(HttpStatusCode.Unauthorized, await guest.Status(HttpMethod.Get, url));
        Assert.Null((await guest.Get("/api/auth/me"))["user"]);
    }

    [DbFact]
    public async Task Lenh_ghi_thieu_header_bi_tu_choi()
    {
        var user = await api.RegisterAsync();
        user.Http.DefaultRequestHeaders.Remove("X-DevPath");
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Put, "/api/topics/demo/days/1/progress", new { theory = true }));
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, "/api/topics/demo"));
    }

    [DbFact]
    public async Task Quyen_quan_tri_chi_cap_bang_DB_va_nguoi_thuong_khong_sua_duoc_bai()
    {
        Assert.False(api.FirstUserWasAdmin);
        Assert.True((bool)(await api.Admin.Get("/api/auth/me"))["user"]!["isAdmin"]!);
        var user = await api.RegisterAsync();
        Assert.False((bool)(await user.Get("/api/auth/me"))["user"]!["isAdmin"]!);
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Delete, "/api/library/demo"));
        var form = new MultipartFormDataContent { { new StringContent("# X\n\n## Bài: Y\nZ"), "files", "x.md" } };
        Assert.Equal(HttpStatusCode.Forbidden, (await user.Http.PostAsync("/api/library/upload", form)).StatusCode);
    }

    [DbFact]
    public async Task Dang_nhap_sai_401_trung_ten_409_mat_khau_ngan_400()
    {
        var user = await api.RegisterAsync();
        var other = api.Anonymous();
        Assert.Equal(HttpStatusCode.Unauthorized, await other.Status(HttpMethod.Post, "/api/auth/login", new { username = user.Username, password = "sai-mat-khau" }));
        Assert.Equal(HttpStatusCode.Conflict, await other.Status(HttpMethod.Post, "/api/auth/register", new { username = user.Username, password = Client.Password }));
        Assert.Equal(HttpStatusCode.BadRequest, await other.Status(HttpMethod.Post, "/api/auth/register", new { username = "nguoi-khac", password = "ngan" }));
        Assert.Equal(HttpStatusCode.OK, await other.Status(HttpMethod.Post, "/api/auth/login", new { username = user.Username.ToUpperInvariant(), password = Client.Password }));
    }

    [DbFact]
    public async Task Doi_mat_khau_thi_thiet_bi_khac_bi_dang_xuat()
    {
        var phone = await api.RegisterAsync();
        var laptop = api.Anonymous();
        await laptop.Ok(HttpMethod.Post, "/api/auth/login", new { username = phone.Username, password = Client.Password });
        await phone.Ok(HttpMethod.Put, "/api/auth/password", new { current = Client.Password, next = "mat-khau-moi" });
        Assert.Equal(HttpStatusCode.OK, await phone.Status(HttpMethod.Get, "/api/topics"));
        Assert.Equal(HttpStatusCode.Unauthorized, await laptop.Status(HttpMethod.Get, "/api/topics"));
    }

    [DbFact]
    public async Task Xoa_tai_khoan_can_dung_mat_khau_va_mat_hieu_luc_ngay()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Delete, "/api/auth/account", new { password = "sai" }));
        await user.Ok(HttpMethod.Delete, "/api/auth/account", new { password = Client.Password });
        Assert.Equal(HttpStatusCode.Unauthorized, await user.Status(HttpMethod.Post, "/api/auth/login", new { username = user.Username, password = Client.Password }));
    }

    [DbFact]
    public async Task Dang_nhap_qua_20_lan_mot_phut_thi_429()
    {
        var client = api.Anonymous();
        var codes = new List<HttpStatusCode>();
        for (var i = 0; i < 45; i++) codes.Add(await client.Status(HttpMethod.Post, "/api/auth/login", new { username = $"khong-co-{i}", password = "x" }));
        Assert.All(codes.Take(20), c => Assert.Equal(HttpStatusCode.Unauthorized, c));
        Assert.Contains(HttpStatusCode.TooManyRequests, codes);
    }
}
