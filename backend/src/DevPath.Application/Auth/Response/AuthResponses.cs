namespace DevPath.Application.Auth.Response;

/// <summary>Thông tin của chính người đang đăng nhập (có email, nên không trả cho người khác).</summary>
/// <param name="Avatar">Phiên bản ảnh đại diện, 0 là chưa có.</param>
public record UserResponse(int Id, string Username, string DisplayName, bool IsAdmin, DateTime CreatedAt,
    string? Email, bool EmailVerified, string Bio, int Avatar);

/// <param name="HasUsers">false: chưa ai đăng ký, người đăng ký đầu tiên sẽ là admin và nhận dữ liệu học có sẵn.</param>
/// <param name="CanRegister">false: quản trị viên đã tắt đăng ký (Auth:AllowRegister).</param>
/// <param name="CanEmail">false: máy chủ chưa cấu hình gửi email, nên không xác minh và không tự lấy lại mật khẩu được.</param>
public record AuthStateResponse(UserResponse? User, bool HasUsers, bool CanRegister, bool CanEmail);
