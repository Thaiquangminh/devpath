using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.Application.English.Reading;

/// <summary>Bài đọc: đọc to (điểm phát âm do trình duyệt chấm) và câu hỏi đọc hiểu (server chấm).</summary>
public sealed class ReadingService(IEnglishLogRepository log, IEnglishMistakeRepository mistakes, IEnglishCatalog catalog, ICurrentUser user) : IReadingService
{
    public async Task<List<PassageSummaryResponse>> GetPassagesAsync()
    {
        var best = await log.GetBestAsync(user.Id, LogKind.Read, LogKind.Passage);
        return catalog.Passages.Select(p => new PassageSummaryResponse(p.Id, p.Title, p.Level, EnglishText.WordCount(p.Text), p.Questions.Count,
            best.Score(LogKind.Read, p.Id), best.Score(LogKind.Passage, p.Id))).ToList();
    }

    public PassageResponse GetPassage(string id)
    {
        var p = Find(id);
        return new PassageResponse(p.Id, p.Title, p.Level, p.Text, p.Questions.Select(q => new PassageQuestionResponse(q.Id, q.Text, q.Options)).ToList());
    }

    public async Task<PassageResultResponse> AnswerAsync(string id, AnswersRequest request)
    {
        var p = Find(id);
        var today = ClientDate.CheckOrUtc(request.Today);
        var answers = request.Answers ?? new();
        var results = p.Questions.Select(q => new PassageAnswer(q.Id, answers.GetValueOrDefault(q.Id, -1), q.Correct, q.Explain)).ToList();
        var score = results.Count(r => r.Chosen == r.Correct);
        await log.LogAsync(user.Id, LogKind.Passage, id, results.Count == 0 ? 0 : score * 100 / results.Count);
        await mistakes.SaveWrongAsync(user.Id, results.Where(r => r.Chosen >= 0 && r.Chosen != r.Correct)
            .Select(r => new MistakeKey(MistakeSource.Passage, $"{p.Id}:{r.Id}")).ToList(), today);
        return new PassageResultResponse(score, results.Count, results);
    }

    public Task LogReadingAsync(string id, ReadingLogRequest request) => log.LogAsync(user.Id, LogKind.Read, Find(id).Id, Math.Clamp(request.Accuracy, 0, 100));

    private Passage Find(string id) => catalog.Passages.FirstOrDefault(x => x.Id == id) ?? throw new NotFoundException();
}
