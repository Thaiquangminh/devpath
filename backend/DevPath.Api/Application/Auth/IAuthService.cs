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

    UserResponse ToResponse(User user);
}
