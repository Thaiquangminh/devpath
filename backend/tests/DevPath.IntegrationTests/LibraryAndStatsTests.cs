using System.IO.Compression;
using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using DevPath.Tests.Support;

namespace DevPath.IntegrationTests;

[Collection(ApiCollection.Name)]
public class LibraryAndStatsTests(ApiFixture api)
{
    private const string T = "/api/topics/demo";

    private Task<HttpResponseMessage> Upload(string name, byte[] body, string? topicId = null)
    {
        var form = new MultipartFormDataContent { { new ByteArrayContent(body), "files", name } };
        if (topicId is not null) form.Add(new StringContent(topicId), "topicId");
        return api.Admin.Http.PostAsync("/api/library/upload", form);
    }

    private static byte[] Zip(Dictionary<string, string> files, string folder)
    {
        using var buffer = new MemoryStream();
        using (var zip = new ZipArchive(buffer, ZipArchiveMode.Create, true))
            foreach (var (path, body) in files)
            {
                using var w = new StreamWriter(zip.CreateEntry($"{folder}/{path}").Open());
                w.Write(body);
            }
        return buffer.ToArray();
    }

    [DbFact]
    public async Task Upload_lai_bai_da_hoc_khong_lam_lech_cau_sai_va_lich_on()
    {
        var files = Sample.Files(weeks: 1);
        files["topic.md"] = files["topic.md"].Replace("Chủ đề mẫu", "Chủ đề upload");
        Assert.Equal(HttpStatusCode.OK, (await Upload("x.zip", Zip(files, "chu-de-upload"))).StatusCode);
        var user = await api.RegisterAsync();
        const string t = "/api/topics/chu-de-upload";
        var quiz = await user.Get($"{t}/quizzes/week-1");
        await user.Ok(HttpMethod.Post, $"{t}/quizzes/week-1", new { attemptNo = 1, answers = Client.Answers(quiz, 17) });
        var before = (await user.Get("/api/mistakes")).AsArray().Select(m => (string)m!["question"]!["text"]!).Order().ToList();
        Assert.Equal(3, before.Count);

        // Chèn một câu lên đầu file: mọi câu khác bị đẩy xuống một vị trí
        files["week-01/quiz.md"] = files["week-01/quiz.md"].Replace("---\n\n## ", "---\n\n## Câu mới?\n- [ ] a\n- [x] b\n> vì\n\n## ");
        Assert.Equal(HttpStatusCode.OK, (await Upload("x.zip", Zip(files, "chu-de-upload"))).StatusCode);
        Assert.Equal(before, (await user.Get("/api/mistakes")).AsArray().Select(m => (string)m!["question"]!["text"]!).Order());
        await api.Admin.Ok(HttpMethod.Delete, "/api/library/chu-de-upload");
        Assert.Empty((await user.Get("/api/mistakes")).AsArray());
    }

    [DbFact]
    public async Task Trac_nghiem_ngay_cham_diem_tinh_diem_top_va_khong_lo_dap_an()
    {
        var files = Sample.Files(weeks: 1);
        files["topic.md"] = files["topic.md"].Replace("Chủ đề mẫu", "Có trắc nghiệm ngày");
        files["week-01/day-001.md"] += "\n<!-- quiz -->\n" + Sample.DayQuiz(1, 4);
        Assert.Equal(HttpStatusCode.OK, (await Upload("x.zip", Zip(files, "trac-nghiem-ngay"))).StatusCode);
        var user = await api.RegisterAsync();
        const string t = "/api/topics/trac-nghiem-ngay";

        var day = await user.Get($"{t}/days/1");
        Assert.DoesNotContain("Đúng của ngày", day.ToJsonString(new() { Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping }));
        Assert.Equal((4, null, false), ((int)day["quiz"]!["count"]!, (int?)day["quiz"]!["best"], (bool)day["quiz"]!["passed"]!));
        Assert.Equal(HttpStatusCode.NotFound, await user.Status(HttpMethod.Get, $"{t}/quizzes/day-2"));

        var quiz = await user.Get($"{t}/quizzes/day-1");
        Assert.Contains("```csharp", (string)quiz["questions"]![0]!["body"]!);
        var result = await user.Ok(HttpMethod.Post, $"{t}/quizzes/day-1", new { attemptNo = 1, answers = Client.Answers(quiz, 3) });
        Assert.Equal((3, 4, true), ((int)result!["score"]!, (int)result["total"]!, (bool)result["passed"]!));
        Assert.Equal(75, (int)(await user.Get($"{t}/days/1"))["quiz"]!["best"]!);
        Assert.Equal(15, (int)(await user.Get("/api/leaderboard?period=all"))["me"]!["points"]!);
        Assert.Single((await user.Get("/api/mistakes")).AsArray());
        // Làm trắc nghiệm không thay cho việc học bài: ngày 2 vẫn khóa
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Get, $"{t}/days/2"));
        var backup = await user.Get("/api/backup");
        await user.Ok(HttpMethod.Post, "/api/backup", backup);
        Assert.Equal(75, (int)(await user.Get(t))["best"]!["day-1"]!);
        await api.Admin.Ok(HttpMethod.Delete, "/api/library/trac-nghiem-ngay");
    }

    [DbFact]
    public async Task Tai_ve_roi_upload_lai_y_nguyen()
    {
        var zip = await api.Admin.Http.GetByteArrayAsync("/api/library/demo/download");
        var result = JsonNode.Parse(await (await Upload("demo.zip", zip)).Content.ReadAsStringAsync())!;
        Assert.Equal((0, 0), ((int)result["added"]!, (int)result["updated"]!));
    }

    [DbFact]
    public async Task Upload_sai_thi_400_va_khong_luu_gi()
    {
        var count = (await api.Admin.Get("/api/library")).AsArray().Count;
        var broken = Sample.Files(weeks: 1);
        broken["week-01/quiz.md"] = "---\ntitle: x\n---\n## A?\n- [ ]\n- [x] b\n";
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload("a.zip", Zip(broken, "chu-de-hong"))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload("a.zip", Encoding.UTF8.GetBytes("rác"))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload("day-001.md", Encoding.UTF8.GetBytes("---\nday: 1\n---\n"), "Tên Có Dấu")).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Upload("a.md", [0xff, 0xfe, 0x00])).StatusCode);
        Assert.Equal(count, (await api.Admin.Get("/api/library")).AsArray().Count);
    }

    [DbFact]
    public async Task Mot_file_md_thanh_chu_de()
    {
        var md = "# Chủ đề một file\n## Bài: Một\nnội dung tìm được zzqq\n## Test\n### Câu?\n- [x] a\n- [ ] b\n> vì\n";
        Assert.Equal(HttpStatusCode.OK, (await Upload("bai.md", Encoding.UTF8.GetBytes(md))).StatusCode);
        var user = await api.RegisterAsync();
        Assert.Contains((await user.Get("/api/search?q=zzqq")).AsArray(), h => ((string)h!["topicId"]!) == "chu-de-mot-file");
        Assert.Equal(md, await api.Admin.Http.GetStringAsync("/api/library/chu-de-mot-file/download"));
        await api.Admin.Ok(HttpMethod.Delete, "/api/library/chu-de-mot-file");
        Assert.Equal(HttpStatusCode.NotFound, await user.Status(HttpMethod.Get, "/api/topics/chu-de-mot-file"));
    }

    [DbFact]
    public async Task Thong_ke_dem_dung_chuoi_ngay_va_bai_test()
    {
        var user = await api.RegisterAsync();
        await user.FinishDay(1);
        await user.TakeQuiz("week-1", 18);
        var id = (int)(await user.Get("/api/auth/me"))["user"]!["id"]!;
        await api.Sql($"INSERT INTO activity (user_id, topic_id, kind, ref, created_at) SELECT {id}, 'demo', 'theory', 'day-9', now() - make_interval(days => n) FROM generate_series(1, 9) n");
        var stats = await user.Get("/api/stats?offset=0");
        Assert.Equal((10, 10, 3, 1, 90), ((int)stats["streak"]!, (int)stats["longestStreak"]!, (int)stats["today"]!, (int)stats["quizzesPassed"]!, (int)stats["averageScore"]!));
    }

    [DbFact]
    public async Task Binh_luan_tra_200_cai_moi_nhat_cu_truoc()
    {
        var user = await api.RegisterAsync();
        var id = (int)(await user.Get("/api/auth/me"))["user"]!["id"]!;
        await api.Sql($"INSERT INTO comments (user_id, topic_id, day, body, created_at) SELECT {id}, 'demo', 2, 'bl ' || n, now() + make_interval(secs => n) FROM generate_series(1, 250) n");
        await user.FinishDay(1);
        var list = (await user.Get($"{T}/days/2/comments")).AsArray();
        Assert.Equal((200, "bl 51", "bl 250"), (list.Count, (string)list[0]!["body"]!, (string)list[199]!["body"]!));
        await api.Sql($"DELETE FROM comments WHERE user_id = {id}");
    }

    [DbFact]
    public async Task The_ghi_nho_highlight_ghi_chu()
    {
        var user = await api.RegisterAsync();
        var card = (await user.Ok(HttpMethod.Post, "/api/cards", new { topicId = "demo", day = 1, front = " f ", back = "b", today = Client.Today }))!;
        Assert.Equal("f", (string)card["front"]!);
        Assert.Equal(0, (int)(await user.Ok(HttpMethod.Post, $"/api/cards/{card["id"]}/review", new { correct = true, today = Client.Today }))!["box"]!);
        Assert.Equal(0, (int)(await user.Get($"/api/cards/summary?today={Client.Today}"))["due"]!);
        Assert.Equal(HttpStatusCode.NotFound, await user.Status(HttpMethod.Post, "/api/cards", new { topicId = "khong-co", front = "f", back = "b", today = Client.Today }));

        var mark = new { quote = "Lý thuyết", occurrence = 0, color = "yellow" };
        var first = (long)(await user.Ok(HttpMethod.Post, $"{T}/days/1/highlights", mark))!["id"]!;
        await user.Ok(HttpMethod.Post, $"{T}/days/1/highlights", mark with { color = "pink" });   // tô lại cùng chỗ thì đổi màu
        Assert.Single((await user.Get($"{T}/days/1/highlights")).AsArray());
        Assert.Equal(HttpStatusCode.Forbidden, await user.Status(HttpMethod.Post, $"{T}/days/3/highlights", mark));
        Assert.Single((await user.Get("/api/highlights")).AsArray());
        await user.Ok(HttpMethod.Delete, $"/api/highlights/{first}");

        await user.Ok(HttpMethod.Put, $"{T}/days/1/progress", new { note = "nhớ", bookmarked = true });
        var note = Assert.Single((await user.Get("/api/notes")).AsArray())!;
        Assert.Equal(("nhớ", true), ((string)note["note"]!, (bool)note["bookmarked"]!));
    }
}
