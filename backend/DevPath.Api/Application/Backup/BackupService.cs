using DevPath.Api.Application.Auth;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Backup;

namespace DevPath.Api.Application.Backup;

/// <summary>Sao lưu và khôi phục dữ liệu học của người đang đăng nhập (tiến độ, ghi chú, các lần thi, nhật ký). Bài học thì tải về ở trang Bài học.</summary>
public sealed class BackupService(IUserDataRepository repository, ICurrentUser user) : IBackupService
{
    private const int MaxRows = 200_000;
    private const int MaxNoteLength = 5000;

    public Task<BackupData> ExportAsync() => repository.ExportAsync(user.Id);

    /// <returns>Số dòng đã khôi phục.</returns>
    public async Task<int> ImportAsync(BackupData data)
    {
        if (data is not { App: "devpath", Version: 1 } || data.Progress is null || data.Attempts is null || data.Activity is null)
            throw new BadRequestException("File không phải bản sao lưu của DevPath.");
        var rows = data.Progress.Count + data.Attempts.Count + data.Activity.Count;
        if (rows > MaxRows) throw new BadRequestException("Bản sao lưu quá lớn.");
        if (data.Progress.Any(p => p.TopicId is null || p.Note is null || p.Note.Length > MaxNoteLength)
            || data.Attempts.Any(a => a.TopicId is null || a.QuizId is null || a.Answers is null || a.Total < 0 || a.Score < 0 || a.Score > a.Total)
            || data.Activity.Any(a => a.TopicId is null || a.Kind is not ("theory" or "practice" or "quiz") || a.Ref is null))
            throw new BadRequestException("Bản sao lưu bị hỏng hoặc đã bị sửa sai.");
        if (data.Progress.GroupBy(p => (p.TopicId, p.Day)).Any(g => g.Count() > 1)
            || data.Attempts.GroupBy(a => (a.TopicId, a.QuizId, a.AttemptNo)).Any(g => g.Count() > 1))
            throw new BadRequestException("Bản sao lưu có dữ liệu trùng.");

        await repository.ImportAsync(user.Id, data);
        return rows;
    }

    public Task ResetTopicAsync(string topicId) => repository.ResetTopicAsync(user.Id, topicId);
}
