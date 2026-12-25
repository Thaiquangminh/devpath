namespace DevPath.Domain.Leaderboard;

/// <summary>Điểm đua top của một người trong một kỳ.</summary>
/// <param name="Tests">Số bài khác nhau đã làm.</param>
/// <param name="Accuracy">Tỉ lệ câu đúng (%) tính trên mọi lần làm trong kỳ.</param>
public record BoardRow(int UserId, string DisplayName, int AvatarVersion, int Points, int Tests, int Accuracy);
