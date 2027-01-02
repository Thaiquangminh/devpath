using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Leaderboard;
using DevPath.Application.Learning;
using DevPath.Application.Quizzes.Request;
using DevPath.Application.Quizzes.Response;
using DevPath.Application.Study;
using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Quizzes;

public sealed class QuizService(ITopicCatalog catalog, ILearningStateService learning, IQuizAttemptRepository attemptRepository, IReviewCardRepository cards, ICurrentUser user, ScoreBook book)
    : IQuizService
{
    public async Task<QuizResponse> GetAsync(string topicId, string quizId)
    {
        var topic = catalog.GetReady(topicId);
        var state = await learning.GetAsync(topic);
        var node = FindQuizNode(topic, state, quizId);
        var testOut = CanTestOut(state.Nodes, node);
        if (node.Status == "locked" && !testOut) throw new LockedException();

        var attemptNo = state.NextAttempt(quizId);
        var exam = node.Type is "big" or "final" ? topic.Weeks.First(w => w.Number == node.Week).Exam : null;
        var questions = QuizBuilder.Build(topic, quizId, attemptNo)
            .Select(q => new QuestionResponse(q.Source.Id, q.Source.Text, q.Options, q.Source.Body))
            .ToList();
        var history = state.Attempts.Where(a => a.QuizId == quizId).ToList();
        // Ngày "đã xong" là do tick, không phải do làm trắc nghiệm, nên phải nhìn vào các lần làm
        var done = node.Type == "day" ? history.Any(a => a.Passed) : node.Status == "done";
        var title = node.Type == "day" ? $"Trắc nghiệm ngày {node.Day}: {node.Title}" : exam?.Title ?? node.Title;
        return new QuizResponse(title, attemptNo, node.Status == "locked", PassPercent(node), done, exam, questions, history);
    }

    public async Task<QuizResultResponse> SubmitAsync(string topicId, string quizId, SubmitQuizRequest request)
    {
        var topic = catalog.GetReady(topicId);
        var state = await learning.GetAsync(topic);
        var node = FindQuizNode(topic, state, quizId);
        if (node.Status == "locked" && !CanTestOut(state.Nodes, node)) throw new LockedException();
        if (request.AttemptNo != state.NextAttempt(quizId))
            throw new ConflictException("Đề này đã được nộp. Hãy tải lại đề mới.");

        var quiz = QuizBuilder.Build(topic, quizId, request.AttemptNo);
        var ids = quiz.Select(q => q.Source.Id).ToHashSet();
        // Chỉ giữ đáp án của câu có trong đề
        var answers = (request.Answers ?? new()).Where(a => ids.Contains(a.Key)).ToDictionary(a => a.Key, a => a.Value);
        var results = quiz.Select(q => new AnswerResultResponse(q.Source.Id,
                answers.TryGetValue(q.Source.Id, out var chosen) ? chosen : -1, q.Correct, q.Source.Explain))
            .ToList();
        var score = results.Count(r => r.Chosen == r.Correct);
        var passed = score * 100 >= PassPercent(node) * results.Count;

        if (!await attemptRepository.AddAsync(user.Id, topic.Id, quizId, request.AttemptNo, score, results.Count, passed, answers, QuestionIdUpgrade.Wrong(quiz, answers)))
            throw new ConflictException("Đề này đã được nộp.");
        await book.QuizAsync(topic.Id, quizId, score, results.Count);
        return new QuizResultResponse(score, results.Count, passed, results);
    }

    public async Task<List<ReviewQuestionResponse>> GetReviewAsync(string topicId)
    {
        var topic = catalog.GetReady(topicId);
        return ReviewPool(topic, await learning.GetAsync(topic), await attemptRepository.GetResultsAsync(user.Id, topic.Id), await cards.GetAsync(user.Id, topic.Id));
    }

    public async Task<ReviewAnswerResponse> AnswerReviewAsync(string topicId, string questionId, ReviewAnswerRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var question = (await GetReviewAsync(topicId)).FirstOrDefault(q => q.Id == questionId) ?? throw new NotFoundException();
        var state = (await cards.GetAsync(user.Id, topicId)).FirstOrDefault(c => c.QuestionId == questionId)?.Memory;
        var (box, due, memory) = Spaced.Next(question.Box, state, request.Correct, today);
        await cards.SaveAsync(user.Id, topicId, questionId, box, due, request.Correct, memory);
        return new ReviewAnswerResponse(box, due);
    }

    public async Task<List<ReviewSummaryResponse>> GetReviewSummaryAsync(DateOnly today)
    {
        var result = new List<ReviewSummaryResponse>();
        foreach (var (topic, pool) in await ReviewPoolsAsync())
        {
            var due = pool.Count(q => q.Due is { } d && d <= today);
            var fresh = pool.Count(q => q.Due is null);
            if (due + fresh > 0) result.Add(new ReviewSummaryResponse(topic.Id, topic.Title, due, fresh));
        }
        return result;
    }

    public async Task<List<MistakeResponse>> GetMistakesAsync()
    {
        var result = new List<MistakeResponse>();
        foreach (var (topic, pool) in await ReviewPoolsAsync())
            // Câu sai khi ôn hoặc thi thử không nằm trong lịch sử các bài test nên Wrong = 0
            result.AddRange(pool.Where(q => q.Wrong > 0 || q.StillWrong)
                .Select(q => new MistakeResponse(topic.Id, topic.Title, q with { Wrong = Math.Max(1, q.Wrong) })));
        return result.OrderByDescending(m => m.Question.StillWrong).ThenByDescending(m => m.Question.Wrong).ToList();
    }

    /// <summary>Câu hỏi để ôn của mọi chủ đề, dữ liệu lấy một lượt thay vì hỏi database từng chủ đề.</summary>
    private async Task<List<(Topic Topic, List<ReviewQuestionResponse> Pool)>> ReviewPoolsAsync()
    {
        var states = await learning.GetAllAsync();
        var results = (await attemptRepository.GetResultsAsync(user.Id)).ToLookup(a => a.TopicId);
        var spaced = (await cards.GetAsync(user.Id)).ToLookup(c => c.TopicId);
        return catalog.All.Where(t => states.ContainsKey(t.Id))
            .Select(t => (t, ReviewPool(t, states[t.Id], results[t.Id], spaced[t.Id]))).ToList();
    }

    private static List<ReviewQuestionResponse> ReviewPool(Topic topic, LearningState state, IEnumerable<AttemptResult> attempts, IEnumerable<ReviewCard> cards)
    {
        var wrong = new Dictionary<string, int>();
        var last = new Dictionary<string, (bool Wrong, DateTime At)>();   // lần thi gần nhất có câu này
        foreach (var a in attempts)
        {
            foreach (var id in a.Answered) last[id] = (false, a.CreatedAt);
            foreach (var id in a.Wrong)
            {
                last[id] = (true, a.CreatedAt);
                wrong[id] = wrong.GetValueOrDefault(id) + 1;
            }
        }
        var spaced = cards.ToDictionary(c => c.QuestionId);

        // Tuần đã học xong mọi bài thì được ôn cả tuần; ngoài ra là các câu đã gặp khi thi
        var learned = state.LearnedWeeks();
        return topic.Weeks.SelectMany(w => w.Quiz.Select(q => (Week: w.Number, Q: q)))
            .Where(x => learned.Contains(x.Week) || last.ContainsKey(x.Q.Id))
            .Select(x =>
            {
                var card = spaced.GetValueOrDefault(x.Q.Id);
                return new ReviewQuestionResponse(x.Q.Id, x.Week, x.Q.Text, x.Q.Options, x.Q.Correct, x.Q.Explain,
                    wrong.GetValueOrDefault(x.Q.Id), StillWrong(last.TryGetValue(x.Q.Id, out var l) ? l : null, card), card?.Box, card?.Due, x.Q.Body);
            })
            .ToList();
    }

    /// <summary>Lần gặp gần nhất, dù là thi hay ôn, vẫn sai.</summary>
    private static bool StillWrong((bool Wrong, DateTime At)? attempt, ReviewCard? card)
    {
        if (card is null || attempt?.At > card.ReviewedAt) return attempt?.Wrong ?? false;
        // Dữ liệu cũ không ghi đúng/sai: hộp trên 0 chắc chắn là đúng, hộp 0 thì theo lần thi (không có lần thi là câu sai khi thi thử)
        return card.LastCorrect is { } correct ? !correct : card.Box == 0 && (attempt?.Wrong ?? true);
    }

    /// <summary>Chặng có bài test: tuần, lớn, cuối khóa, và ngày nào có trắc nghiệm riêng.</summary>
    private static Node FindQuizNode(Topic topic, LearningState state, string quizId) =>
        state.Nodes.FirstOrDefault(n => n.Id == quizId && (n.Type != "day" || topic.Weeks.SelectMany(w => w.Days).Any(d => d.Number == n.Day && d.Quiz.Count > 0)))
        ?? throw new NotFoundException();

    // Thi vượt: chỉ áp dụng cho test tuần của tuần đang học dở.
    private static bool CanTestOut(List<Node> nodes, Node node) =>
        node.Type == "week" && node.Status == "locked" && nodes.FirstOrDefault(n => n.Status != "done")?.Week == node.Week;

    private static int PassPercent(Node node) => node.Status == "locked" ? QuizBuilder.TestOutPass : QuizBuilder.WeekPass;
}
