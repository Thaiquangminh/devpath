namespace DevPath.Domain.Social;

/// <summary>Một người dùng nhìn từ phía người đang hỏi ("tôi").</summary>
/// <param name="Following">Tôi đang theo dõi người này.</param>
/// <param name="FollowsMe">Người này đang theo dõi tôi.</param>
/// <param name="Blocked">Tôi đã chặn người này.</param>
/// <param name="BlockedMe">Người này đã chặn tôi.</param>
public record Person(int Id, string DisplayName, string Bio, int Avatar, bool Following, bool FollowsMe, bool Blocked, bool BlockedMe, int Followers);

/// <summary>Các danh sách ở trang Cộng đồng.</summary>
public enum PeopleList { Discover, Following, Followers, Blocked }
