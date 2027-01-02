using System.Net;
using System.Text.Json.Nodes;
using DevPath.Application.Quizzes;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

[Collection(ApiCollection.Name)]
public class BackupTests(ApiFixture api)
{
    private const string T = "/api/topics/demo";
    private static readonly string[] Lists = ["progress", "attempts", "activity", "cards", "highlights", "vocab", "englishLog", "englishTests", "toeic", "reviewCards", "mockAttempts", "englishMistakes", "ielts"];

    /// <summary>Người học có dữ liệu ở mọi bảng.</summary>
    private async Task<Client> Busy()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        await user.FinishDay(2);
        await user.Ok(HttpMethod.Put, $"{T}/days/1/progress", new { note = "ghi chú “😀”", bookmarked = true });
        await user.TakeQuiz("week-1", 16);
        var id = (string)(await user.Get($"{T}/review"))[0]!["id"]!;
        await user.Ok(HttpMethod.Post, $"{T}/review/{id}", new { correct = true, today = Client.Today });
        var mock = (await user.Ok(HttpMethod.Post, $"{T}/mock/start", new { weeks = new[] { 1 }, count = 10 }))!;
        await user.Ok(HttpMethod.Post, $"{T}/mock/submit", new { seed = (int)mock["seed"]!, weeks = new[] { 1 }, count = 10, answers = Client.Answers(mock, 9), seconds = 30, today = Client.Today });
        await user.Ok(HttpMethod.Post, "/api/cards", new { topicId = "demo", day = 1, front = "f", back = "b", today = Client.Today });
        await user.Ok(HttpMethod.Post, $"{T}/days/1/highlights", new { quote = "Lý", occurrence = 0, color = "green" });
        await user.Ok(HttpMethod.Post, $"{T}/days/1/comments", new { body = "chào" });
        await user.Ok(HttpMethod.Put, $"/api/people/{(await api.Admin.Get("/api/auth/me"))["user"]!["id"]}/block");
        await user.Ok(HttpMethod.Post, "/api/english/decks/d1/add", new { today = Client.Today });
        await user.Ok(HttpMethod.Post, "/api/english/passages/p1/answers", new { answers = new Dictionary<string, int> { ["q1"] = 1, ["q2"] = 0 } });
        var test = (await user.Ok(HttpMethod.Post, "/api/english/test/start"))!;
        await user.Ok(HttpMethod.Post, "/api/english/test/submit", new { seed = (int)test["seed"]!, seconds = 5 });
        await user.Ok(HttpMethod.Post, "/api/english/toeic/t1/submit", new { mode = "listening", token = "ma-lan-lam", answers = new Dictionary<string, int> { ["1"] = 1 }, seconds = 5 });
        await user.Ok(HttpMethod.Post, "/api/english/ielts/i1/submit", new { mode = "reading", token = "ielts-sao-luu-1", answers = new Dictionary<string, string> { ["1"] = "TRUE" }, seconds = 30, today = Client.Today });
        await user.Ok(HttpMethod.Put, "/api/auth/email", new { email = $"{user.Username}@example.com", password = Client.Password });
        await AccountTests.Upload(user, AccountTests.Png);
        return user;
    }

    private static string Print(JsonNode backup) => string.Join("\n", Lists.Select(l => $"{l}: {backup[l]!.ToJsonString()}"));

    [DbFact]
    public async Task Sao_luu_roi_khoi_phuc_sang_tai_khoan_khac_giu_nguyen_moi_bang()
    {
        var user = await Busy();
        var backup = await user.Get("/api/backup");
        Assert.All(Lists, l => Assert.True(backup[l]!.AsArray().Count > 0, $"Bản sao lưu thiếu {l}"));

        var other = await api.RegisterAsync();
        var rows = (int)(await other.Ok(HttpMethod.Post, "/api/backup", backup))!["rows"]!;
        Assert.Equal(Lists.Sum(l => backup[l]!.AsArray().Count), rows);
        Assert.Equal(Print(backup), Print(await other.Get("/api/backup")));
        Assert.Equal((await user.Get("/api/mistakes")).ToJsonString(), (await other.Get("/api/mistakes")).ToJsonString());
        Assert.Equal((await user.Get(T)).ToJsonString(), (await other.Get(T)).ToJsonString());

        // Khôi phục lần hai vẫn ra đúng như vậy, không nhân đôi
        await other.Ok(HttpMethod.Post, "/api/backup", backup);
        Assert.Equal(Print(backup), Print(await other.Get("/api/backup")));
    }

    [DbFact]
    public async Task File_cu_thieu_truong_thi_giu_nguyen_du_lieu_do()
    {
        var user = await Busy();
        var full = await user.Get("/api/backup");
        var old = full.DeepClone().AsObject();
        foreach (var l in Lists.Skip(3)) old.Remove(l);
        foreach (var a in old["attempts"]!.AsArray()) a!.AsObject().Remove("wrong");
        await user.Ok(HttpMethod.Post, "/api/backup", old);
        // Kể cả câu sai: server chấm lại từ đáp án đã lưu
        var after = await user.Get("/api/backup");
        foreach (var l in Lists.Where(l => l != "attempts")) Assert.Equal(full[l]!.ToJsonString(), after[l]!.ToJsonString());
        static IEnumerable<string> Wrong(JsonNode b) => b["attempts"]![0]!["wrong"]!.AsArray().Select(x => (string)x!).Order();
        Assert.Equal(Wrong(full), Wrong(after));
        Assert.Equal(4, Wrong(after).Count());
    }

    [DbFact]
    public async Task File_hong_tra_400_va_khong_dung_toi_du_lieu_dang_co()
    {
        var user = await Busy();
        var good = await user.Get("/api/backup");
        var before = Print(good);
        var cases = new List<(string Name, Action<JsonObject> Break)>
        {
            ("sai app", b => b["app"] = "khac"),
            ("sai version", b => b["version"] = 2),
            ("thiếu progress", b => b.Remove("progress")),
            ("điểm lớn hơn tổng", b => b["attempts"]![0]!["score"] = 99),
            ("tổng bằng 0", b => { b["attempts"]![0]!["score"] = 0; b["attempts"]![0]!["total"] = 0; }),
            ("lần thi 0", b => b["attempts"]![0]!["attemptNo"] = 0),
            ("câu sai null", b => b["attempts"]![0]!["wrong"] = new JsonArray((JsonNode?)null)),
            ("loại nhật ký lạ", b => b["activity"]![0]!["kind"] = "hack"),
            ("màu lạ", b => b["highlights"]![0]!["color"] = "javascript"),
            ("hộp 99", b => b["reviewCards"]![0]!["box"] = 99),
            ("hộp thẻ âm", b => b["cards"]![0]!["box"] = -1),
            ("mã chủ đề quá dài", b => b["progress"]![0]!["topicId"] = new string('a', 5000)),
            ("ghi chú quá dài", b => b["progress"]![0]!["note"] = new string('a', 5001)),
            ("byWeek null", b => b["mockAttempts"]![0]!["byWeek"] = null),
            ("mã toeic ngắn", b => b["toeic"]![0]!["token"] = "x"),
            ("tiến độ trùng", b => b["progress"]!.AsArray().Add(b["progress"]![0]!.DeepClone())),
            ("lần thi trùng", b => b["attempts"]!.AsArray().Add(b["attempts"]![0]!.DeepClone())),
            ("toeic trùng", b => b["toeic"]!.AsArray().Add(b["toeic"]![0]!.DeepClone())),
        };
        foreach (var l in Lists) cases.Add(($"{l} có phần tử null", b => b[l]!.AsArray().Add(null)));
        foreach (var (name, change) in cases)
        {
            var bad = good.DeepClone().AsObject();
            change(bad);
            Assert.True(await user.Status(HttpMethod.Post, "/api/backup", bad) == HttpStatusCode.BadRequest, name);
        }
        Assert.Equal(before, Print(await user.Get("/api/backup")));
    }

    [DbFact]
    public async Task Xoa_tai_khoan_khong_de_sot_du_lieu_o_bang_nao()
    {
        var user = await Busy();
        var id = (int)(await user.Get("/api/auth/me"))["user"]!["id"]!;
        var tables = ((string)(await api.Sql("SELECT string_agg(table_name, ',') FROM information_schema.columns WHERE table_schema = 'public' AND column_name = 'user_id'"))!).Split(',');
        Assert.True(tables.Length >= 11);
        foreach (var t in tables) Assert.True((long)(await api.Sql($"SELECT count(*) FROM {t} WHERE user_id = {id}"))! > 0, $"Busy() chưa tạo dữ liệu ở {t}");
        await user.Ok(HttpMethod.Delete, "/api/auth/account", new { password = Client.Password });
        foreach (var t in tables) Assert.True((long)(await api.Sql($"SELECT count(*) FROM {t} WHERE user_id = {id}"))! == 0, $"Còn sót dữ liệu ở {t}");
    }

    [DbFact]
    public async Task Hoc_lai_tu_dau_chi_xoa_dung_chu_de_va_giu_the_va_tieng_anh()
    {
        var user = await Busy();
        await user.Ok(HttpMethod.Delete, $"{T}/progress");
        var after = await user.Get("/api/backup");
        foreach (var l in new[] { "progress", "attempts", "activity", "highlights", "reviewCards", "mockAttempts" }) Assert.Empty(after[l]!.AsArray());
        foreach (var l in new[] { "cards", "vocab", "englishLog", "englishTests", "toeic", "ielts" }) Assert.NotEmpty(after[l]!.AsArray());
    }

    /// <summary>Database của bản cũ: mã câu theo vị trí, chưa có cột wrong và last_correct.</summary>
    [DbFact]
    public async Task Nang_cap_du_lieu_ban_cu()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        await user.FinishDay(2);
        await user.TakeQuiz("week-1", 14);
        var id = (int)(await user.Get("/api/auth/me"))["user"]!["id"]!;
        var ids = (await user.Get($"{T}/review")).AsArray().Select(q => (string)q!["id"]!).ToList();   // đúng thứ tự trong file
        var before = (await user.Get("/api/mistakes")).ToJsonString();

        // Đổi ngược về dạng cũ
        for (var i = 0; i < ids.Count; i++)
            await api.Sql($"UPDATE quiz_attempts SET answers = replace(answers::text, '\"{ids[i]}\"', '\"w1-{i + 1}\"')::jsonb, wrong = NULL WHERE user_id = {id}");
        await api.Sql($"INSERT INTO review_cards (user_id, topic_id, question_id, box, due) VALUES ({id}, 'demo', 'w1-1', 2, now()), ({id}, 'demo', 'w1-2', 1, now()), ({id}, 'demo', '{ids[1]}', 4, now())");
        Assert.Empty((await user.Get("/api/mistakes")).AsArray());

        var upgrade = api.Service<QuestionIdUpgrade>();
        await upgrade.RunAsync();
        await upgrade.RunAsync();   // chạy lại vẫn an toàn
        Assert.Equal(0L, await api.Sql($"SELECT count(*) FROM quiz_attempts WHERE user_id = {id} AND wrong IS NULL"));
        Assert.Equal($"{ids[0]}:2,{ids[1]}:4".Split(',').Order(),
            ((string)(await api.Sql($"SELECT string_agg(question_id || ':' || box, ',') FROM review_cards WHERE user_id = {id}"))!).Split(',').Order());
        await api.Sql($"DELETE FROM review_cards WHERE user_id = {id}");
        Assert.Equal(before, (await user.Get("/api/mistakes")).ToJsonString());
    }
}
