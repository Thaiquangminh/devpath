using DevPath.Api.Models.Catalog;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Quizzes;

/// <summary>Chọn câu và xáo đáp án. Cùng (topic, quiz, lần thi) luôn ra cùng một đề nên server không cần lưu đề.</summary>
public static class QuizBuilder
{
    public const int WeekPass = 70;
    public const int TestOutPass = 80;

    public static List<ShuffledQuestion> Build(Topic topic, string quizId, int attempt)
    {
        var (pool, take) = Pool(topic, quizId);
        var random = new Random(StableHash($"{topic.Id}|{quizId}|{attempt}"));
        return pool.OrderBy(_ => random.Next()).Take(take).Select(q =>
        {
            var order = Enumerable.Range(0, q.Options.Count).OrderBy(_ => random.Next()).ToList();
            return new ShuffledQuestion(q, order.Select(i => q.Options[i]).ToList(), order.IndexOf(q.Correct));
        }).ToList();
    }

    private static (List<Question> Pool, int Take) Pool(Topic topic, string quizId)
    {
        if (quizId == "final") return (topic.Weeks.SelectMany(w => w.Quiz).ToList(), 40);
        var parts = quizId.Split('-');
        var week = int.Parse(parts[1]);
        return parts[0] == "big"
            ? (topic.Weeks.Where(w => w.Number > week - 4 && w.Number <= week).SelectMany(w => w.Quiz).ToList(), 30)
            : (topic.Weeks.First(w => w.Number == week).Quiz, 10);
    }

    // string.GetHashCode() đổi mỗi lần chạy, nên tự băm (FNV-1a).
    private static int StableHash(string s)
    {
        unchecked
        {
            var h = (int)2166136261;
            foreach (var c in s) h = (h ^ c) * 16777619;
            return h;
        }
    }
}
