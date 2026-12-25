namespace DevPath.Application.Backup;

public interface IBackupService
{
    Task<BackupData> ExportAsync();
    Task<int> ImportAsync(BackupData data);
    Task ResetTopicAsync(string topicId);
}
