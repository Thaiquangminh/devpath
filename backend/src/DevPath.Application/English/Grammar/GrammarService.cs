using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.Application.English.Grammar;

/// <summary>Chủ điểm ngữ pháp: lý thuyết ngắn, ví dụ, bài tập chọn đáp án và điền từ (server chấm, không gửi đáp án trước).</summary>
public sealed class GrammarService(IEnglishLogRepository log, IEnglishMistakeRepository mistakes, IEnglishCatalog catalog, ICurrentUser user) : IGrammarService
{
    public async Task<List<GrammarUnitSummaryResponse>> GetUnitsAsync()
    {
        var best = await log.GetBestAsync(user.Id, LogKind.Grammar);
        return catalog.Grammar.Select(u => new GrammarUnitSummaryResponse(u.Id, u.Title, u.Level, u.Summary, u.Exercises.Count,
            best.Score(LogKind.Grammar, u.Id), best.Count(LogKind.Grammar, u.Id), u.Group)).ToList();
    }

    public GrammarUnitResponse GetUnit(string id)
    {
        var u = Find(id);
        return new GrammarUnitResponse(u.Id, u.Title, u.Level, u.Summary,
            u.Rules.Select(r => new GrammarRuleResponse(r.Title, r.Text, r.Examples)).ToList(),
            u.Exercises.Select(e => new GrammarExerciseResponse(e.Id, e.Type, e.Text, e.Type == "choice" ? e.Options : null)).ToList());
    }

    public async Task<GrammarResultResponse> AnswerAsync(string id, GrammarAnswersRequest request)
    {
        var u = Find(id);
        var today = ClientDate.CheckOrUtc(request.Today);
        var answers = request.Answers ?? new();
        var results = u.Exercises.Select(e => Check(e, answers.GetValueOrDefault(e.Id, ""))).ToList();
        var score = results.Count(r => r.Correct);
        await log.LogAsync(user.Id, LogKind.Grammar, u.Id, results.Count == 0 ? 0 : score * 100 / results.Count);
        // Câu bỏ trống không tính là sai: chưa biết người học có hiểu hay không
        await mistakes.SaveWrongAsync(user.Id, results.Where(r => !r.Correct && answers.GetValueOrDefault(r.Id, "").Trim().Length > 0)
            .Select(r => new MistakeKey(MistakeSource.Grammar, $"{u.Id}:{r.Id}")).ToList(), today);
        return new GrammarResultResponse(score, results.Count, results);
    }

    /// <summary>Chấm một câu. Câu chọn: so chỉ số đáp án. Câu điền: so với mọi cách viết được chấp nhận sau khi chuẩn hóa.</summary>
    public static GrammarAnswer Check(GrammarExercise e, string given)
    {
        given = EnglishText.Cut(given, 200);
        if (e.Type == "choice")
        {
            var options = e.Options ?? [];
            var expected = e.Correct >= 0 && e.Correct < options.Count ? options[e.Correct] : "";
            var ok = int.TryParse(given, out var chosen) && chosen == e.Correct;
            var shown = int.TryParse(given, out chosen) && chosen >= 0 && chosen < options.Count ? options[chosen] : "";
            return new GrammarAnswer(e.Id, ok, shown, expected, e.Explain);
        }
        var accepted = e.Answers ?? [];
        var norm = EnglishText.Normalize(given);
        return new GrammarAnswer(e.Id, norm.Length > 0 && accepted.Any(a => EnglishText.Normalize(a) == norm), given, accepted.FirstOrDefault() ?? "", e.Explain);
    }

    private GrammarUnit Find(string id) => catalog.Grammar.FirstOrDefault(x => x.Id == id) ?? throw new NotFoundException();
}
