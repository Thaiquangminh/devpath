using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Quizzes.Request;
using DevPath.Api.Application.Quizzes.Response;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Quizzes;

public sealed class QuizService(ITopicCatalog catalog, ILearningStateService learning, IQuizAttemptRepository attemptRepository)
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

        if (!await attemptRepository.AddAsync(topic.Id, quizId, request.AttemptNo, score, results.Count, passed, answers))
            throw new ConflictException("Đề này đã được nộp.");
        return new QuizResultResponse(score, results.Count, passed, results);
    }

    private static Node FindQuizNode(LearningState state, string quizId) =>
        state.Nodes.FirstOrDefault(n => n.Id == quizId && n.Type != "day") ?? throw new NotFoundException();

    // Thi vượt: chỉ áp dụng cho test tuần của tuần đang học dở.
    private static bool CanTestOut(List<Node> nodes, Node node) =>
        node.Type == "week" && node.Status == "locked" && nodes.FirstOrDefault(n => n.Status != "done")?.Week == node.Week;

    private static int PassPercent(Node node) => node.Status == "locked" ? QuizBuilder.TestOutPass : QuizBuilder.WeekPass;
}
