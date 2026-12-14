using DevPath.Api;
using Npgsql;

var builder = WebApplication.CreateBuilder(args);
var connection = builder.Configuration.GetConnectionString("Default")!;
var contentDir = Path.GetFullPath(builder.Configuration["ContentDir"] ?? "../../content", builder.Environment.ContentRootPath);

builder.Services.AddSingleton(NpgsqlDataSource.Create(connection));
builder.Services.AddSingleton<Db>();
builder.Services.AddResponseCompression(o => o.EnableForHttps = true);
var topics = ContentLoader.Load(contentDir);

var app = builder.Build();
await app.Services.GetRequiredService<Db>().InitAsync();
app.UseResponseCompression();
app.UseDefaultFiles();
app.UseStaticFiles(new StaticFileOptions
{
    // File trong /assets có mã băm trong tên nên cache lâu được; index.html luôn hỏi lại
    OnPrepareResponse = c => c.Context.Response.Headers.CacheControl =
        c.Context.Request.Path.StartsWithSegments("/assets") ? "public, max-age=31536000, immutable" : "no-cache"
});

var api = app.MapGroup("/api");

Topic? Find(string id) => topics.FirstOrDefault(t => t.Id == id && t.Status == "ready");

async Task<(List<Node> Nodes, List<Attempt> Attempts, Dictionary<int, Progress> Progress)> State(Topic t, Db db)
{
    var progress = await db.ProgressAsync(t.Id);
    var attempts = await db.AttemptsAsync(t.Id);
    var passed = attempts.Where(a => a.Passed).Select(a => a.QuizId).ToHashSet();
    return (LearningPath.Build(t, progress, passed), attempts, progress);
}

api.MapGet("/topics", async (Db db) =>
{
    var result = new List<object>();
    foreach (var t in topics)
    {
        var total = 0; var done = 0;
        if (t.Status == "ready")
        {
            var (nodes, _, _) = await State(t, db);
            total = nodes.Count; done = nodes.Count(n => n.Status == "done");
        }
        result.Add(new { t.Id, t.Title, t.Description, t.Status, total, done, weeks = t.Weeks.Count });
    }
    return result;
});

api.MapGet("/topics/{topicId}", async (string topicId, Db db) =>
{
    if (Find(topicId) is not { } t) return Results.NotFound();
    var (nodes, attempts, _) = await State(t, db);
    return Results.Ok(new
    {
        t.Id, t.Title, t.Description,
        weeks = t.Weeks.Select(w => new { w.Number, w.Title, w.Focus, nodes = nodes.Where(n => n.Week == w.Number) }),
        best = attempts.GroupBy(a => a.QuizId).ToDictionary(g => g.Key, g => g.Max(a => a.Score * 100 / a.Total))
    });
});

api.MapGet("/topics/{topicId}/days/{number:int}", async (string topicId, int number, Db db) =>
{
    if (Find(topicId) is not { } t) return Results.NotFound();
    var day = t.Weeks.SelectMany(w => w.Days).FirstOrDefault(d => d.Number == number);
    if (day is null) return Results.NotFound();
    var (nodes, _, progress) = await State(t, db);
    var index = nodes.FindIndex(n => n.Id == $"day-{number}");
    if (nodes[index].Status == "locked") return Locked();
    var p = progress.GetValueOrDefault(number) ?? new Progress(false, false, "");
    return Results.Ok(new { day, progress = p, node = nodes[index], next = nodes.ElementAtOrDefault(index + 1) });
});

api.MapPut("/topics/{topicId}/days/{number:int}/progress", async (string topicId, int number, ProgressUpdate body, Db db) =>
{
    if (Find(topicId) is not { } t) return Results.NotFound();
    var (nodes, _, _) = await State(t, db);
    var node = nodes.FirstOrDefault(n => n.Id == $"day-{number}");
    if (node is null) return Results.NotFound();
    if (node.Status == "locked") return Locked();
    if (body.Note is { Length: > 5000 }) return Results.Problem("Ghi chú tối đa 5000 ký tự.", statusCode: 400);
    await db.SaveProgressAsync(t.Id, number, body.Theory, body.Practice, body.Note);
    return Results.NoContent();
});

api.MapGet("/topics/{topicId}/quizzes/{quizId}", async (string topicId, string quizId, Db db) =>
{
    if (Find(topicId) is not { } t) return Results.NotFound();
    var (nodes, attempts, _) = await State(t, db);
    var node = nodes.FirstOrDefault(n => n.Id == quizId && n.Type != "day");
    if (node is null) return Results.NotFound();
    var testOut = CanTestOut(nodes, node);
    if (node.Status == "locked" && !testOut) return Locked();

    var attemptNo = attempts.Count(a => a.QuizId == quizId) + 1;
    var exam = node.Type is "big" or "final" ? t.Weeks.First(w => w.Number == node.Week).Exam : null;
    return Results.Ok(new
    {
        title = exam?.Title ?? node.Title,
        attemptNo,
        testOut = node.Status == "locked",
        passPercent = node.Status == "locked" ? Quizzes.TestOutPass : Quizzes.WeekPass,
        done = node.Status == "done",
        exam,
        questions = Quizzes.Build(t, quizId, attemptNo).Select(q => new { q.Source.Id, q.Source.Text, q.Options }),
        history = attempts.Where(a => a.QuizId == quizId)
    });
});

api.MapPost("/topics/{topicId}/quizzes/{quizId}", async (string topicId, string quizId, Submission body, Db db) =>
{
    if (Find(topicId) is not { } t) return Results.NotFound();
    var (nodes, attempts, _) = await State(t, db);
    var node = nodes.FirstOrDefault(n => n.Id == quizId && n.Type != "day");
    if (node is null) return Results.NotFound();
    if (node.Status == "locked" && !CanTestOut(nodes, node)) return Locked();
    if (body.AttemptNo != attempts.Count(a => a.QuizId == quizId) + 1)
        return Results.Problem("Đề này đã được nộp. Hãy tải lại đề mới.", statusCode: 409);

    var questions = Quizzes.Build(t, quizId, body.AttemptNo);
    var answers = body.Answers ?? new();
    var results = questions.Select(q => new
    {
        q.Source.Id,
        chosen = answers.TryGetValue(q.Source.Id, out var c) ? c : -1,
        q.Correct,
        q.Source.Explain
    }).ToList();
    var score = results.Count(r => r.chosen == r.Correct);
    var need = node.Status == "locked" ? Quizzes.TestOutPass : Quizzes.WeekPass;
    var passed = score * 100 >= need * questions.Count;
    if (!await db.AddAttemptAsync(t.Id, quizId, body.AttemptNo, score, questions.Count, passed, answers))
        return Results.Problem("Đề này đã được nộp.", statusCode: 409);
    return Results.Ok(new { score, total = questions.Count, passed, results });
});

api.MapFallback(() => Results.NotFound());
app.MapFallbackToFile("index.html", new StaticFileOptions { OnPrepareResponse = c => c.Context.Response.Headers.CacheControl = "no-cache" });
app.Run();

// Thi vượt: chỉ áp dụng cho test tuần của tuần đang học dở.
static bool CanTestOut(List<Node> nodes, Node node) =>
    node.Type == "week" && node.Status == "locked" && nodes.FirstOrDefault(n => n.Status != "done")?.Week == node.Week;

static IResult Locked() => Results.Problem("Bài này đang khóa. Hãy hoàn thành các chặng trước.", statusCode: 403);

record ProgressUpdate(bool? Theory, bool? Practice, string? Note);
record Submission(int AttemptNo, Dictionary<string, int>? Answers);
