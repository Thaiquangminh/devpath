namespace DevPath.Api.Models.Backup;

/// <summary>Toàn bộ dữ liệu học (không gồm bài học): tiến độ, các lần thi, nhật ký học.</summary>
public record BackupData(string App, int Version, DateTime ExportedAt,
    List<BackupProgress> Progress, List<BackupAttempt> Attempts, List<BackupActivity> Activity);

public record BackupProgress(string TopicId, int Day, bool Theory, bool Practice, string Note, bool Bookmarked, DateTime UpdatedAt);

public record BackupAttempt(string TopicId, string QuizId, int AttemptNo, int Score, int Total, bool Passed,
    Dictionary<string, int> Answers, DateTime CreatedAt);

public record BackupActivity(string TopicId, string Kind, string Ref, DateTime CreatedAt);
