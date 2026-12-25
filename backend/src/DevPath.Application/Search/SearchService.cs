using System.Runtime.CompilerServices;
using DevPath.Application.Abstractions.Content;
using DevPath.Application.Learning;
using DevPath.Application.Search.Response;

namespace DevPath.Application.Search;

/// <summary>Tìm trong tên bài, mục tiêu, lý thuyết và đề bài của mọi chủ đề đã mở. Bài đang khóa vẫn hiện nhưng đánh dấu khóa.</summary>
public sealed class SearchService(ITopicCatalog catalog, ILearningStateService learning) : ISearchService
{
    private const int MaxHits = 40;

    // Bản đã bỏ dấu của từng bài. Upload lại thì catalog tạo đối tượng Day mới nên bản cũ tự bị bỏ.
    private sealed record Indexed(string Title, string Plain, string Body);
    private static readonly ConditionalWeakTable<Domain.Catalog.Day, Indexed> Index = new();

    public async Task<List<SearchHitResponse>> SearchAsync(string query)
    {
        var terms = TextSearch.Terms(query.Length > 100 ? query[..100] : query);
        if (terms.Length == 0 || terms.Sum(t => t.Length) < 2) return [];

        var hits = new List<(int Score, SearchHitResponse Hit)>();
        Dictionary<string, LearningState>? states = null;   // chỉ hỏi database khi có bài khớp
        foreach (var topic in catalog.All.Where(t => t.Status == "ready"))
        {
            List<(int, SearchHitResponse)> found = [];
            foreach (var week in topic.Weeks)
            foreach (var day in week.Days)
            {
                var (title, plain, body) = Index.GetValue(day, d =>
                {
                    var text = TextSearch.Plain($"{d.Goal} {d.Theory} {d.Exercise}");
                    return new Indexed(TextSearch.Fold(d.Title), text, TextSearch.Fold(text));
                });
                if (!terms.All(t => TextSearch.WordIndex(title, t) >= 0 || TextSearch.WordIndex(body, t) >= 0)) continue;
                // Khớp ở tên bài hơn khớp trong nội dung; cả cụm đứng liền nhau hơn từng từ rời
                var phrase = string.Join(' ', terms);
                var score = terms.Sum(t => (TextSearch.WordIndex(title, t) >= 0 ? 10 : 0) + Math.Min(5, TextSearch.Count(body, t)))
                            + (terms.Length > 1 ? (TextSearch.WordIndex(title, phrase) >= 0 ? 40 : 0) + 8 * Math.Min(5, TextSearch.Count(body, phrase)) : 0);
                found.Add((score, new SearchHitResponse(topic.Id, topic.Title, week.Number, day.Number, day.Title,
                    TextSearch.Snippet(plain, terms), false)));
            }
            if (found.Count == 0) continue;
            states ??= await learning.GetAllAsync();
            if (!states.TryGetValue(topic.Id, out var state)) continue;   // vừa bị xóa
            var locked = state.Nodes.Where(n => n.Status == "locked" && n.Day is not null).Select(n => n.Day!.Value).ToHashSet();
            hits.AddRange(found.Select(f => (f.Item1, f.Item2 with { Locked = locked.Contains(f.Item2.Day) })));
        }
        return hits.OrderByDescending(h => h.Score).ThenBy(h => h.Hit.Locked).Take(MaxHits).Select(h => h.Hit).ToList();
    }
}
