namespace DevPath.Api.Application.Auth.Response;

public record UserResponse(int Id, string Username, string DisplayName, bool IsAdmin, DateTime CreatedAt);

/// <param name="HasUsers">false: chưa ai đăng ký, người đăng ký đầu tiên sẽ là admin và nhận dữ liệu học có sẵn.</param>
/// <param name="CanRegister">false: quản trị viên đã tắt đăng ký (Auth:AllowRegister).</param>
public record AuthStateResponse(UserResponse? User, bool HasUsers, bool CanRegister);
