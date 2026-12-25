using System.Net;
using System.Net.Http.Headers;
using System.Text.Json.Nodes;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

/// <summary>Email, quên mật khẩu, ảnh đại diện, đăng xuất các thiết bị khác.</summary>
[Collection(ApiCollection.Name)]
public class AccountTests(ApiFixture api)
{
    private const string A = "/api/auth";
    private const string NewPassword = "mat-khau-moi-456";
    internal static readonly byte[] Png = Convert.FromBase64String("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==");

    private static string Address(string name) => $"{name}-{Guid.NewGuid():N}@example.com";

    private async Task<(Client User, string Email)> WithEmail(bool verified = true)
    {
        var user = await api.RegisterAsync();
        var email = Address("a");
        await user.Ok(HttpMethod.Put, $"{A}/email", new { email = email.ToUpperInvariant(), password = Client.Password });
        if (verified) await api.Anonymous().Ok(HttpMethod.Post, $"{A}/email/verify", new { token = api.Mail.Token(email, "verify-email") });
        return (user, email);
    }

    private static async Task<JsonNode> Me(Client user) => (await user.Get($"{A}/me"))["user"]!;
    private static object Login(string username, string password = Client.Password) => new { username, password };

    /// <summary>Lùi giờ gửi để không vướng khoảng chờ một phút giữa hai email.</summary>
    private Task Age(string email) => api.Sql($"UPDATE email_tokens SET created_at = created_at - interval '2 minutes' WHERE email = '{email}'");

    [DbFact]
    public async Task Dang_ky_kem_email_thi_nhan_link_va_xac_minh_mot_lan()
    {
        var user = api.Anonymous();
        var email = Address("dk");
        var created = await user.Ok(HttpMethod.Post, $"{A}/register", new { username = user.Username, displayName = "Mới", password = Client.Password, email });
        Assert.False((bool)created!["emailVerified"]!);
        var other = api.Anonymous();
        Assert.Equal(HttpStatusCode.Unauthorized, await other.Status(HttpMethod.Post, $"{A}/login", Login(email)));   // chưa xác minh thì chưa đăng nhập bằng email

        var token = api.Mail.Token(email, "verify-email");
        await other.Ok(HttpMethod.Post, $"{A}/email/verify", new { token });
        Assert.True((bool)(await Me(user))["emailVerified"]!);
        Assert.Equal(HttpStatusCode.BadRequest, await other.Status(HttpMethod.Post, $"{A}/email/verify", new { token }));
        await other.Ok(HttpMethod.Post, $"{A}/login", Login($"  {email.ToUpperInvariant()} "));
        Assert.Equal(user.Username, (string)(await Me(other))["username"]!);
    }

    [DbTheory]
    [InlineData("khong-phai-email")]
    [InlineData("a@b")]
    [InlineData("a b@c.vn")]
    [InlineData("a@c.vn\r\nBcc: x@y.vn")]
    [InlineData("a@-c.vn")]
    public async Task Email_sai_dang_bi_tu_choi(string email)
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Put, $"{A}/email", new { email, password = Client.Password }));
    }

    [DbFact]
    public async Task Doi_email_can_mat_khau_va_huy_link_cu()
    {
        var (user, first) = await WithEmail(verified: false);
        var old = api.Mail.Token(first, "verify-email");
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Put, $"{A}/email", new { email = Address("b"), password = "sai-mat-khau" }));
        var second = Address("b");
        await user.Ok(HttpMethod.Put, $"{A}/email", new { email = second, password = Client.Password });
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Post, $"{A}/email/verify", new { token = old }));
        await user.Ok(HttpMethod.Post, $"{A}/email/verify", new { token = api.Mail.Token(second, "verify-email") });
        var me = await user.Ok(HttpMethod.Put, $"{A}/email", new { email = "", password = Client.Password });
        Assert.Null(me!["email"]);
        Assert.Contains(api.Mail.To(second), m => m.Text.Contains("gỡ"));   // địa chỉ cũ được báo
    }

    [DbFact]
    public async Task Go_email_nguoi_khac_khong_chiem_duoc_cho_cua_ho()
    {
        var (squatter, email) = await WithEmail(verified: false);
        var stolen = api.Mail.Token(email, "verify-email");
        var owner = await api.RegisterAsync();
        await owner.Ok(HttpMethod.Put, $"{A}/email", new { email, password = Client.Password });
        await owner.Ok(HttpMethod.Post, $"{A}/email/verify", new { token = api.Mail.Token(email, "verify-email") });
        Assert.Equal(HttpStatusCode.Conflict, await squatter.Status(HttpMethod.Post, $"{A}/email/verify", new { token = stolen }));
        Assert.False((bool)(await Me(squatter))["emailVerified"]!);
        Assert.True((bool)(await Me(owner))["emailVerified"]!);
    }

    [DbFact]
    public async Task Gui_lai_phai_cach_mot_phut_va_co_han_muc_ngay()
    {
        var (user, email) = await WithEmail(verified: false);
        Assert.Equal(HttpStatusCode.TooManyRequests, await user.Status(HttpMethod.Post, $"{A}/email/resend"));
        for (var i = 0; i < 5; i++)
        {
            await Age(email);
            await user.Ok(HttpMethod.Post, $"{A}/email/resend");
        }
        await Age(email);
        Assert.Equal(HttpStatusCode.TooManyRequests, await user.Status(HttpMethod.Post, $"{A}/email/resend"));
        // Tài khoản khác cũng không dội thêm thư được vào hộp thư đó
        var sent = api.Mail.To(email).Count;
        await (await api.RegisterAsync()).Ok(HttpMethod.Put, $"{A}/email", new { email, password = Client.Password });
        Assert.Equal(sent, api.Mail.To(email).Count);
    }

    [DbFact]
    public async Task Quen_mat_khau_dat_lai_duoc_va_dang_xuat_moi_thiet_bi()
    {
        var (user, email) = await WithEmail();
        await Age(email);
        var visitor = api.Anonymous();
        await visitor.Ok(HttpMethod.Post, $"{A}/password/forgot", new { account = user.Username });
        var token = api.Mail.Token(email, "reset-password");
        Assert.Equal(HttpStatusCode.BadRequest, await visitor.Status(HttpMethod.Post, $"{A}/password/reset", new { token, password = "ngan" }));
        await visitor.Ok(HttpMethod.Post, $"{A}/password/reset", new { token, password = NewPassword });   // mật khẩu ngắn ở trên không làm mất link
        Assert.Null((await user.Get($"{A}/me"))["user"]);
        Assert.Equal(HttpStatusCode.BadRequest, await visitor.Status(HttpMethod.Post, $"{A}/password/reset", new { token, password = NewPassword }));
        Assert.Equal(HttpStatusCode.Unauthorized, await visitor.Status(HttpMethod.Post, $"{A}/login", Login(user.Username)));
        await visitor.Ok(HttpMethod.Post, $"{A}/login", Login(email, NewPassword));
    }

    [DbFact]
    public async Task Quen_mat_khau_khong_lo_tai_khoan_nao_ton_tai()
    {
        var (_, unverified) = await WithEmail(verified: false);
        var plain = await api.RegisterAsync();
        var visitor = api.Anonymous();
        foreach (var account in new[] { "khong-co-ai", "ma@khong.co", unverified, plain.Username, "", "'; --" })
            Assert.Equal(HttpStatusCode.NoContent, await visitor.Status(HttpMethod.Post, $"{A}/password/forgot", new { account }));
        Assert.DoesNotContain(api.Mail.To(unverified), m => m.Text.Contains("reset-password"));
    }

    [DbFact]
    public async Task Link_dat_lai_het_han_sai_loai_hoac_da_doi_mat_khau_thi_khong_dung_duoc()
    {
        var (user, email) = await WithEmail();
        var visitor = api.Anonymous();
        async Task<string> Ask()
        {
            await Age(email);
            await visitor.Ok(HttpMethod.Post, $"{A}/password/forgot", new { account = email });
            return api.Mail.Token(email, "reset-password");
        }
        Task<HttpStatusCode> Use(string token) => visitor.Status(HttpMethod.Post, $"{A}/password/reset", new { token, password = NewPassword });

        var expired = await Ask();
        await api.Sql($"UPDATE email_tokens SET expires_at = now() - interval '1 second' WHERE email = '{email}'");
        Assert.Equal(HttpStatusCode.BadRequest, await Use(expired));

        var replaced = await Ask();
        var latest = await Ask();
        Assert.Equal(HttpStatusCode.BadRequest, await Use(replaced));
        Assert.Equal(HttpStatusCode.BadRequest, await visitor.Status(HttpMethod.Post, $"{A}/email/verify", new { token = latest }));
        await user.Ok(HttpMethod.Put, $"{A}/password", new { current = Client.Password, next = "mat-khau-khac-789" });
        Assert.Equal(HttpStatusCode.BadRequest, await Use(latest));
        // Mã thật không nằm trong database
        Assert.Equal(0L, await api.Sql($"SELECT count(*) FROM email_tokens WHERE token_hash = '{latest}'"));
    }

    [DbFact]
    public async Task Sai_mat_khau_bang_ten_va_bang_email_dem_chung()
    {
        var (user, email) = await WithEmail();
        var thief = api.Anonymous();
        var last = HttpStatusCode.OK;
        for (var i = 0; i < 12 && last != HttpStatusCode.TooManyRequests; i++) last = await thief.Status(HttpMethod.Post, $"{A}/login", Login(i % 2 == 0 ? email : user.Username, "sai-mat-khau"));
        Assert.Equal(HttpStatusCode.TooManyRequests, last);
        Assert.Equal(HttpStatusCode.TooManyRequests, await api.Anonymous().Status(HttpMethod.Post, $"{A}/login", Login(user.Username)));
    }

    [DbFact]
    public async Task Dang_xuat_thiet_bi_khac_giu_lai_thiet_bi_nay()
    {
        var user = await api.RegisterAsync();
        var phone = api.Anonymous();
        await phone.Ok(HttpMethod.Post, $"{A}/login", Login(user.Username));
        await user.Ok(HttpMethod.Post, $"{A}/logout-others");
        Assert.NotNull((await user.Get($"{A}/me"))["user"]);
        Assert.Null((await phone.Get($"{A}/me"))["user"]);
    }

    [DbFact]
    public async Task Chua_bat_email_thi_app_van_dung_duoc()
    {
        api.Mail.Enabled = false;
        try
        {
            var user = await api.RegisterAsync();
            Assert.False((bool)(await user.Get($"{A}/me"))["canEmail"]!);
            await user.Ok(HttpMethod.Put, $"{A}/email", new { email = Address("off"), password = Client.Password });
            Assert.Equal(HttpStatusCode.ServiceUnavailable, await user.Status(HttpMethod.Post, $"{A}/email/resend"));
            Assert.Equal(HttpStatusCode.ServiceUnavailable, await user.Status(HttpMethod.Post, $"{A}/password/forgot", new { account = "x" }));
        }
        finally { api.Mail.Enabled = true; }
    }

    [DbFact]
    public async Task Ho_so_luu_loi_gioi_thieu_va_giu_nguyen_khi_khong_gui()
    {
        var user = await api.RegisterAsync();
        await user.Ok(HttpMethod.Put, $"{A}/profile", new { displayName = "Tên mới", bio = "  Học  mỗi\nngày " });
        var me = await user.Ok(HttpMethod.Put, $"{A}/profile", new { displayName = "Tên khác" });
        Assert.Equal(("Tên khác", "Học mỗi ngày"), ((string)me!["displayName"]!, (string)me["bio"]!));
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Put, $"{A}/profile", new { displayName = "A", bio = new string('x', 161) }));
    }

    internal static async Task<HttpResponseMessage> Upload(Client user, byte[] data, string type = "image/png")
    {
        var file = new ByteArrayContent(data);
        file.Headers.ContentType = new MediaTypeHeaderValue(type);
        return await user.Http.PutAsync($"{A}/avatar", new MultipartFormDataContent { { file, "file", "anh.png" } });
    }

    [DbFact]
    public async Task Anh_dai_dien_tai_len_xem_duoc_roi_go()
    {
        var user = await api.RegisterAsync();
        var id = (int)(await Me(user))["id"]!;
        Assert.Equal(HttpStatusCode.OK, (await Upload(user, Png, "text/html")).StatusCode);
        var version = (int)(await Me(user))["avatar"]!;
        Assert.True(version > 0);

        var other = await api.RegisterAsync();
        var image = await other.Send(HttpMethod.Get, $"/api/users/{id}/avatar?v={version}");
        Assert.Equal("image/png", image.Content.Headers.ContentType!.MediaType);   // theo nội dung, không theo người gửi khai
        Assert.Equal("nosniff", image.Headers.GetValues("X-Content-Type-Options").Single());
        Assert.True(image.Headers.CacheControl!.Private);
        Assert.Equal(Png, await image.Content.ReadAsByteArrayAsync());
        Assert.Equal(HttpStatusCode.Unauthorized, await api.Anonymous().Status(HttpMethod.Get, $"/api/users/{id}/avatar"));

        await Upload(user, Png);
        Assert.True((int)(await Me(user))["avatar"]! > version);
        await user.Ok(HttpMethod.Delete, $"{A}/avatar");
        Assert.Equal(0, (int)(await Me(user))["avatar"]!);
        Assert.Equal(HttpStatusCode.NotFound, await other.Status(HttpMethod.Get, $"/api/users/{id}/avatar"));
    }

    [DbFact]
    public async Task Anh_gia_qua_lon_hoac_qua_rong_bi_tu_choi()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload(user, "<svg onload=alert(1)>"u8.ToArray())).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload(user, [])).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload(user, [.. Png, .. new byte[1024 * 1024]])).StatusCode);
        var wide = (byte[])Png.Clone();
        wide[18] = 0x20;   // chiều rộng 8193
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload(user, wide)).StatusCode);
        Assert.Equal(0, (int)(await Me(user))["avatar"]!);
    }

    [DbFact]
    public async Task Xoa_tai_khoan_xoa_ca_anh_link_va_diem()
    {
        var (user, _) = await WithEmail();
        var id = (int)(await Me(user))["id"]!;
        await Upload(user, Png);
        await user.FinishDay(1);
        await user.TakeQuiz("week-1", 10);
        await user.Ok(HttpMethod.Delete, $"{A}/account", new { password = Client.Password });
        foreach (var table in new[] { "email_tokens", "user_avatars", "test_points" })
            Assert.Equal(0L, await api.Sql($"SELECT count(*) FROM {table} WHERE user_id = {id}"));
    }
}
