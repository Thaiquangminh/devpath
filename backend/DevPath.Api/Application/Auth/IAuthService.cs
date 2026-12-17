using DevPath.Api.Application.Auth.Request;
using DevPath.Api.Application.Auth.Response;
using DevPath.Api.Models.Auth;

namespace DevPath.Api.Application.Auth;

public interface IAuthService
{
    Task<AuthStateResponse> StateAsync(int? userId);
    Task<User> RegisterAsync(RegisterRequest request);
    Task<User> LoginAsync(LoginRequest request);
    Task<User> UpdateProfileAsync(ProfileRequest request);
    Task<User> ChangePasswordAsync(PasswordRequest request);
    Task DeleteAccountAsync(DeleteAccountRequest request);

    /// <summary>Phiên đăng nhập còn hợp lệ không: tài khoản còn và chưa đổi mật khẩu kể từ lúc đăng nhập.</summary>
    Task<bool> IsSessionValidAsync(int userId, int stamp);

    UserResponse ToResponse(User user);
}
