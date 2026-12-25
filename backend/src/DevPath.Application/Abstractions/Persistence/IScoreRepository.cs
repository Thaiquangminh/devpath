using DevPath.Domain.Leaderboard;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Sổ điểm đua top. Chỉ ghi lúc server chấm bài; khôi phục bản sao lưu không đụng tới, nên không tự thêm điểm được.</summary>
public interface IScoreRepository
{
    /// <summary>Ghi một lần làm bài. Đã từng làm bài <paramref name="reference"/> thì tính <paramref name="repeatPoints"/> thay cho <paramref name="points"/>.</summary>
    Task AddAsync(int user, string subject, string reference, int score, int total, int points, int repeatPoints);

    /// <summary>Mọi người có điểm trong khoảng [since, until), cao trước. Mỗi bài chỉ tính lần cao nhất.</summary>
    /// <param name="subject">tech, english hoặc rỗng (cả hai).</param>
    Task<List<BoardRow>> RankAsync(DateTime since, DateTime until, string subject);
}
