using DevPath.Api.Models.Backup;

namespace DevPath.Api.Application.Backup;

public interface IBackupService
{
    Task<BackupData> ExportAsync();
    Task<int> ImportAsync(BackupData data);
    Task ResetTopicAsync(string topicId);
}
