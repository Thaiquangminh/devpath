using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.Leaderboard;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.Application.English.Toeic;

/// <summary>
/// Thi TOEIC như thật: 100 câu nghe (Part 1–4, khoảng 45 phút) và 100 câu đọc (Part 5–7, 75 phút), hoặc luyện riêng từng Part.
/// Chấm ở máy chủ; điểm thang 990 là ước tính (xem <see cref="ToeicScore"/>).
/// </summary>
public sealed class ToeicService(IToeicRepository attempts, IEnglishLogRepository log, IEnglishMistakeRepository mistakes, IEnglishCatalog catalog, ICurrentUser user, ScoreBook book) : IToeicService
{
    public const int ListeningMinutes = 45, ReadingMinutes = 75;
    private const int MaxSeconds = 6 * 3600;

    public async Task<List<ToeicSummaryResponse>> ListAsync()
    {
        var all = await attempts.GetAllAsync(user.Id, 1000);
        return catalog.Toeic.Select(t =>
        {
            var mine = all.Where(a => a.TestId == t.Id).ToList();
            var listening = mine.Select(a => ListeningScaled(t, a)).OfType<int>().ToList();
            var reading = mine.Select(a => ReadingScaled(t, a)).OfType<int>().ToList();
            var full = mine.Where(a => a.Listening is not null && a.Reading is not null).Select(a => ListeningScaled(t, a)!.Value + ReadingScaled(t, a)!.Value).ToList();
            return new ToeicSummaryResponse(t.Id, t.Title, t.Description, t.Groups.Sum(g => g.Questions.Count), mine.Count,
                full.Count == 0 ? null : full.Max(), listening.Count == 0 ? null : listening.Max(), reading.Count == 0 ? null : reading.Max(),
                mine.FirstOrDefault()?.CreatedAt);
        }).ToList();
    }

    public ToeicExamResponse Get(string id, string? mode)
    {
        var test = Find(id);
        mode ??= "full";
        var parts = PartsOf(mode);
        var timed = IsTimed(mode);
        var groups = test.Groups.Where(g => parts.Contains(g.Part)).OrderBy(g => g.Questions.Min(q => q.Num)).ToList();
        var sections = new List<ToeicSectionResponse>();
        var listening = groups.Where(g => g.Part <= 4).Select(ToResponse).ToList();
        var reading = groups.Where(g => g.Part >= 5).Select(ToResponse).ToList();
        if (listening.Count > 0) sections.Add(new("listening", timed ? ListeningMinutes : null, listening));
        if (reading.Count > 0) sections.Add(new("reading", timed ? ReadingMinutes : null, reading));
        if (sections.Count == 0) throw new NotFoundException();
        return new ToeicExamResponse(test.Id, test.Title, mode, timed, sections);
    }

    public async Task<ToeicResultResponse> SubmitAsync(string id, ToeicSubmitRequest request)
    {
        var test = Find(id);
        var mode = request.Mode ?? "";
        var parts = PartsOf(mode);
        var token = (request.Token ?? "").Trim();
        if (token.Length is < 8 or > 64) throw new BadRequestException("Thiếu mã lần làm bài.");
        var today = ClientDate.CheckOrUtc(request.Today);

        var questions = test.Groups.Where(g => parts.Contains(g.Part)).SelectMany(g => g.Questions.Select(q => (g.Part, Question: q))).ToList();
        var given = request.Answers ?? new();
        var answers = new Dictionary<string, int>();
        foreach (var (_, q) in questions)
            if (given.TryGetValue(q.Num.ToString(), out var c) && c >= 0 && c < q.Options.Count) answers[q.Num.ToString()] = c;

        var partScores = questions.GroupBy(x => x.Part).OrderBy(g => g.Key)
            .Select(g => new ToeicPartScore(g.Key, g.Count(x => answers.GetValueOrDefault(x.Question.Num.ToString(), -1) == x.Question.Answer), g.Count()))
            .ToList();
        var score = partScores.Sum(p => p.Score);
        var total = partScores.Sum(p => p.Total);
        int? listening = mode is "full" or "listening" ? partScores.Where(p => p.Part <= 4).Sum(p => p.Score) : null;
        int? reading = mode is "full" or "reading" ? partScores.Where(p => p.Part >= 5).Sum(p => p.Score) : null;

        var attempt = new ToeicAttempt(0, test.Id, mode, score, total, listening, reading, partScores, answers,
            Math.Clamp(request.Seconds, 0, MaxSeconds), DateTime.UtcNow);
        var (attemptId, created) = await attempts.AddAsync(user.Id, token, attempt);
        if (created)
        {
            await book.ToeicAsync(test.Id, mode, score, total);
            await log.LogAsync(user.Id, LogKind.Toeic, $"{test.Id}:{mode}", total == 0 ? 0 : (int)Math.Round(score * 100.0 / total));
            await mistakes.SaveWrongAsync(user.Id, questions.Where(x => answers.TryGetValue(x.Question.Num.ToString(), out var c) && c != x.Question.Answer)
                .Select(x => new MistakeKey(MistakeSource.Toeic, $"{test.Id}:{x.Question.Num}")).ToList(), today);
        }
        return await AttemptAsync(attemptId);
    }

    public async Task<List<ToeicHistoryItem>> HistoryAsync() =>
        (await attempts.GetAllAsync(user.Id, 50)).Select(a =>
        {
            var test = catalog.Toeic.FirstOrDefault(t => t.Id == a.TestId);
            var (l, r) = test is null ? (null, null) : (ListeningScaled(test, a), ReadingScaled(test, a));
            return new ToeicHistoryItem(a.Id, a.TestId, test?.Title ?? a.TestId, a.Mode, a.Score, a.Total, l, r, l + r, a.Seconds, a.CreatedAt);
        }).ToList();

    public async Task<ToeicResultResponse> AttemptAsync(long id)
    {
        var a = await attempts.FindAsync(user.Id, id) ?? throw new NotFoundException();
        var test = catalog.Toeic.FirstOrDefault(t => t.Id == a.TestId) ?? throw new NotFoundException();   // đề đã bị gỡ khỏi thư mục content
        var parts = PartsOf(a.Mode);
        var answers = test.Groups.Where(g => parts.Contains(g.Part)).SelectMany(g => g.Questions).OrderBy(q => q.Num)
            .Select(q => new ToeicAnswer(q.Num, a.Answers.GetValueOrDefault(q.Num.ToString(), -1), q.Answer, q.Explain)).ToList();
        var l = ListeningScaled(test, a);
        var r = ReadingScaled(test, a);
        return new ToeicResultResponse(a.Id, test.Id, test.Title, a.Mode, a.Score, a.Total, a.Listening, a.Reading, l, r, l + r,
            a.Parts, answers, a.Seconds, a.CreatedAt);
    }

    /// <summary>Các Part của một chế độ làm bài.</summary>
    public static int[] PartsOf(string mode) => mode switch
    {
        "full" => [1, 2, 3, 4, 5, 6, 7],
        "listening" => [1, 2, 3, 4],
        "reading" => [5, 6, 7],
        _ when mode.Length == 5 && mode.StartsWith("part") && mode[4] is >= '1' and <= '7' => [mode[4] - '0'],
        _ => throw new BadRequestException("Chế độ làm bài không hợp lệ."),
    };

    private static bool IsTimed(string mode) => mode is "full" or "listening" or "reading";

    private ToeicTest Find(string id) => catalog.Toeic.FirstOrDefault(t => t.Id == id) ?? throw new NotFoundException();

    private static int? ListeningScaled(ToeicTest test, ToeicAttempt a) =>
        a.Listening is { } raw ? ToeicScore.Listening(raw, test.Groups.Where(g => g.Part <= 4).Sum(g => g.Questions.Count)) : null;

    private static int? ReadingScaled(ToeicTest test, ToeicAttempt a) =>
        a.Reading is { } raw ? ToeicScore.Reading(raw, test.Groups.Where(g => g.Part >= 5).Sum(g => g.Questions.Count)) : null;

    public static ToeicGroupResponse ToResponse(ToeicGroup g) => new(g.Id, g.Part, g.Intro, g.Scene, g.Lines, g.Texts, g.Graphic,
        g.Questions.OrderBy(q => q.Num).Select(q => new ToeicQuestionResponse(q.Num, q.Text, q.Options)).ToList());
}
