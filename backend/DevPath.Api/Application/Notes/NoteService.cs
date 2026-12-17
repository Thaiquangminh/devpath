using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Notes.Response;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;

namespace DevPath.Api.Application.Notes;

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
