using DevPath.Api.Application.Auth;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using DevPath.Api.Data.English;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.English;

namespace DevPath.Api.Application.English.Test;

public interface IEnglishTestService
{
    TestStartResponse Start();
    Task<TestResultResponse> SubmitAsync(TestSubmitRequest request);
    Task<List<TestHistoryItem>> HistoryAsync();
}

/// <summary>Thi thử tiếng Anh 20 phút. Đề dựng từ seed, mỗi đề chỉ nộp một lần; điểm từng phần lưu lại để vẽ biểu đồ tiến bộ.</summary>
public sealed class EnglishTestService(IEnglishTestRepository tests, IEnglishLogRepository log, IEnglishCatalog catalog, ICurrentUser user) : IEnglishTestService
{
    public TestStartResponse Start()
    {
        var seed = Random.Shared.Next(1, int.MaxValue);
        var parts = EnglishTestBuilder.Build(catalog, seed);
        if (parts.Count == 0) throw new BadRequestException("Chưa có nội dung tiếng Anh để ra đề.");
        return new TestStartResponse(seed, EnglishTestBuilder.Minutes, parts.Select(p => new TestPartResponse(p.Kind, p.Title, p.Passage,
            p.Questions.Select(q => new TestQuestionResponse(q.Id, q.Text, q.Options, q.Audio)).ToList())).ToList());
    }

    public async Task<TestResultResponse> SubmitAsync(TestSubmitRequest request)
    {
        if (request.Seed <= 0) throw new BadRequestException("Đề không hợp lệ.");
        var parts = EnglishTestBuilder.Build(catalog, request.Seed);
        var answers = request.Answers ?? new();
        var results = new List<TestAnswer>();
        var partResults = new List<TestPartResult>();
        foreach (var p in parts)
        {
            var right = 0;
            foreach (var q in p.Questions)
            {
                var chosen = answers.GetValueOrDefault(q.Id, -1);
                if (chosen == q.Correct) right++;
                results.Add(new TestAnswer(q.Id, chosen, q.Correct, q.Explain));
            }
            partResults.Add(new TestPartResult(p.Kind, p.Title, right, p.Questions.Count));
        }
        var score = partResults.Sum(p => p.Score);
        var total = partResults.Sum(p => p.Total);
        var percent = total == 0 ? 0 : (int)Math.Round(score * 100.0 / total);
        PartScore Of(string kind) => partResults.FirstOrDefault(p => p.Kind == kind) is { } r ? new(r.Score, r.Total) : new(0, 0);
        var attempt = new EnglishTestAttempt(0, request.Seed, score, total, Of("vocab"), Of("grammar"), Of("reading"), Of("listening"),
            Math.Clamp(request.Seconds, 0, EnglishTestBuilder.Minutes * 60 + 300), DateTime.UtcNow);
        if (!await tests.AddAsync(user.Id, attempt)) throw new ConflictException("Đề này đã nộp rồi. Hãy làm đề mới.");
        await log.LogAsync(user.Id, LogKind.Test, request.Seed.ToString(), percent);
        return new TestResultResponse(score, total, percent, partResults, results);
    }

    public async Task<List<TestHistoryItem>> HistoryAsync() =>
        (await tests.GetAllAsync(user.Id, 30)).Select(a => new TestHistoryItem(a.Id, a.Total == 0 ? 0 : (int)Math.Round(a.Score * 100.0 / a.Total), a.Score, a.Total,
        [
            new("vocab", "Từ vựng", a.Vocab.Score, a.Vocab.Total), new("grammar", "Ngữ pháp", a.Grammar.Score, a.Grammar.Total),
            new("reading", "Đọc hiểu", a.Reading.Score, a.Reading.Total), new("listening", "Nghe", a.Listening.Score, a.Listening.Total),
        ], a.Seconds, a.CreatedAt)).ToList();
}
