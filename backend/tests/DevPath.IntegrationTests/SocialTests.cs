using System.Net;
using System.Net.WebSockets;
using System.Text;
using System.Text.Json.Nodes;
using DevPath.Tests.Support;
using Microsoft.AspNetCore.Hosting.Server;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;

namespace DevPath.IntegrationTests;

/// <summary>Theo dõi, chặn, nhắn tin và phần gửi ngay qua WebSocket.</summary>
[Collection(ApiCollection.Name)]
public class SocialTests(ApiFixture api)
{
    private static async Task<int> Id(Client c) => (int)(await c.Get("/api/auth/me"))["user"]!["id"]!;

    private async Task<(Client A, int AId, Client B, int BId)> Pair()
    {
        var a = await api.RegisterAsync();
        var b = await api.RegisterAsync();
        return (a, await Id(a), b, await Id(b));
    }

    private static Task<JsonNode?> Say(Client from, int to, string body) => from.Ok(HttpMethod.Post, $"/api/chats/{to}/messages", new { body });
    private static async Task<int> Unread(Client c) => (int)(await c.Get("/api/chats/unread"))["unread"]!;
    private static async Task<List<int>> Ids(Client c, string url) => (await c.Get(url)).AsArray().Select(p => (int)p!["id"]!).ToList();

    [DbFact]
    public async Task Theo_doi_mot_chieu_va_bo_theo_doi()
    {
        var (a, aId, b, bId) = await Pair();
        var person = await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");
        Assert.True((bool)person!["following"]!);
        Assert.False((bool)person["followsMe"]!);
        await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");   // bấm hai lần không lỗi, không tính hai
        var seen = await b.Get($"/api/people/{aId}");
        Assert.True((bool)seen["followsMe"]!);
        Assert.False((bool)seen["following"]!);
        Assert.Equal(1, (int)(await a.Get($"/api/people/{bId}"))["followers"]!);
        Assert.Equal([bId], await Ids(a, "/api/people/following"));
        Assert.Equal([aId], await Ids(b, "/api/people/followers"));
        await a.Ok(HttpMethod.Delete, $"/api/people/{bId}/follow");
        Assert.Empty(await Ids(a, "/api/people/following"));
        Assert.Equal(HttpStatusCode.BadRequest, await a.Status(HttpMethod.Put, $"/api/people/{aId}/follow"));
        Assert.Equal(HttpStatusCode.NotFound, await a.Status(HttpMethod.Put, "/api/people/99999999/follow"));
    }

    [DbFact]
    public async Task Tim_nguoi_khong_can_dau_va_khong_lo_ten_dang_nhap()
    {
        var (a, _, b, bId) = await Pair();
        await b.Ok(HttpMethod.Put, "/api/auth/profile", new { displayName = "Đặng Thị Bưởi" });
        Assert.Contains(bId, await Ids(a, "/api/people?q=dang%20thi%20buoi"));
        Assert.Contains(bId, await Ids(a, "/api/people?q=B%C6%B0%E1%BB%9Fi"));
        Assert.Equal([bId], await Ids(a, $"/api/people?q={b.Username}"));
        Assert.DoesNotContain(bId, await Ids(a, "/api/people?q=%25"));   // % là chữ thường, không phải ký tự đại diện
        var text = (await a.Get($"/api/people/{bId}")).ToJsonString();
        Assert.DoesNotContain(b.Username, text);
        Assert.DoesNotContain("email", text, StringComparison.OrdinalIgnoreCase);
    }

    [DbFact]
    public async Task Nhan_tin_dem_chua_doc_va_danh_dau_da_doc()
    {
        var (a, aId, b, bId) = await Pair();
        await Say(a, bId, "  chào  ");
        var second = await Say(a, bId, "khỏe không?");
        Assert.Equal(2, await Unread(b));
        Assert.Equal(0, await Unread(a));
        var chat = Assert.Single((await b.Get("/api/chats")).AsArray())!;
        Assert.Equal(aId, (int)chat["peerId"]!);
        Assert.Equal(2, (int)chat["unread"]!);
        Assert.Equal("khỏe không?", (string)chat["last"]!["body"]!);

        // Người gửi không tự đánh dấu hộ người nhận được
        await a.Ok(HttpMethod.Put, $"/api/chats/{bId}/read", new { upTo = (long)second!["id"]! });
        Assert.Equal(2, await Unread(b));
        await b.Ok(HttpMethod.Put, $"/api/chats/{aId}/read", new { upTo = (long)second["id"]! });
        Assert.Equal(0, await Unread(b));
        var list = (await a.Get($"/api/chats/{bId}/messages")).AsArray();
        Assert.Equal(["chào", "khỏe không?"], list.Select(m => (string)m!["body"]!));
        Assert.All(list, m => Assert.NotNull(m!["readAt"]));

        foreach (var bad in new[] { "", "   ", new string('a', 2001) })
            Assert.Equal(HttpStatusCode.BadRequest, await a.Status(HttpMethod.Post, $"/api/chats/{bId}/messages", new { body = bad }));
        Assert.Equal(HttpStatusCode.BadRequest, await a.Status(HttpMethod.Post, $"/api/chats/{aId}/messages", new { body = "x" }));
    }

    [DbFact]
    public async Task Nguoi_thu_ba_khong_doc_duoc_tin()
    {
        var (a, aId, b, bId) = await Pair();
        await Say(a, bId, "bí mật");
        var c = await api.RegisterAsync();
        Assert.Empty((await c.Get($"/api/chats/{aId}/messages")).AsArray());
        Assert.Empty((await c.Get($"/api/chats/{bId}/messages")).AsArray());
        Assert.Empty((await c.Get("/api/chats")).AsArray());
    }

    [DbFact]
    public async Task Tai_tin_theo_trang()
    {
        var (a, aId, b, bId) = await Pair();
        await api.Sql($"INSERT INTO messages (sender_id, recipient_id, body) SELECT {aId}, {bId}, 'tin ' || n FROM generate_series(1, 120) n ORDER BY n");
        async Task<List<long>> Page(string query) => (await b.Get($"/api/chats/{aId}/messages{query}")).AsArray().Select(m => (long)m!["id"]!).ToList();
        var last = await Page("");
        var middle = await Page($"?before={last[0]}");
        var first = await Page($"?before={middle[0]}");
        Assert.Equal([50, 50, 20], new[] { last.Count, middle.Count, first.Count });
        var all = first.Concat(middle).Concat(last).ToList();
        Assert.Equal(all.Order(), all);
        Assert.Equal(all.Skip(20).Take(50), await Page($"?after={first[^1]}"));
    }

    [DbFact]
    public async Task Chan_thi_khong_nhan_theo_doi_hay_tim_thay_nhau()
    {
        var (a, aId, b, bId) = await Pair();
        await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");
        await b.Ok(HttpMethod.Put, $"/api/people/{aId}/follow");
        await Say(a, bId, "làm phiền");
        await b.Ok(HttpMethod.Put, $"/api/people/{aId}/block");

        Assert.Equal(0, await Unread(b));
        Assert.Empty(await Ids(a, "/api/people/following"));
        Assert.Empty(await Ids(b, "/api/people/following"));
        foreach (var (who, other) in new[] { (a, bId), (b, aId) })
        {
            Assert.Equal(HttpStatusCode.Forbidden, await who.Status(HttpMethod.Post, $"/api/chats/{other}/messages", new { body = "x" }));
            Assert.Equal(HttpStatusCode.Forbidden, await who.Status(HttpMethod.Put, $"/api/people/{other}/follow"));
        }
        Assert.Empty(await Ids(a, $"/api/people?q={b.Username}"));
        Assert.Equal([aId], await Ids(b, "/api/people/blocked"));

        await b.Ok(HttpMethod.Delete, $"/api/people/{aId}/block");
        await Say(a, bId, "xin lỗi");
        Assert.Equal(1, await Unread(b));
    }

    [DbFact]
    public async Task Xoa_tai_khoan_thi_xoa_ca_tin_va_theo_doi()
    {
        var (a, aId, b, bId) = await Pair();
        await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");
        await Say(a, bId, "tạm biệt");
        await a.Ok(HttpMethod.Delete, "/api/auth/account", new { password = Client.Password });
        Assert.Empty((await b.Get("/api/chats")).AsArray());
        Assert.Equal(0, await Unread(b));
        Assert.Equal(0L, await api.Sql($"SELECT (SELECT count(*) FROM follows WHERE follower_id = {aId}) + (SELECT count(*) FROM messages WHERE sender_id = {aId})"));
    }

    [DbFact]
    public async Task Tin_theo_doi_dang_go_va_da_doc_toi_ngay()
    {
        var (a, aId, b, bId) = await Pair();
        using var live = await Listen(b);
        await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");
        Assert.Equal(aId, (int)(await Next(live, "follow"))["id"]!);
        await a.Ok(HttpMethod.Post, $"/api/chats/{bId}/typing");
        Assert.Equal(aId, (int)(await Next(live, "typing"))["id"]!);

        using var mine = await Listen(a);   // cửa sổ khác của người gửi cũng nhận được
        var sent = await Say(a, bId, "chào ngay");
        foreach (var socket in new[] { live, mine })
        {
            var got = await Next(socket, "message");
            Assert.Equal((long)sent!["id"]!, (long)got["message"]!["id"]!);
            Assert.Equal("chào ngay", (string)got["message"]!["body"]!);
            Assert.Equal(a.Username, (string)got["name"]!);
        }
        await b.Ok(HttpMethod.Put, $"/api/chats/{aId}/read", new { upTo = (long)sent!["id"]! });
        Assert.Equal(bId, (int)(await Next(mine, "read"))["by"]!);
    }

    [DbFact]
    public async Task Biet_ai_dang_co_mat_nhung_nguoi_bi_chan_thi_khong()
    {
        var (a, aId, b, bId) = await Pair();
        await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");
        using var watching = await Listen(a);
        using (await Listen(b))
        {
            var on = await Next(watching, "presence");
            Assert.Equal((bId, true), ((int)on["id"]!, (bool)on["online"]!));
            Assert.True((bool)(await a.Get($"/api/people/{bId}"))["online"]!);
            await b.Ok(HttpMethod.Put, $"/api/people/{aId}/block");
            Assert.False((bool)(await a.Get($"/api/people/{bId}"))["online"]!);
            await b.Ok(HttpMethod.Delete, $"/api/people/{aId}/block");
            await a.Ok(HttpMethod.Put, $"/api/people/{bId}/follow");
        }
        Assert.False((bool)(await Next(watching, "presence"))["online"]!);   // đóng ngang (rớt mạng) cũng phải biết
    }

    [DbFact]
    public async Task Ket_noi_tu_trang_khac_hoac_chua_dang_nhap_bi_tu_choi()
    {
        var a = await api.RegisterAsync();
        await Assert.ThrowsAsync<InvalidOperationException>(() => Listen(a, origin: "https://trang-xau.example"));
        using var same = await Listen(a, origin: "http://localhost");
        Assert.Equal(WebSocketState.Open, same.State);
        await Assert.ThrowsAsync<InvalidOperationException>(() => ((TestServer)api.Service<IServer>()).CreateWebSocketClient().ConnectAsync(new Uri("ws://localhost/api/live"), default));
        Assert.Equal(HttpStatusCode.BadRequest, await a.Status(HttpMethod.Get, "/api/live"));
    }

    [DbFact]
    public async Task Doi_mat_khau_thi_ket_noi_cu_bi_ngat()
    {
        using var server = api.WithSettings(("Live:PingSeconds", "0.2"));
        var a = await api.RegisterAsync();
        using var live = await Listen(a, server: server);
        await Next(live, "ping");
        await a.Ok(HttpMethod.Put, "/api/auth/password", new { current = Client.Password, next = "mat-khau-moi" });
        using var limit = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var buffer = new byte[4096];
        WebSocketReceiveResult r;
        do r = await live.ReceiveAsync(buffer, limit.Token); while (r.MessageType != WebSocketMessageType.Close);
    }

    /// <summary>Đăng nhập lần nữa để lấy cookie (HttpClient giấu cookie của nó), rồi mở WebSocket.</summary>
    private async Task<WebSocket> Listen(Client who, string? origin = null, WebApplicationFactory<Program>? server = null)
    {
        var login = await api.Anonymous().Send(HttpMethod.Post, "/api/auth/login", new { username = who.Username, password = Client.Password, remember = false });
        login.EnsureSuccessStatusCode();
        var cookie = login.Headers.GetValues("Set-Cookie").Single(c => c.StartsWith("devpath=")).Split(';')[0];
        var client = (server?.Server ?? (TestServer)api.Service<IServer>()).CreateWebSocketClient();
        client.ConfigureRequest = r =>
        {
            r.Headers.Cookie = cookie;
            if (origin is not null) r.Headers.Origin = origin;
        };
        return await client.ConnectAsync(new Uri("ws://localhost/api/live"), default);
    }

    /// <summary>Đợi tin loại <paramref name="type"/>, bỏ qua loại khác.</summary>
    private static async Task<JsonNode> Next(WebSocket socket, string type)
    {
        using var limit = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var buffer = new byte[16 * 1024];
        while (true)
        {
            var r = await socket.ReceiveAsync(buffer, limit.Token);
            Assert.NotEqual(WebSocketMessageType.Close, r.MessageType);
            var e = JsonNode.Parse(Encoding.UTF8.GetString(buffer, 0, r.Count))!;
            if ((string)e["type"]! == type) return e["data"] ?? new JsonObject();
        }
    }
}
