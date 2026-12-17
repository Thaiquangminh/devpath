using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Days.Request;
using DevPath.Api.Application.Days.Response;
using DevPath.Api.Application.Learning;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Days;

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
        return new DayResponse(day, progress, state.Nodes[index], state.Nodes.ElementAtOrDefault(index + 1));
    }

    public async Task SaveProgressAsync(string topicId, int number, ProgressUpdateRequest request)
    {
        var topic = catalog.GetReady(topicId);
        var state = await learning.GetAsync(topic);
        var node = state.Nodes.FirstOrDefault(n => n.Id == $"day-{number}") ?? throw new NotFoundException();
        if (node.Status == "locked") throw new LockedException();
        if (request.Note is { Length: > MaxNoteLength })
            throw new BadRequestException($"Ghi chú tối đa {MaxNoteLength} ký tự.");

        await progressRepository.SaveAsync(user.Id, topic.Id, number, request.Theory, request.Practice, request.Note, request.Bookmarked);
    }
}
