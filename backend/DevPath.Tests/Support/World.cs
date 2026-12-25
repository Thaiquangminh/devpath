using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Days;
using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Mock;
using DevPath.Api.Application.Quizzes;
using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Catalog;
using DevPath.Api.Models.Learning;
using DevPath.Api.Models.Study;

namespace DevPath.Tests.Support;

/// <summary>Một người học với một chủ đề, dữ liệu nằm trong bộ nhớ. Dùng để test service mà không cần database.</summary>
public sealed class World(Topic topic) : ITopicCatalog, ILearningDataRepository, IProgressRepository, IQuizAttemptRepository,
    IReviewCardRepository, IMockRepository, ICurrentUser
{
    public Dictionary<int, Progress> Progress { get; } = new();
    public List<(string QuizId, int No, int Score, int Total, bool Passed, Dictionary<string, int> Answers, List<string> Wrong, DateTime At)> Attempts { get; } = [];
    public Dictionary<string, ReviewCard> Cards { get; } = new();
    private DateTime clock = DateTime.UtcNow;
    /// <summary>Mỗi lần gọi trễ hơn lần trước một giây, để so được việc nào xảy ra sau.</summary>
    public DateTime Tick() => clock = clock.AddSeconds(1);
    private readonly HashSet<int> mockSeeds = [];

    public static readonly DateOnly Today = DateOnly.FromDateTime(DateTime.UtcNow);

    public LearningStateService Learning => new(this, this, this);
    public QuizService Quizzes => new(this, Learning, this, this, this);
    public DayService Days => new(this, Learning, this, this);
    public MockService Mock => new(this, Learning, this, this, this);

    public World Finish(params int[] days)
    {
        foreach (var d in days) Progress[d] = new Progress(true, true, "");
        return this;
    }

    public World Pass(string quizId)
    {
        Attempts.Add((quizId, Attempts.Count(a => a.QuizId == quizId) + 1, 10, 10, true, new(), [], Tick()));
        return this;
    }

    /// <summary>Lấy đề rồi nộp với đúng <paramref name="right"/> câu.</summary>
    public async Task<QuizResultResponse> TakeAsync(string quizId, int right)
    {
        var quiz = await Quizzes.GetAsync(TopicId, quizId);
        return await Quizzes.SubmitAsync(TopicId, quizId, new SubmitQuizRequest(quiz.AttemptNo, Answer(quiz.Questions, right)));
    }

    public static Dictionary<string, int> Answer(IReadOnlyList<QuestionResponse> questions, int right) =>
        questions.Select((q, i) => (q.Id, Choice: q.Options.FindIndex(o => o.StartsWith("Đúng") == i < right))).ToDictionary(x => x.Id, x => x.Choice);

    private static string TopicId => Sample.TopicId;

    // ===== Bản giả của các repository =====
    public IReadOnlyList<Topic> All => [topic];
    public Topic GetReady(string id) => id == topic.Id ? topic : throw new NotFoundException();
    public Task ReloadAsync() => Task.CompletedTask;

    public int Id => 1;
    public bool IsAdmin => false;

    private List<Attempt> AttemptList => Attempts.Select(a => new Attempt(a.QuizId, a.Score, a.Total, a.Passed, a.At, a.No)).ToList();
    Task<Dictionary<string, LearningData>> ILearningDataRepository.GetAsync(int user, string? t) =>
        Task.FromResult(new Dictionary<string, LearningData> { [topic.Id] = new(Progress, AttemptList) });
    Task<List<ReviewCard>> IReviewCardRepository.GetAsync(int user, string? t) => Task.FromResult(Cards.Values.ToList());

    public Task SaveAsync(int user, string t, int day, bool? theory, bool? practice, string? note, bool? bookmarked = null)
    {
        var old = Progress.GetValueOrDefault(day) ?? DevPath.Api.Models.Learning.Progress.Empty;
        Progress[day] = new Progress(theory ?? old.Theory, practice ?? old.Practice, note ?? old.Note, bookmarked ?? old.Bookmarked);
        return Task.CompletedTask;
    }

    public Task<List<(string Topic, int Day, string Note, bool Bookmarked, DateTime UpdatedAt)>> GetMarkedAsync(int user) => throw new NotSupportedException();

    public Task<List<AttemptResult>> GetResultsAsync(int user, string? t) =>
        Task.FromResult(Attempts.Select(a => new AttemptResult(topic.Id, a.QuizId, [.. a.Answers.Keys], a.Wrong, a.At)).ToList());

    public Task<bool> AddAsync(int user, string t, string quiz, int attemptNo, int score, int total, bool passed,
        Dictionary<string, int> answers, List<string> wrong)
    {
        if (Attempts.Any(a => a.QuizId == quiz && a.No == attemptNo)) return Task.FromResult(false);
        Attempts.Add((quiz, attemptNo, score, total, passed, answers, wrong, Tick()));
        return Task.FromResult(true);
    }

    public Task SaveAsync(int user, string t, string question, int box, DateOnly due, bool correct)
    {
        Cards[question] = new ReviewCard(t, question, box, due, correct, Tick());
        return Task.CompletedTask;
    }

    public async Task SaveWrongAsync(int user, string t, IReadOnlyCollection<string> questions, DateOnly today)
    {
        foreach (var q in questions) await SaveAsync(user, t, q, 0, today, false);
    }

    public Task<bool> AddAsync(int user, string t, int seed, int score, int total, int seconds, string byWeekJson) => Task.FromResult(mockSeeds.Add(seed));
    public Task<List<MockAttempt>> GetRecentAsync(int user, string t, int limit) => Task.FromResult(new List<MockAttempt>());
}
