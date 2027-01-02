using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Quizzes;

namespace DevPath.Application.Backup;

/// <summary>Sao lưu và khôi phục dữ liệu học của người đang đăng nhập (tiến độ, ghi chú, các lần thi, nhật ký, thẻ, highlight, lịch ôn câu hỏi, thi thử, từ vựng và kết quả tiếng Anh). Bài học thì tải về ở trang Bài học.</summary>
public sealed class BackupService(IUserDataRepository repository, QuestionIdUpgrade upgrade, ICurrentUser user) : IBackupService
{
    private const int MaxRows = 200_000;
    private const int MaxNoteLength = 5000, MaxId = 100;

    public Task<BackupData> ExportAsync() => repository.ExportAsync(user.Id);

    /// <returns>Số dòng đã khôi phục.</returns>
    public async Task<int> ImportAsync(BackupData data)
    {
        if (data is not { App: "devpath", Version: 1 } || data.Progress is null || data.Attempts is null || data.Activity is null)
            throw new BadRequestException("File không phải bản sao lưu của Miu.");
        var rows = data.Progress.Count + data.Attempts.Count + data.Activity.Count + (data.Cards?.Count ?? 0) + (data.Highlights?.Count ?? 0)
            + (data.Vocab?.Count ?? 0) + (data.EnglishLog?.Count ?? 0) + (data.EnglishTests?.Count ?? 0) + (data.Toeic?.Count ?? 0)
            + (data.ReviewCards?.Count ?? 0) + (data.MockAttempts?.Count ?? 0) + (data.EnglishMistakes?.Count ?? 0)
            + (data.Ielts?.Count ?? 0);
        if (rows > MaxRows) throw new BadRequestException("Bản sao lưu quá lớn.");
        if (!(All(data.Progress, p => Id(p.TopicId) && p.Note is { Length: <= MaxNoteLength })
            && All(data.Attempts, a => Id(a.TopicId) && Id(a.QuizId) && a.AttemptNo > 0 && a.Total > 0 && Score(a.Score, a.Total)
                && a.Answers is not null && (a.Wrong is null || a.Wrong.All(Id)))
            && All(data.Activity, a => Id(a.TopicId) && a.Kind is "theory" or "practice" or "quiz" && Id(a.Ref))
            && All(data.Cards, c => c.TopicId is { Length: <= MaxId } && Text(c.Front, 500) && Text(c.Back, 2000) && Box(c.Box) && (c.Memory is null || c.Memory.Length <= 60))
            && All(data.Highlights, h => Id(h.TopicId) && Text(h.Quote, 1000) && h.Color is "yellow" or "green" or "blue" or "pink")
            && All(data.Vocab, v => Text(v.Word, 60) && Text(v.Meaning, 300) && v.Pos is { Length: <= 20 } && v.Example is { Length: <= 300 }
                && v.Source is { Length: <= 20 } && Box(v.Box) && (v.Memory is null || v.Memory.Length <= 60))
            && All(data.EnglishLog, l => l.Kind is { Length: <= 20 } && l.Ref is { Length: <= 120 } && l.Score is >= 0 and <= 100)
            && All(data.EnglishTests, t => t.Seed > 0 && Score(t.Score, t.Total) && t.Seconds >= 0)
            && All(data.Toeic, t => t.Token is { Length: >= 8 and <= 64 } && t.TestId is { Length: > 0 and <= 60 } && ValidMode(t.Mode)
                && Score(t.Score, t.Total) && t.Seconds >= 0 && t.Parts is not null && t.Parts.All(p => p is not null) && t.Answers is { Count: <= 200 })
            && All(data.Ielts, t => t.Token is { Length: >= 8 and <= 64 } && t.TestId is { Length: > 0 and <= 60 }
                && DevPath.Application.English.Ielts.IeltsKinds.ValidMode(t.Mode)
                && Score(t.Score, t.Total) && t.Seconds >= 0 && t.Answers is { Count: <= 100 } && t.Answers.Values.All(a => a is { Length: <= 200 }))
            && All(data.ReviewCards, c => Id(c.TopicId) && Id(c.QuestionId) && Box(c.Box) && (c.Memory is null || c.Memory.Length <= 60))
            && All(data.EnglishMistakes, m => m.Source is { Length: > 0 and <= 20 } && Id(m.Ref) && Box(m.Box) && m.WrongCount >= 0 && (m.Memory is null || m.Memory.Length <= 60))
            && All(data.MockAttempts, m => Id(m.TopicId) && Score(m.Score, m.Total) && m.Seconds >= 0
                && m.ByWeek is { Count: <= 200 } && m.ByWeek.All(w => w is { Title.Length: <= 200 }))))
            throw new BadRequestException("Bản sao lưu bị hỏng hoặc đã bị sửa sai.");
        if (data.Toeic?.GroupBy(t => t.Token).Any(g => g.Count() > 1) == true
            || data.Ielts?.GroupBy(t => t.Token).Any(g => g.Count() > 1) == true
            || data.Progress.GroupBy(p => (p.TopicId, p.Day)).Any(g => g.Count() > 1)
            || data.Attempts.GroupBy(a => (a.TopicId, a.QuizId, a.AttemptNo)).Any(g => g.Count() > 1))
            throw new BadRequestException("Bản sao lưu có dữ liệu trùng.");

        await repository.ImportAsync(user.Id, data);
        await upgrade.RunAsync();   // file của bản cũ còn dùng mã câu hỏi kiểu cũ
        return rows;
    }

    // Phần tử null lọt qua được kiểu dữ liệu của C# vì file do người dùng gửi lên
    private static bool All<T>(List<T>? items, Func<T, bool> valid) where T : class => items is null || items.All(x => x is not null && valid(x));

    private static bool Id(string? value) => value is { Length: > 0 and <= MaxId };

    private static bool Text(string? value, int max) => !string.IsNullOrWhiteSpace(value) && value.Length <= max;

    private static bool Box(int? box) => box is null or (>= 0 and <= 6);

    private static bool Score(int score, int total) => score >= 0 && score <= total;

    private static bool ValidMode(string? mode) =>
        mode is "full" or "listening" or "reading" || mode is { Length: 5 } && mode.StartsWith("part") && mode[4] is >= '1' and <= '7';

    public Task ResetTopicAsync(string topicId) => repository.ResetTopicAsync(user.Id, topicId);
}
