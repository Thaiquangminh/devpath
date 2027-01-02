using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;

namespace DevPath.Application.Leaderboard;

/// <summary>Ghi điểm đua top mỗi khi server chấm xong một bài test. Gọi sau khi lần thi đã lưu thành công, để nộp trùng không được cộng.</summary>
public sealed class ScoreBook(IScoreRepository scores, ICurrentUser user, TimeProvider clock)
{
    public const string Tech = "tech", English = "english";

    public Task QuizAsync(string topic, string quizId, int score, int total) => Add(Tech, $"quiz:{topic}:{quizId}", PointRules.OfQuiz(quizId), score, total);

    /// <summary>Đề thi thử lần nào cũng khác, nên mỗi chủ đề mỗi ngày tính như một bài.</summary>
    public Task MockAsync(string topic, int score, int total) =>
        Add(Tech, $"mock:{topic}:{Today}", (double)PointRules.Mock * Math.Min(total, PointRules.MockFullCount) / PointRules.MockFullCount, score, total);

    public Task QuickAsync(int score, int total) => Add(English, $"quick:{Today}", PointRules.Quick, score, total);

    public Task ToeicAsync(string test, string mode, int score, int total) => Add(English, $"toeic:{test}:{mode}", PointRules.OfToeic(mode), score, total);

    public Task IeltsAsync(string test, string mode, int score, int total) => Add(English, $"ielts:{test}:{mode}", PointRules.OfIelts(mode), score, total);

    private string Today => clock.GetUtcNow().ToString("yyyy-MM-dd");

    private async Task Add(string subject, string reference, double max, int score, int total)
    {
        if (total <= 0) return;
        var (first, repeat) = PointRules.Points(max, score, total);
        await scores.AddAsync(user.Id, subject, reference, score, total, first, repeat);
    }
}
