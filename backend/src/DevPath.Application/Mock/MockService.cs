using System.Text.Json;
using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Leaderboard;
using DevPath.Application.Learning;
using DevPath.Application.Mock.Request;
using DevPath.Application.Mock.Response;
using DevPath.Application.Quizzes.Response;
using DevPath.Application.Study;
using DevPath.Domain.Catalog;

namespace DevPath.Application.Mock;

/// <summary>Thi thử: đề ngẫu nhiên từ các tuần đã học xong, có đồng hồ, chấm theo từng tuần để thấy chỗ yếu. Không ảnh hưởng lộ trình.</summary>
public sealed class MockService(ITopicCatalog catalog, ILearningStateService learning, IMockRepository repository,
    IReviewCardRepository cards, ICurrentUser user, ScoreBook book) : IMockService
{
    public const int MinCount = 5, MaxCount = 60;

    public async Task<MockOptionsResponse> GetOptionsAsync(string topicId)
    {
        var topic = catalog.GetReady(topicId);
        var weeks = (await LearnedWeeksAsync(topic)).Select(w => new MockWeekResponse(w.Number, w.Title, w.Quiz.Count)).ToList();
        return new MockOptionsResponse(weeks, await repository.GetRecentAsync(user.Id, topic.Id, 10));
    }

    public async Task<MockStartResponse> StartAsync(string topicId, StartMockRequest request)
    {
        var (topic, weeks, count) = await ValidateAsync(topicId, request.Weeks, request.Count);
        var seed = Random.Shared.Next();
        var questions = MockBuilder.Build(topic, weeks, count, seed);
        // Khoảng 1,5 phút mỗi câu, ít nhất 5 phút
        return new MockStartResponse(seed, Math.Max(5, (int)Math.Ceiling(questions.Count * 1.5)),
            questions.Select(x => new QuestionResponse(x.Question.Source.Id, x.Question.Source.Text, x.Question.Options, x.Question.Source.Body)).ToList());
    }

    public async Task<MockResultResponse> SubmitAsync(string topicId, SubmitMockRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var (topic, weeks, count) = await ValidateAsync(topicId, request.Weeks, request.Count);
        var answers = request.Answers ?? new();
        var built = MockBuilder.Build(topic, weeks, count, request.Seed);
        var results = built.Select(x => new AnswerResultResponse(x.Question.Source.Id,
            answers.TryGetValue(x.Question.Source.Id, out var chosen) ? chosen : -1, x.Question.Correct, x.Question.Source.Explain)).ToList();
        var score = results.Count(r => r.Chosen == r.Correct);

        var titles = topic.Weeks.ToDictionary(w => w.Number, w => w.Title);
        var byWeek = built.Select((x, i) => (x.Week, Right: results[i].Chosen == results[i].Correct))
            .GroupBy(x => x.Week).OrderBy(g => g.Key)
            .Select(g => new MockWeekScore(g.Key, titles.GetValueOrDefault(g.Key, ""), g.Count(x => x.Right), g.Count())).ToList();

        var seconds = Math.Clamp(request.Seconds, 0, 6 * 3600);
        if (!await repository.AddAsync(user.Id, topic.Id, request.Seed, score, results.Count, seconds, JsonSerializer.Serialize(byWeek)))
            throw new ConflictException("Đề này đã được nộp.");
        await book.MockAsync(topic.Id, score, results.Count);

        // Câu làm sai vào lịch ôn ngay hôm nay, để trang Ôn tập nhắc lại
        await cards.SaveWrongAsync(user.Id, topic.Id, results.Where(r => r.Chosen != r.Correct).Select(r => r.Id).ToList(), today);

        var allowed = (int)Math.Ceiling(results.Count * 1.5) * 60;
        return new MockResultResponse(score, results.Count, results.Count == 0 ? 0 : (int)Math.Round(score * 100.0 / results.Count),
            seconds > Math.Max(5 * 60, allowed) + 30, byWeek, results);
    }

    private async Task<(Topic, List<int>, int)> ValidateAsync(string topicId, List<int>? requested, int count)
    {
        var topic = catalog.GetReady(topicId);
        var learned = (await LearnedWeeksAsync(topic)).Select(w => w.Number).ToHashSet();
        var weeks = (requested ?? []).Distinct().ToList();
        if (weeks.Count == 0) throw new BadRequestException("Hãy chọn ít nhất một tuần.");
        if (weeks.Any(w => !learned.Contains(w))) throw new LockedException();
        var available = topic.Weeks.Where(w => weeks.Contains(w.Number)).Sum(w => w.Quiz.Count);
        if (available == 0) throw new BadRequestException("Các tuần đã chọn chưa có câu hỏi.");
        return (topic, weeks, Math.Min(Math.Clamp(count, MinCount, MaxCount), available));
    }

    /// <summary>Tuần đã học xong mọi bài và có câu hỏi: chỉ thi thử phần đã học, không lộ câu của tuần chưa mở.</summary>
    private async Task<List<Week>> LearnedWeeksAsync(Topic topic)
    {
        var done = (await learning.GetAsync(topic)).LearnedWeeks();
        return topic.Weeks.Where(w => done.Contains(w.Number) && w.Quiz.Count > 0).OrderBy(w => w.Number).ToList();
    }
}
