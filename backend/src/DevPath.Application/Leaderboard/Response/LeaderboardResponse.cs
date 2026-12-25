namespace DevPath.Application.Leaderboard.Response;

public record LeaderResponse(int Rank, int UserId, string DisplayName, int Avatar, int Points, int Tests, int Accuracy, bool IsMe);

/// <param name="EndsAt">Lúc kỳ này kết thúc; null với bảng "mọi lúc".</param>
/// <param name="Players">Số người có điểm trong kỳ.</param>
/// <param name="Me">Hạng của tôi, kể cả khi nằm ngoài danh sách; null nếu chưa có điểm.</param>
/// <param name="Previous">Ba người đứng đầu kỳ trước.</param>
public record LeaderboardResponse(DateTime? EndsAt, int Players, List<LeaderResponse> Entries, LeaderResponse? Me, List<LeaderResponse> Previous);
