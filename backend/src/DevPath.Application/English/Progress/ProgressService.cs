using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Mistakes;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.Stats;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.Application.English.Progress;

/// <summary>Tổng kết việc học tiếng Anh: chuỗi ngày học, kỹ năng, từ đã thuộc, điểm thi thử theo thời gian.</summary>
public sealed class ProgressService(IVocabRepository vocab, IEnglishLogRepository log, IEnglishTestRepository tests, IEnglishMistakeService mistakes, ICurrentUser user) : IProgressService
{
    /// <summary>Từ ở hộp này trở lên (lần ôn sau cách ít nhất 7 ngày) coi là đã thuộc.</summary>
    private const int KnownBox = 3;

    private static readonly (string Id, string Name, string Kind)[] Skills =
    [
        ("vocab", "Từ vựng", LogKind.VocabQuiz), ("grammar", "Ngữ pháp", LogKind.Grammar), ("reading", "Đọc hiểu", LogKind.Passage),
        ("pronunciation", "Phát âm", LogKind.Read), ("listening", "Nghe chép", LogKind.Dictation), ("speaking", "Nói theo", LogKind.Shadowing),
        ("writing", "Viết", LogKind.Writing), ("toeic", "Đề TOEIC", LogKind.Toeic),
        ("ielts", "Đề IELTS", LogKind.Ielts), ("ielts-writing", "Viết IELTS", LogKind.IeltsWriting), ("ielts-speaking", "Nói IELTS", LogKind.IeltsSpeaking),
    ];

    public async Task<EnglishSummaryResponse> GetSummaryAsync(DateOnly today, int offsetMinutes)
    {
        ClientDate.Check(today);
        var (words, due) = await vocab.CountAsync(user.Id, today);
        var digest = await DigestAsync(offsetMinutes);
        var reads = digest.Kinds.GetValueOrDefault(LogKind.Read).Recent;
        return new EnglishSummaryResponse(words, due, StatsService.Streaks([.. digest.Days.Keys], today).Current,
            digest.Days.GetValueOrDefault(today), Since(digest, today.AddDays(-29)), reads is null ? 0 : (int)reads.Average(), await mistakes.CountDueAsync(today));
    }

    public async Task<ProgressResponse> GetProgressAsync(DateOnly today, int offsetMinutes)
    {
        ClientDate.Check(today);
        offsetMinutes = Offset(offsetMinutes);
        var digest = await DigestAsync(offsetMinutes);
        var (current, longest) = StatsService.Streaks([.. digest.Days.Keys], today);

        var skills = Skills.Select(s =>
        {
            var (count, recent) = digest.Kinds.GetValueOrDefault(s.Kind);
            return new SkillResponse(s.Id, s.Name, count == 0 ? null : (int)Math.Round(recent.Average()), count);
        }).ToList();

        var words = await vocab.GetAllAsync(user.Id);
        var weekStart = today.AddDays(-(((int)today.DayOfWeek + 6) % 7));   // thứ Hai tuần này
        var addedByWeek = Enumerable.Range(0, 8).Select(i =>
        {
            var from = weekStart.AddDays(-7 * (7 - i));
            var to = from.AddDays(7);
            return words.Count(w => { var d = DateOnly.FromDateTime(w.CreatedAt.AddMinutes(-offsetMinutes)); return d >= from && d < to; });
        }).ToList();
        var wordStats = new WordStatsResponse(words.Count, words.Count(w => w.Box is null), words.Count(w => w.Box is >= 0 and < KnownBox), words.Count(w => w.Box >= KnownBox), addedByWeek);

        static int Pct(PartScore p) => p.Total == 0 ? 0 : (int)Math.Round(p.Score * 100.0 / p.Total);
        var points = (await tests.GetAllAsync(user.Id, 20)).OrderBy(a => a.Id)
            .Select(a => new TestPoint(a.CreatedAt, a.Total == 0 ? 0 : (int)Math.Round(a.Score * 100.0 / a.Total), Pct(a.Vocab), Pct(a.Grammar), Pct(a.Reading), Pct(a.Listening))).ToList();

        return new ProgressResponse(current, longest, digest.Days.Count, Since(digest, today.AddDays(-370)), skills, wordStats, points,
            digest.Kinds.ToDictionary(k => k.Key, k => k.Value.Count));
    }

    public Task LogAsync(LogRequest request)
    {
        if (request.Kind != LogKind.VocabQuiz) throw new BadRequestException("Loại nhật ký không hợp lệ.");
        return log.LogAsync(user.Id, request.Kind, "", Math.Clamp(request.Score, 0, 100));
    }

    private Task<LogDigest> DigestAsync(int offsetMinutes) => log.GetDigestAsync(user.Id, DateTime.UtcNow.AddDays(-400), Offset(offsetMinutes));

    /// <summary>offset là Date.getTimezoneOffset của trình duyệt.</summary>
    private static int Offset(int minutes) => Math.Clamp(minutes, -14 * 60, 14 * 60);

    private static Dictionary<string, int> Since(LogDigest digest, DateOnly from) =>
        digest.Days.Where(d => d.Key >= from).ToDictionary(d => d.Key.ToString("yyyy-MM-dd"), d => d.Value);
}
