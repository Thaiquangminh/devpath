using DevPath.Application.Auth.Request;
using DevPath.Application.Auth.Response;
using DevPath.Domain.Auth;

namespace DevPath.Application.Auth;

public interface IAuthService
{
    Task<AuthStateResponse> StateAsync(int? userId);
    Task<User> RegisterAsync(RegisterRequest request);
    Task<User> LoginAsync(LoginRequest request);
    /// <summary>Đăng xuất mọi thiết bị. Trả về tài khoản để cấp lại cookie cho thiết bị đang dùng.</summary>
    Task<User> LogoutEverywhereAsync();

    Task<User> UpdateProfileAsync(ProfileRequest request);
    Task<User> ChangePasswordAsync(PasswordRequest request);
    /// <summary>Đổi hoặc gỡ email (cần mật khẩu). Email mới phải xác minh lại.</summary>
    Task<User> ChangeEmailAsync(EmailRequest request);
    Task ResendVerificationAsync();
    Task VerifyEmailAsync(TokenRequest request);
    /// <summary>Gửi link đặt lại mật khẩu tới email đã xác minh. Không báo tài khoản có tồn tại hay không.</summary>
    Task ForgotPasswordAsync(ForgotPasswordRequest request);
    Task ResetPasswordAsync(ResetPasswordRequest request);

    Task<User> SetAvatarAsync(byte[] data);
    Task<User> RemoveAvatarAsync();
    Task<(string ContentType, byte[] Data)> GetAvatarAsync(int userId);

    Task DeleteAccountAsync(DeleteAccountRequest request);

    UserResponse ToResponse(User user);
}
