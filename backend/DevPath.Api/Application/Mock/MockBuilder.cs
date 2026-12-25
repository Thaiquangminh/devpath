using DevPath.Api.Models.Catalog;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Mock;

/// <summary>Dựng đề thi thử ngẫu nhiên từ câu hỏi của các tuần đã chọn. Cùng (tuần, số câu, seed) luôn ra cùng một đề nên server không cần lưu đề.</summary>
public static class MockBuilder
{
    public static List<(int Week, ShuffledQuestion Question)> Build(Topic topic, IReadOnlyCollection<int> weeks, int count, int seed)
    {
        var random = new Random(seed);
        var pool = topic.Weeks.Where(w => weeks.Contains(w.Number)).SelectMany(w => w.Quiz.Select(q => (Week: w.Number, Question: q)));
        return pool.OrderBy(_ => random.Next()).Take(count).Select(x => (x.Week, ShuffledQuestion.From(x.Question, random))).ToList();
    }
}
