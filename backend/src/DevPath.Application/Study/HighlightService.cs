using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Learning;
using DevPath.Application.Study.Request;
using DevPath.Application.Study.Response;
using DevPath.Domain.Study;

namespace DevPath.Application.Study;

public sealed class HighlightService(ITopicCatalog catalog, ILearningStateService learning, IHighlightRepository repository, ICurrentUser user)
    : IHighlightService
{
    private const int MaxQuote = 1000, MaxPerDay = 300;
    private static readonly string[] Colors = ["yellow", "green", "blue", "pink"];

    public async Task<List<HighlightResponse>> GetDayAsync(string topicId, int day)
    {
        var (topic, _) = await learning.RequireOpenAsync(catalog, topicId, day);
        return (await repository.GetDayAsync(user.Id, topic.Id, day)).Select(ToResponse).ToList();
    }

    public async Task<List<HighlightItemResponse>> GetAllAsync()
    {
        var days = catalog.All.Where(t => t.Status == "ready")
            .SelectMany(t => t.Weeks.SelectMany(w => w.Days.Select(d => (t, w, d))))
            .ToDictionary(x => (x.t.Id, x.d.Number));
        return (await repository.GetAllAsync(user.Id))
            .Where(h => days.ContainsKey((h.TopicId, h.Day)))
            .Select(h =>
            {
                var (t, w, d) = days[(h.TopicId, h.Day)];
                return new HighlightItemResponse(h.Id, t.Id, t.Title, w.Number, d.Number, d.Title, h.Quote, h.Color, h.CreatedAt);
            })
            .ToList();
    }

    public async Task<HighlightResponse> AddAsync(string topicId, int day, AddHighlightRequest request)
    {
        var (topic, _) = await learning.RequireOpenAsync(catalog, topicId, day);
        var quote = request.Quote ?? "";
        if (quote.Trim().Length == 0 || quote.Length > MaxQuote) throw new BadRequestException($"Đoạn tô dài 1–{MaxQuote} ký tự.");
        if (request.Occurrence is < 0 or > 5000) throw new BadRequestException("Vị trí đoạn tô không hợp lệ.");
        var color = Colors.Contains(request.Color ?? "") ? request.Color! : "yellow";
        if (await repository.CountDayAsync(user.Id, topic.Id, day) >= MaxPerDay) throw new BadRequestException($"Mỗi bài tô tối đa {MaxPerDay} đoạn.");
        return ToResponse(await repository.AddAsync(user.Id, topic.Id, day, quote, request.Occurrence, color));
    }

    public Task DeleteAsync(long id) => repository.DeleteAsync(user.Id, id);

    private static HighlightResponse ToResponse(Highlight h) => new(h.Id, h.Quote, h.Occurrence, h.Color);
}
