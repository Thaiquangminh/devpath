using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Learning;
using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Quizzes;

/// <summary>
/// Chuyển dữ liệu của bản cũ, nơi mã câu hỏi là vị trí trong file ("w1-3"), sang mã theo nội dung ("w1-q1a2b3c4d")
/// và ghi sẵn câu sai của từng lần thi. Chạy lúc khởi động, sau khi upload bài và sau khi khôi phục bản sao lưu;
/// không còn dữ liệu cũ thì không làm gì.
/// </summary>
public sealed class QuestionIdUpgrade(ITopicCatalog catalog, IQuestionIdRepository repository)
{
    public async Task RunAsync()
    {
        var topics = catalog.All.ToDictionary(t => t.Id);
        var attempts = new List<(long, Dictionary<string, int>, List<string>)>();
        foreach (var group in (await repository.GetOldAttemptsAsync([.. topics.Keys])).GroupBy(a => a.TopicId))
        {
            var topic = topics[group.Key];
            var ids = OldIds(topic).ToDictionary(x => x.Old, x => x.New);
            var quizzes = LearningPath.Build(topic, new Dictionary<int, Progress>(), new HashSet<string>())
                .Where(n => n.Type != "day").Select(n => n.Id).ToHashSet();
            foreach (var a in group.Where(a => quizzes.Contains(a.QuizId)))
            {
                // Đề hồi đó có thể ngắn hơn bây giờ: chỉ xét đúng số câu của lần thi, không thì câu chưa từng gặp bị tính là sai
                var answers = new Dictionary<string, int>();
                foreach (var (id, chosen) in a.Answers) answers[ids.GetValueOrDefault(id, id)] = chosen;
                attempts.Add((a.Id, answers, Wrong(QuizBuilder.Build(topic, a.QuizId, a.AttemptNo).Take(a.Total), answers)));
            }
        }
        await repository.SaveAsync(attempts, topics.Values.SelectMany(t => OldIds(t).Select(x => (t.Id, x.Old, x.New))).ToList());
    }

    /// <summary>Id các câu sai hoặc bỏ trống.</summary>
    public static List<string> Wrong(IEnumerable<ShuffledQuestion> quiz, IReadOnlyDictionary<string, int> answers) =>
        quiz.Where(q => !answers.TryGetValue(q.Source.Id, out var chosen) || chosen != q.Correct).Select(q => q.Source.Id).ToList();

    private static IEnumerable<(string Old, string New)> OldIds(Topic topic) =>
        topic.Weeks.SelectMany(w => w.Quiz.Select((q, i) => (Old: $"w{w.Number}-{i + 1}", New: q.Id))).Where(x => x.Old != x.New);
}
