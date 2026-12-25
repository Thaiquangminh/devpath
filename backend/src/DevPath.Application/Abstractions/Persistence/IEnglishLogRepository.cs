using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Nhật ký học tiếng Anh (bảng english_log): mỗi lần ôn từ, đọc, làm bài, nói chuyện là một dòng.</summary>
public interface IEnglishLogRepository
{
    /// <summary>Số việc mỗi ngày (theo giờ người dùng: UTC trừ <paramref name="offsetMinutes"/>) và điểm gần đây của từng loại, gộp sẵn trong SQL.</summary>
    Task<LogDigest> GetDigestAsync(int user, DateTime since, int offsetMinutes);
    /// <summary>Điểm tốt nhất và số lần làm của từng mục (bài đọc, chủ điểm, bộ câu).</summary>
    Task<BestScores> GetBestAsync(int user, params string[] kinds);
    Task LogAsync(int user, string kind, string reference, int score);
}
