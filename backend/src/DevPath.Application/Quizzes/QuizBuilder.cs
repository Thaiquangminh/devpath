using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Quizzes;

/// <summary>Chọn câu và xáo đáp án. Cùng (topic, quiz, lần thi) luôn ra cùng một đề nên server không cần lưu đề.</summary>
public static class QuizBuilder
{
    public const int WeekCount = 40, BigCount = 100, FinalCount = 120;
    public const int WeekPass = 70;
    public const int TestOutPass = 80;

    public static List<ShuffledQuestion> Build(Topic topic, string quizId, int attempt)
    {
        var (pool, take) = Pool(topic, quizId);
        var random = new Random(StableHash($"{topic.Id}|{quizId}|{attempt}"));
        return pool.OrderBy(_ => random.Next()).Take(take).Select(q => ShuffledQuestion.From(q, random)).ToList();
    }

    private static (List<Question> Pool, int Take) Pool(Topic topic, string quizId)
    {
        if (quizId == "final") return (topic.Weeks.SelectMany(w => w.Quiz).ToList(), FinalCount);
        var parts = quizId.Split('-');
        var number = int.Parse(parts[1]);
        if (parts[0] == "day")
        {
            // Trắc nghiệm của ngày: làm hết, chỉ xáo thứ tự
            var quiz = topic.Weeks.SelectMany(w => w.Days).First(d => d.Number == number).Quiz;
            return (quiz, quiz.Count);
        }
        return parts[0] == "big"
            ? (topic.Weeks.Where(w => w.Number > number - 4 && w.Number <= number).SelectMany(w => w.Quiz).ToList(), BigCount)
            : (topic.Weeks.First(w => w.Number == number).Quiz, WeekCount);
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
