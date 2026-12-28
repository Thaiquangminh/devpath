using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Days.Request;
using DevPath.Application.Days.Response;
using DevPath.Application.Learning;
using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Days;

public sealed class DayService(ITopicCatalog catalog, ILearningStateService learning, IProgressRepository progressRepository, ICurrentUser user)
    : IDayService
{
    private const int MaxNoteLength = 5000;

    public async Task<DayResponse> GetAsync(string topicId, int number)
    {
        var topic = catalog.GetReady(topicId);
        var day = topic.Weeks.SelectMany(w => w.Days).FirstOrDefault(d => d.Number == number)
                  ?? throw new NotFoundException();
        var state = await learning.GetAsync(topic);
        var index = state.Nodes.FindIndex(n => n.Id == $"day-{number}");
        if (state.Nodes[index].Status == "locked") throw new LockedException();

        var progress = state.Progress.GetValueOrDefault(number) ?? Progress.Empty;
        return new DayResponse(day with { Quiz = [] }, progress, state.Nodes[index], state.Nodes.ElementAtOrDefault(index + 1), Quiz(day, state));
    }

    private static DayQuizResponse? Quiz(Day day, LearningState state)
    {
        if (day.Quiz.Count == 0) return null;
        var attempts = state.Attempts.Where(a => a.QuizId == $"day-{day.Number}" && a.Total > 0).ToList();
        return new DayQuizResponse(day.Quiz.Count, attempts.Count == 0 ? null : attempts.Max(a => a.Score * 100 / a.Total), attempts.Any(a => a.Passed));
    }

    public async Task SaveProgressAsync(string topicId, int number, ProgressUpdateRequest request)
    {
        var (topic, _) = await learning.RequireOpenAsync(catalog, topicId, number);
        if (request.Note is { Length: > MaxNoteLength })
            throw new BadRequestException($"Ghi chú tối đa {MaxNoteLength} ký tự.");

        await progressRepository.SaveAsync(user.Id, topic.Id, number, request.Theory, request.Practice, request.Note, request.Bookmarked);
    }
}
