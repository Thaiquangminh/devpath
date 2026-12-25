namespace DevPath.Domain.Auth;

/// <param name="Email">Chữ thường, có thể null. Chỉ dùng để đăng nhập và lấy lại mật khẩu khi đã xác minh.</param>
/// <param name="AvatarVersion">0: chưa có ảnh. Tăng mỗi lần đổi ảnh để trình duyệt không dùng ảnh cũ đã nhớ.</param>
public record User(int Id, string Username, string DisplayName, string PasswordHash, bool IsAdmin, int SessionStamp, DateTime CreatedAt,
    string? Email = null, DateTime? EmailVerifiedAt = null, string Bio = "", int AvatarVersion = 0)
{
    public bool EmailVerified => Email is not null && EmailVerifiedAt is not null;
}
