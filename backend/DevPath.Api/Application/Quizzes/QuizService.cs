using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Quizzes;

public sealed class QuizService(ITopicCatalog catalog, ILearningStateService learning, IQuizAttemptRepository attemptRepository, IReviewCardRepository cards, ICurrentUser user)
    : IQuizService
{
    public async Task<QuizResponse> GetAsync(string topicId, string quizId)
    {
        var topic = catalog.GetReady(topicId);
        var state = await learning.GetAsync(topic);
        var node = FindQuizNode(state, quizId);
        var testOut = CanTestOut(state.Nodes, node);
        if (node.Status == "locked" && !testOut) throw new LockedException();

        var attemptNo = state.Attempts.Count(a => a.QuizId == quizId) + 1;
        var exam = node.Type is "big" or "final" ? topic.Weeks.First(w => w.Number == node.Week).Exam : null;
        var questions = QuizBuilder.Build(topic, quizId, attemptNo)
            .Select(q => new QuestionResponse(q.Source.Id, q.Source.Text, q.Options))
            .ToList();
        return new QuizResponse(exam?.Title ?? node.Title, attemptNo, node.Status == "locked", PassPercent(node),
            node.Status == "done", exam, questions, state.Attempts.Where(a => a.QuizId == quizId).ToList());
    }

    public async Task<QuizResultResponse> SubmitAsync(string topicId, string quizId, SubmitQuizRequest request)
    {
        var topic = catalog.GetReady(topicId);
        var state = await learning.GetAsync(topic);
        var node = FindQuizNode(state, quizId);
        if (node.Status == "locked" && !CanTestOut(state.Nodes, node)) throw new LockedException();
        if (request.AttemptNo != state.Attempts.Count(a => a.QuizId == quizId) + 1)
            throw new ConflictException("Đề này đã được nộp. Hãy tải lại đề mới.");

        var answers = request.Answers ?? new();
        var results = QuizBuilder.Build(topic, quizId, request.AttemptNo)
            .Select(q => new AnswerResultResponse(q.Source.Id,
                answers.TryGetValue(q.Source.Id, out var chosen) ? chosen : -1, q.Correct, q.Source.Explain))
            .ToList();
        var score = results.Count(r => r.Chosen == r.Correct);
        var passed = score * 100 >= PassPercent(node) * results.Count;

        if (!await attemptRepository.AddAsync(user.Id, topic.Id, quizId, request.AttemptNo, score, results.Count, passed, answers))
            throw new ConflictException("Đề này đã được nộp.");
        return new QuizResultResponse(score, results.Count, passed, results);
    }

    public async Task<List<ReviewQuestionResponse>> GetReviewAsync(string topicId)
    {
        var topic = catalog.GetReady(topicId);
        return await ReviewPoolAsync(topic);
    }

    public async Task<ReviewAnswerResponse> AnswerReviewAsync(string topicId, string questionId, ReviewAnswerRequest request)
    {
        // Ngày theo giờ máy người dùng; chỉ nhận lệch tối đa một ngày so với giờ UTC của server
        var utcToday = DateOnly.FromDateTime(DateTime.UtcNow);
        if (request.Today < utcToday.AddDays(-1) || request.Today > utcToday.AddDays(1))
            throw new BadRequestException("Ngày không hợp lệ. Hãy kiểm tra đồng hồ máy tính.");
        var topic = catalog.GetReady(topicId);
        var question = (await ReviewPoolAsync(topic)).FirstOrDefault(q => q.Id == questionId) ?? throw new NotFoundException();
        var (box, due) = Spaced.Next(question.Box, request.Correct, request.Today);
        await cards.SaveAsync(user.Id, topic.Id, questionId, box, due);
        return new ReviewAnswerResponse(box, due);
    }

    public async Task<List<ReviewSummaryResponse>> GetReviewSummaryAsync(DateOnly today)
    {
        var result = new List<ReviewSummaryResponse>();
        foreach (var topic in catalog.All.Where(t => t.Status == "ready"))
        {
            var pool = await ReviewPoolAsync(topic);
            var due = pool.Count(q => q.Due is { } d && d <= today);
            var fresh = pool.Count(q => q.Due is null);
            if (due + fresh > 0) result.Add(new ReviewSummaryResponse(topic.Id, topic.Title, due, fresh));
        }
        return result;
    }

    private async Task<List<ReviewQuestionResponse>> ReviewPoolAsync(Models.Catalog.Topic topic)
    {
        var state = await learning.GetAsync(topic);
        var spaced = await cards.GetAsync(user.Id, topic.Id);
        var questions = topic.Weeks.SelectMany(w => w.Quiz.Select(q => (Week: w.Number, Question: q))).ToDictionary(x => x.Question.Id);

        // Chấm lại từng lần thi cũ (đề dựng lại được từ số lần thi) để biết câu nào sai
        var wrong = new Dictionary<string, int>();
        var lastWrong = new Dictionary<string, bool>();
        foreach (var (quizId, attemptNo, answers) in await attemptRepository.GetAnswersAsync(user.Id, topic.Id))
        {
            if (!state.Nodes.Any(n => n.Id == quizId && n.Type != "day")) continue;   // test không còn trong lộ trình
            foreach (var q in QuizBuilder.Build(topic, quizId, attemptNo))
            {
                var bad = !answers.TryGetValue(q.Source.Id, out var chosen) || chosen != q.Correct;
                if (bad) wrong[q.Source.Id] = wrong.GetValueOrDefault(q.Source.Id) + 1;
                lastWrong[q.Source.Id] = bad;
            }
        }

        // Tuần đã học xong mọi bài thì được ôn cả tuần
        var learned = state.Nodes.Where(n => n.Type == "day").GroupBy(n => n.Week)
            .Where(g => g.All(n => n.Status == "done")).Select(g => g.Key).ToHashSet();
        return questions.Values
            .Where(x => learned.Contains(x.Week) || lastWrong.ContainsKey(x.Question.Id))
            .Select(x => new ReviewQuestionResponse(x.Question.Id, x.Week, x.Question.Text, x.Question.Options, x.Question.Correct,
                x.Question.Explain, wrong.GetValueOrDefault(x.Question.Id), lastWrong.GetValueOrDefault(x.Question.Id),
                spaced.TryGetValue(x.Question.Id, out var c) ? c.Box : null, spaced.TryGetValue(x.Question.Id, out var d) ? d.Due : null))
            .ToList();
    }

    private static Node FindQuizNode(LearningState state, string quizId) =>
        state.Nodes.FirstOrDefault(n => n.Id == quizId && n.Type != "day") ?? throw new NotFoundException();

    // Thi vượt: chỉ áp dụng cho test tuần của tuần đang học dở.
    private static bool CanTestOut(List<Node> nodes, Node node) =>
        node.Type == "week" && node.Status == "locked" && nodes.FirstOrDefault(n => n.Status != "done")?.Week == node.Week;

    private static int PassPercent(Node node) => node.Status == "locked" ? QuizBuilder.TestOutPass : QuizBuilder.WeekPass;
}
