using DevPath.Application.Backup;
using DevPath.Domain.Learning;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Dữ liệu học của một người, gộp mọi chủ đề: nhật ký học, sao lưu, xóa tiến độ.</summary>
public interface IUserDataRepository
{
    Task<List<Activity>> GetActivityAsync(int user);

    Task<BackupData> ExportAsync(int user);

    /// <summary>Thay toàn bộ dữ liệu học của người này bằng bản sao lưu, trong một giao dịch.</summary>
    Task ImportAsync(int user, BackupData data);

    /// <summary>Xóa tiến độ, các lần thi và nhật ký của một chủ đề.</summary>
    Task ResetTopicAsync(int user, string topicId);
}
