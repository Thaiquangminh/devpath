using System.Net;
using System.Text;
using DevPath.Tests.Support;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.Controllers;
using Microsoft.AspNetCore.Routing;

namespace DevPath.IntegrationTests;

[Collection(ApiCollection.Name)]
public class SecurityTests(ApiFixture api)
{
    private IEnumerable<(string Method, string Url, Endpoint Endpoint)> Endpoints() =>
        api.Service<EndpointDataSource>().Endpoints.OfType<RouteEndpoint>().Where(e => e.Metadata.GetMetadata<ControllerActionDescriptor>() is not null)
            .SelectMany(e => e.Metadata.GetMetadata<HttpMethodMetadata>()!.HttpMethods.Select(m => (m, "/" + System.Text.RegularExpressions.Regex.Replace(e.RoutePattern.RawText!, @"\{[^}]+\}", "1"), (Endpoint)e)));

    /// <summary>Tự quét mọi API, nên API thêm sau này quên bảo vệ cũng bị bắt.</summary>
    [DbFact]
    public async Task Moi_api_deu_can_dang_nhap_tru_nhom_dang_nhap()
    {
        var guest = api.Anonymous();
        var open = new List<string>();
        var count = 0;
        foreach (var (method, url, endpoint) in Endpoints())
        {
            count++;
            if (endpoint.Metadata.GetMetadata<IAllowAnonymous>() is not null) { open.Add($"{method} {url}"); continue; }
            Assert.True(await guest.Status(new HttpMethod(method), url, method == "GET" ? null : new { }) == HttpStatusCode.Unauthorized, $"{method} {url}");
        }
        Assert.True(count > 50);
        Assert.Equal(["GET /api/auth/me", "POST /api/auth/email/verify", "POST /api/auth/login", "POST /api/auth/logout", "POST /api/auth/password/forgot",
            "POST /api/auth/password/reset", "POST /api/auth/register"], open.Order());
    }

    [DbFact]
    public async Task Moi_lenh_ghi_deu_can_header_chong_csrf()
    {
        var user = await api.RegisterAsync();
        user.Http.DefaultRequestHeaders.Remove("X-DevPath");
        foreach (var (method, url, _) in Endpoints().Where(e => e.Method != "GET"))
        {
            var status = await user.Status(new HttpMethod(method), url, new { });
            Assert.True(status is HttpStatusCode.BadRequest or HttpStatusCode.Forbidden or HttpStatusCode.TooManyRequests, $"{method} {url} → {status}");
        }
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, "/api/topics"));   // tài khoản vẫn còn nguyên
    }

    /// <summary>Gửi thân rỗng, null và sai kiểu vào mọi lệnh ghi: chỉ được báo lỗi của người dùng, không được 500.</summary>
    [DbFact]
    public async Task Du_lieu_rac_khong_bao_gio_gay_500()
    {
        var user = await api.RegisterAsync();
        api.Ai.Reply = "{}";
        foreach (var (method, url, _) in Endpoints().Where(e => e.Method != "GET" && !e.Url.StartsWith("/api/auth")))
            foreach (var body in new[] { "", "null", "{}", "[]", "5", "{\"answers\":null,\"weeks\":[null],\"history\":[null],\"today\":\"x\"}", "{hỏng" })
                foreach (var target in new[] { url, url.Replace("topics/1", "topics/demo").Replace("decks/1", "decks/d1").Replace("toeic/1", "toeic/t1").Replace("quizzes/1", "quizzes/week-1") }.Distinct())
                {
                    var request = new HttpRequestMessage(new HttpMethod(method), target) { Content = new StringContent(body, Encoding.UTF8, "application/json") };
                    var response = await user.Http.SendAsync(request);
                    Assert.True((int)response.StatusCode < 500 || response.StatusCode == HttpStatusCode.BadGateway, $"{method} {target} {body} → {(int)response.StatusCode}");
                }
        foreach (var (_, url, _) in Endpoints().Where(e => e.Method == "GET"))
            foreach (var query in new[] { "", "?today=x&offset=x&mode=x&q=x", "?today=0001-01-01&offset=2147483647&mode=&q=%00", "?today=9999-12-31&offset=-2147483648" })
                Assert.True((int)await user.Status(HttpMethod.Get, url + query) < 500, url + query);
    }

    [DbFact]
    public async Task Header_bao_mat()
    {
        var response = await api.Anonymous().Send(HttpMethod.Get, "/");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("nosniff", response.Headers.GetValues("X-Content-Type-Options").Single());
        var policy = response.Headers.GetValues("Content-Security-Policy").Single();
        Assert.Contains("frame-ancestors 'none'", policy);
        Assert.Matches("script-src 'self' 'wasm-unsafe-eval' 'sha256-[A-Za-z0-9+/=]{44}'", policy);
        Assert.DoesNotContain("'unsafe-inline'", policy[policy.IndexOf("script-src", StringComparison.Ordinal)..]);
        Assert.DoesNotContain("'unsafe-eval'", policy);
        Assert.False(response.Headers.Contains("Strict-Transport-Security"));   // localhost, http
        Assert.True((await api.Anonymous().Send(HttpMethod.Get, "/api/topics")).Headers.Contains("X-Content-Type-Options"));

        var https = api.Anonymous().Http;
        https.DefaultRequestHeaders.Host = "miu.example";
        var secure = await https.GetAsync("https://miu.example/");
        Assert.True(secure.Headers.Contains("Strict-Transport-Security"));
    }

    [DbFact]
    public async Task Sai_mat_khau_10_lan_tu_nhieu_ip_thi_khoa_tam_ten_do()
    {
        var user = await api.RegisterAsync();
        var login = new { username = user.Username, password = "sai-mat-khau" };
        for (var i = 0; i < 10; i++) Assert.Equal(HttpStatusCode.Unauthorized, await api.Anonymous().Status(HttpMethod.Post, "/api/auth/login", login));
        Assert.Equal(HttpStatusCode.TooManyRequests, await api.Anonymous().Status(HttpMethod.Post, "/api/auth/login", login with { password = Client.Password }));
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, "/api/topics"));   // phiên đang mở không sao
    }

    [DbFact]
    public async Task Tat_dang_ky_thi_khong_tao_them_duoc_tai_khoan()
    {
        await using var closed = api.WithSettings(("Auth:AllowRegister", "false"));
        var guest = api.Anonymous(closed);
        Assert.False((bool)(await guest.Get("/api/auth/me"))["canRegister"]!);
        Assert.Equal(HttpStatusCode.Forbidden, await guest.Status(HttpMethod.Post, "/api/auth/register", new { username = guest.Username, password = Client.Password }));
        Assert.True((bool)(await api.Anonymous().Get("/api/auth/me"))["canRegister"]!);
    }

    [DbFact]
    public async Task Tran_chung_cua_tro_ly_ap_dung_cho_moi_tai_khoan()
    {
        await using var server = api.WithSettings(("Anthropic:PerDay", "2"));
        api.Ai.Reply = """{"meaning":"nghĩa"}""";
        var codes = new List<HttpStatusCode>();
        for (var i = 0; i < 3; i++)
        {
            var user = api.Anonymous(server);
            await user.Ok(HttpMethod.Post, "/api/auth/register", new { username = user.Username, password = Client.Password });
            codes.Add(await user.Status(HttpMethod.Post, "/api/english/define", new { word = "cat" }));
        }
        Assert.Equal([HttpStatusCode.OK, HttpStatusCode.OK, HttpStatusCode.TooManyRequests], codes);
    }

    [DbFact]
    public async Task Doi_mat_khau_giu_lua_chon_ghi_nho()
    {
        var user = await api.RegisterAsync();
        foreach (var remember in new[] { true, false })
        {
            var http = api.Anonymous();
            await http.Ok(HttpMethod.Post, "/api/auth/login", new { username = user.Username, password = Client.Password, remember });
            var response = await http.Send(HttpMethod.Put, "/api/auth/password", new { current = Client.Password, next = Client.Password });
            Assert.Equal(remember, response.Headers.GetValues("Set-Cookie").Last().Contains("expires=", StringComparison.OrdinalIgnoreCase));
        }
    }
}
