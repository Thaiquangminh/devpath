using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Library;
using DevPath.Application.Quizzes;
using DevPath.Domain.Catalog;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

/// <summary>Chuyển lịch sử thi của bản cũ (mã câu theo vị trí) sang mã theo nội dung.</summary>
public class QuestionIdUpgradeTests
{
    private readonly Topic topic = ContentLoader.LoadTopic(Sample.TopicId, Sample.Files());

    [Fact]
    public async Task Cham_lai_lan_thi_cu_va_doi_ma_cau()
    {
        // Bản cũ dựng đề giống hệt, chỉ khác mã câu
        var quiz = QuizBuilder.Build(topic, "week-1", 1).Take(10).ToList();   // hồi đó đề tuần có 10 câu
        string Old(string id) => $"w1-{topic.Weeks[0].Quiz.FindIndex(q => q.Id == id) + 1}";
        var answers = quiz.Take(9).Select((q, i) => (Id: Old(q.Source.Id), Choice: i < 6 ? q.Correct : (q.Correct + 1) % 4)).ToDictionary(x => x.Id, x => x.Choice);
        var repository = new Fake(new OldAttempt(5, topic.Id, "week-1", 1, answers, 10));
        await new QuestionIdUpgrade(new One(topic), repository).RunAsync();

        var (id, saved, wrong) = Assert.Single(repository.Saved);
        Assert.Equal(5, id);
        Assert.Equal(quiz.Take(9).Select(q => q.Source.Id).Order(), saved.Keys.Order());
        Assert.Equal(quiz.Skip(6).Select(q => q.Source.Id).Order(), wrong.Order());   // 3 câu sai và 1 câu bỏ trống
        Assert.Contains((topic.Id, "w1-1", topic.Weeks[0].Quiz[0].Id), repository.Renamed);
        Assert.Equal(120, repository.Renamed.Count);
    }

    [Fact]
    public async Task Bai_test_khong_con_trong_chu_de_thi_de_nguyen()
    {
        var repository = new Fake(new OldAttempt(1, topic.Id, "week-9", 1, new(), 10), new OldAttempt(2, topic.Id, "linh-tinh", 1, new(), 10));
        await new QuestionIdUpgrade(new One(topic), repository).RunAsync();
        Assert.Empty(repository.Saved);
    }

    private sealed class One(Topic topic) : ITopicCatalog
    {
        public IReadOnlyList<Topic> All => [topic];
        public Topic GetReady(string id) => throw new NotFoundException();
        public Task ReloadAsync() => Task.CompletedTask;
    }

    private sealed class Fake(params OldAttempt[] old) : IQuestionIdRepository
    {
        public IReadOnlyList<(long Id, Dictionary<string, int> Answers, List<string> Wrong)> Saved { get; private set; } = [];
        public IReadOnlyList<(string Topic, string Old, string New)> Renamed { get; private set; } = [];
        public Task<List<OldAttempt>> GetOldAttemptsAsync(string[] topics) => Task.FromResult(old.ToList());
        public Task SaveAsync(IReadOnlyList<(long Id, Dictionary<string, int> Answers, List<string> Wrong)> attempts, IReadOnlyList<(string Topic, string Old, string New)> renamed)
        {
            (Saved, Renamed) = (attempts, renamed);
            return Task.CompletedTask;
        }
    }
}
