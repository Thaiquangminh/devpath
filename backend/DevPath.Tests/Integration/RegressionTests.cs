using System.IO.Compression;
using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using DevPath.Tests.Support;

namespace DevPath.Tests.Integration;

/// <summary>Các lỗi đã từng gặp và đã sửa: mỗi test giữ cho một lỗi không quay lại.</summary>
[Collection(ApiCollection.Name)]
public class RegressionTests(ApiFixture api)
{
    private const string T = "/api/topics/demo";

    private static JsonObject Backup(params JsonNode?[] attempts) => new()
    {
        ["app"] = "devpath", ["version"] = 1, ["exportedAt"] = DateTime.UtcNow,
        ["progress"] = new JsonArray(), ["activity"] = new JsonArray(), ["attempts"] = new JsonArray(attempts),
    };

    private static JsonObject Attempt(int no, int score, int total) => new()
    {
        ["topicId"] = "demo", ["quizId"] = "week-1", ["attemptNo"] = no, ["score"] = score, ["total"] = total,
        ["passed"] = false, ["answers"] = new JsonObject(), ["createdAt"] = DateTime.UtcNow,
    };

    [DbFact]
    public async Task Sao_luu_phai_gom_lich_on_cau_hoi()
    {
        var user = await api.RegisterAsync();
        await user.TakeQuiz("week-1", 10);
        var id = (string)(await user.Get($"{T}/review"))[0]!["id"]!;
        await user.Ok(HttpMethod.Post, $"{T}/review/{id}", new { correct = true, today = Client.Today });
        var backup = await user.Get("/api/backup");
        await user.Ok(HttpMethod.Delete, $"{T}/progress");
        await user.Ok(HttpMethod.Post, "/api/backup", backup);
        var question = (await user.Get($"{T}/review")).AsArray().Single(q => (string)q!["id"]! == id);
        Assert.NotNull(question!["box"]);
    }

    [DbFact]
    public async Task Khoi_phuc_lan_thi_0_cau_khong_duoc_lam_hong_trang_lo_trinh()
    {
        var user = await api.RegisterAsync();
        await user.Status(HttpMethod.Post, "/api/backup", Backup(Attempt(1, 0, 0)));
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Get, T));
    }

    [DbFact]
    public async Task Khoi_phuc_file_co_phan_tu_null_phai_tra_400()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Post, "/api/backup", Backup((JsonNode?)null)));
    }

    [DbFact]
    public async Task Khoi_phuc_so_lan_thi_bi_nhay_van_phai_nop_duoc_bai_moi()
    {
        var user = await api.RegisterAsync();
        await user.Status(HttpMethod.Post, "/api/backup", Backup(Attempt(2, 1, 10)));
        await user.TakeQuiz("week-1", 5);
    }

    [DbFact]
    public async Task Ai_tra_loi_dai_khong_phai_json_van_noi_tiep_duoc()
    {
        var user = await api.RegisterAsync();
        api.Ai.Reply = new string('a', 700);
        var reply = (string)(await user.Ok(HttpMethod.Post, "/api/english/chat", new { scenario = "free", history = Array.Empty<object>() }))!["reply"]!;
        await user.Ok(HttpMethod.Post, "/api/english/chat", new { scenario = "free", history = new[] { new { role = "ai", text = reply }, new { role = "user", text = "Hello" } } });
    }

    [DbFact]
    public async Task Tong_ket_buoi_noi_chiu_duoc_diem_dang_chuoi()
    {
        var user = await api.RegisterAsync();
        api.Ai.Reply = """{"fluency":"7","grammar":6,"vocabulary":7,"summary":"ok"}""";
        await user.Ok(HttpMethod.Post, "/api/english/chat/report", new { scenario = "free", history = new[] { new { role = "user", text = "Hi" }, new { role = "user", text = "Bye" } } });
    }

    [DbFact]
    public async Task Tick_di_tick_lai_khong_duoc_tang_diem_xep_hang()
    {
        var user = await api.RegisterAsync();
        for (var i = 0; i < 5; i++)
            foreach (var on in new[] { true, false })
                await user.Ok(HttpMethod.Put, $"{T}/days/1/progress", new { theory = on });
        var me = (await user.Get("/api/leaderboard?offset=0")).AsArray().Single(e => (bool)e!["isMe"]!);
        Assert.InRange((int)me!["week"]!, 0, 1);
    }

    [DbFact]
    public async Task Ky_tu_null_trong_ghi_chu_khong_duoc_gay_500()
    {
        var user = await api.RegisterAsync();
        Assert.NotEqual(HttpStatusCode.InternalServerError, await user.Status(HttpMethod.Put, $"{T}/days/1/progress", new { note = "a\0b" }));
    }

    [DbFact]
    public async Task Zip_co_duong_dan_trung_phai_tra_400()
    {
        using var buffer = new MemoryStream();
        using (var zip = new ZipArchive(buffer, ZipArchiveMode.Create, true))
            foreach (var path in new[] { "x/topic.md", "x/week-01/week.md", "week-01/week.md" })
            {
                using var w = new StreamWriter(zip.CreateEntry(path).Open(), Encoding.UTF8);
                w.Write("---\ntitle: X\nweek: 1\n---\n");
            }
        var form = new MultipartFormDataContent { { new ByteArrayContent(buffer.ToArray()), "files", "x.zip" } };
        Assert.Equal(HttpStatusCode.BadRequest, (await api.Admin.Http.PostAsync("/api/library/upload", form)).StatusCode);
    }

    [DbFact]
    public async Task Nguoi_thuong_khong_tai_duoc_dap_an_cua_tuan_dang_khoa()
    {
        var user = await api.RegisterAsync();
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, "/api/library/demo/download"));
    }

    [DbFact]
    public async Task Ky_tu_null_o_moi_cho_nhap_chu_deu_khong_gay_500()
    {
        var user = await api.RegisterAsync();
        var bad = "a\0b";
        foreach (var (url, body) in new (string, object)[]
                 {
                     ($"{T}/days/1/comments", new { body = bad }),
                     ($"{T}/days/1/highlights", new { quote = bad, occurrence = 0, color = "yellow" }),
                     ("/api/cards", new { topicId = "demo", day = 1, front = bad, back = bad, today = Client.Today }),
                     ("/api/english/vocab", new { word = bad, pos = bad, meaning = bad, example = bad, source = "manual", today = Client.Today }),
                     ("/api/english/grammar/g1/answers", new { answers = new Dictionary<string, string> { ["e1"] = bad } }),
                     ("/api/auth/login", new { username = bad, password = bad }),
                 })
            Assert.True((int)await user.Status(HttpMethod.Post, url, body) < 500, url);
        Assert.Equal("ab", (string)(await user.Get($"{T}/days/1/comments")).AsArray().Last()!["body"]!);
    }

    [DbFact]
    public async Task Nua_emoji_tra_400_khong_phai_500()
    {
        var user = await api.RegisterAsync();
        var content = new StringContent("""{"note":"a\ud83d"}""", Encoding.UTF8, "application/json");
        Assert.Equal(HttpStatusCode.BadRequest, (await user.Http.PutAsync($"{T}/days/1/progress", content)).StatusCode);
    }

    [DbFact]
    public async Task Tu_dai_co_emoji_o_cho_cat_van_luu_duoc()
    {
        var user = await api.RegisterAsync();
        await user.Ok(HttpMethod.Post, "/api/english/vocab", new { word = "x", meaning = "m", example = new string('a', 299) + "😀", today = Client.Today });
    }

    [DbFact]
    public async Task Luot_noi_null_khong_gay_500()
    {
        var user = await api.RegisterAsync();
        api.Ai.Reply = """{"reply":"Hi"}""";
        Assert.Equal(HttpStatusCode.OK, await user.Status(HttpMethod.Post, "/api/english/chat", new { scenario = "free", history = new object?[] { null } }));
    }

    [DbFact]
    public async Task Nop_toeic_dong_thoi_cung_ma_chi_luu_mot_lan_va_khong_loi()
    {
        var user = await api.RegisterAsync();
        var body = new { mode = "part5", token = "token-dong-thoi", answers = new Dictionary<string, int> { ["101"] = 0 }, seconds = 5 };
        for (var round = 0; round < 5; round++)
        {
            var submit = body with { token = $"token-dong-thoi-{round}" };
            var codes = await Task.WhenAll(Enumerable.Range(0, 8).Select(_ => user.Status(HttpMethod.Post, "/api/english/toeic/t1/submit", submit)));
            Assert.All(codes, c => Assert.Equal(HttpStatusCode.OK, c));
        }
        Assert.Equal(5, (await user.Get("/api/english/toeic/history")).AsArray().Count);
    }
}
