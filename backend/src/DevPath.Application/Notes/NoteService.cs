using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Notes.Response;

namespace DevPath.Application.Notes;

public sealed class NoteService(ITopicCatalog catalog, IProgressRepository repository, ICurrentUser user) : INoteService
{
    public async Task<List<NoteResponse>> GetAllAsync()
    {
        // Bài đã bị xóa khỏi chủ đề thì bỏ qua (tiến độ vẫn được giữ trong database)
        var days = catalog.All.Where(t => t.Status == "ready")
            .SelectMany(t => t.Weeks.SelectMany(w => w.Days.Select(d => (t, w, d))))
            .ToDictionary(x => (x.t.Id, x.d.Number));
        return (await repository.GetMarkedAsync(user.Id))
            .Where(m => days.ContainsKey((m.Topic, m.Day)))
            .Select(m =>
            {
                var (t, w, d) = days[(m.Topic, m.Day)];
                return new NoteResponse(t.Id, t.Title, w.Number, d.Number, d.Title, m.Note, m.Bookmarked, m.UpdatedAt);
            })
            .ToList();
    }
}
