namespace DevPath.Api.Application.Auth.Response;

public record UserResponse(int Id, string Username, string DisplayName, bool IsAdmin, DateTime CreatedAt);

/// <param name="HasUsers">false: chưa ai đăng ký, người đăng ký đầu tiên sẽ là admin và nhận dữ liệu học có sẵn.</param>
public record AuthStateResponse(UserResponse? User, bool HasUsers);
