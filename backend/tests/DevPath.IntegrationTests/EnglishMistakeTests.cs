using System.Net;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

[Collection(ApiCollection.Name)]
public class EnglishMistakeTests(ApiFixture api)
{
    private const string E = "/api/english";
    private static readonly string List = $"{E}/mistakes?today={Client.Today}";
    private static readonly string Summary = $"{E}/summary?today={Client.Today}&offset=0";

    private static async Task<List<string>> Refs(Client user) =>
        (await user.Get(List))["items"]!.AsArray().Select(i => $"{i!["source"]}/{i["ref"]}").Order().ToList();

    [DbFact]
    public async Task Cau_sai_vao_lich_on_con_cau_bo_trong_thi_khong()
    {
        var user = await api.RegisterAsync();
        await user.Ok(HttpMethod.Post, $"{E}/grammar/g1/answers", new { answers = new Dictionary<string, string> { ["e1"] = "0", ["e2"] = " " }, today = Client.Today });
        await user.Ok(HttpMethod.Post, $"{E}/passages/p1/answers", new { answers = new Dictionary<string, int> { ["q1"] = 1, ["q2"] = 0 }, today = Client.Today });
        var toeic = new { mode = "listening", token = "ma-lan-lam", answers = new Dictionary<string, int> { ["1"] = 1, ["2"] = 3 }, seconds = 5, today = Client.Today };
        await user.Ok(HttpMethod.Post, $"{E}/toeic/t1/submit", toeic);
        await user.Ok(HttpMethod.Post, $"{E}/toeic/t1/submit", toeic);   // nộp lại cùng mã: không đếm thêm
        Assert.Equal(["grammar/g1:e1", "passage/p1:q2", "toeic/t1:2"], await Refs(user));

        var items = (await user.Get(List))["items"]!.AsArray();
        Assert.All(items, i => Assert.Equal(1, (int)i!["wrongCount"]!));
        var t = items.Single(i => (string)i!["source"]! == "toeic")!["toeic"]!;
        Assert.Equal(2, (int)t["questions"]!.AsArray().Single()!["num"]!);   // chỉ kèm đúng câu sai
        Assert.Equal("Hello.", (string)t["lines"]![0]!["t"]!);
        Assert.Equal(3, (int)(await user.Get(Summary))["mistakesDue"]!);
    }

    [DbFact]
    public async Task On_dung_thi_doi_lich_on_sai_thi_van_den_han()
    {
        var user = await api.RegisterAsync();
        await user.Ok(HttpMethod.Post, $"{E}/grammar/g1/answers", new { answers = new Dictionary<string, string> { ["e1"] = "0", ["e2"] = "has been" } });   // trang cũ chưa gửi today
        var gap = (await user.Get(List))["items"]!.AsArray().Single(i => (string)i!["type"]! == "gap")!;
        Assert.Equal("have been", (string)gap["answers"]![0]!);

        object Review(string reference, bool correct, string? today = null) => new { source = "grammar", @ref = reference, correct, today = today ?? Client.Today };
        Assert.Equal(1, (int)(await user.Ok(HttpMethod.Post, $"{E}/mistakes/review", Review("g1:e1", true)))!["box"]!);   // đang ở hộp 0
        await user.Ok(HttpMethod.Post, $"{E}/mistakes/review", Review("g1:e2", false));
        var after = await user.Get(List);
        Assert.Equal((1, 2), ((int)after["due"]!, (int)after["total"]!));
        Assert.Equal("g1:e2", (string)after["items"]![0]!["ref"]!);   // đến hạn xếp trước
        Assert.Equal(2, (int)after["items"]![0]!["wrongCount"]!);
        Assert.Equal(3, (int)(await user.Get(Summary))["todayActions"]!);   // 1 bài ngữ pháp + 2 lượt ôn

        // Làm sai lại trong bài thì quay về đến hạn hôm nay
        await user.Ok(HttpMethod.Post, $"{E}/grammar/g1/answers", new { answers = new Dictionary<string, string> { ["e1"] = "0" }, today = Client.Today });
        Assert.Equal(2, (int)(await user.Get(List))["due"]!);

        var other = await api.RegisterAsync();
        Assert.Empty(await Refs(other));
        Assert.Equal(HttpStatusCode.NotFound, await other.Status(HttpMethod.Post, $"{E}/mistakes/review", Review("g1:e1", true)));
        Assert.Equal(HttpStatusCode.NotFound, await user.Status(HttpMethod.Post, $"{E}/mistakes/review", new { correct = true, today = Client.Today }));
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Post, $"{E}/mistakes/review", Review("g1:e1", true, "2020-01-01")));
        Assert.Equal(HttpStatusCode.BadRequest, await user.Status(HttpMethod.Post, $"{E}/grammar/g1/answers", new { answers = new Dictionary<string, string>(), today = "2020-01-01" }));
    }

    [DbFact]
    public async Task Thi_thu_sai_tu_vung_vao_danh_sach_tu_cau_khac_vao_lich_on()
    {
        var user = await api.RegisterAsync();
        await user.Ok(HttpMethod.Post, $"{E}/decks/d1/add", new { today = Client.Today });
        var words = (await user.Get($"{E}/vocab?today={Client.Today}"))["words"]!.AsArray();
        foreach (var w in words) await user.Ok(HttpMethod.Post, $"{E}/vocab/{w!["id"]}/review", new { correct = true, today = Client.Today });

        var test = (await user.Ok(HttpMethod.Post, $"{E}/test/start"))!;
        var questions = test["parts"]!.AsArray().SelectMany(p => p!["questions"]!.AsArray().Select(q => (Kind: (string)p["kind"]!, Id: (string)q!["id"]!))).ToList();
        var result = (await user.Ok(HttpMethod.Post, $"{E}/test/submit",
            new { seed = (int)test["seed"]!, seconds = 5, today = Client.Today, answers = questions.ToDictionary(q => q.Id, _ => 0) }))!;
        var wrong = result["results"]!.AsArray().Where(r => (int)r!["chosen"]! != (int)r["correct"]!).Select(r => (string)r!["id"]!).ToHashSet();
        int Wrong(string kind) => questions.Count(q => q.Kind == kind && wrong.Contains(q.Id));

        // Mọi từ trước đó đã hẹn ngày mai, nên từ đến hạn hôm nay chính là các từ vừa sai
        Assert.Equal(Wrong("vocab"), (int)(await user.Get($"{E}/vocab?today={Client.Today}"))["due"]!);
        var items = (await user.Get(List))["items"]!.AsArray();
        Assert.Equal(Wrong("grammar") + Wrong("reading") + Wrong("listening"), items.Count);
        foreach (var i in items.Where(i => (string)i!["source"]! == "listening"))
        {
            var answer = (string)i!["answers"]![0]!;
            Assert.Equal((string)i["audio"]!, ((string)i["text"]!).Split(": ", 2)[1].Replace("_____", answer));
        }
    }

    [DbFact]
    public async Task Noi_dung_bi_go_thi_cau_cu_khong_hien()
    {
        var user = await api.RegisterAsync();
        await api.Sql($"""
            INSERT INTO english_mistakes (user_id, source, ref, box, due)
            SELECT id, s, r, 0, now() FROM users, (VALUES ('grammar', 'g1:mat'), ('toeic', 't9:1'), ('listening', 's1:99:1'), ('listening', 's1:x:1'), ('la', 'a:b'), ('passage', 'p1')) AS v(s, r)
            WHERE username = '{user.Username}'
            """);
        Assert.Empty(await Refs(user));
        Assert.Equal(0, (int)(await user.Get(Summary))["mistakesDue"]!);
    }

    [DbFact]
    public async Task Tu_sai_khong_lam_danh_sach_vuot_3000()
    {
        var user = await api.RegisterAsync();
        await api.Sql($"INSERT INTO vocab_words (user_id, word, meaning, due) SELECT id, 'x' || n, 'm', now() FROM users, generate_series(1, 3000) n WHERE username = '{user.Username}'");
        var test = (await user.Ok(HttpMethod.Post, $"{E}/test/start"))!;
        await user.Ok(HttpMethod.Post, $"{E}/test/submit", new { seed = (int)test["seed"]!, seconds = 5, today = Client.Today, answers = Enumerable.Range(1, 8).ToDictionary(i => $"v{i}", _ => 0) });
        Assert.Equal(3000, (await user.Get($"{E}/vocab?today={Client.Today}"))["words"]!.AsArray().Count);
    }
}
