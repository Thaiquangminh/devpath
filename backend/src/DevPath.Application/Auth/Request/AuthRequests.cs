namespace DevPath.Application.Auth.Request;

public record RegisterRequest(string? Username, string? DisplayName, string? Password, string? Email = null);

/// <param name="Username">Tên đăng nhập, hoặc email đã xác minh.</param>
public record LoginRequest(string? Username, string? Password, bool Remember = true);

public record ProfileRequest(string? DisplayName, string? Bio = null);

/// <param name="Email">Rỗng: bỏ email khỏi tài khoản.</param>
public record EmailRequest(string? Email, string? Password);

public record TokenRequest(string? Token);

/// <param name="Account">Tên đăng nhập hoặc email.</param>
public record ForgotPasswordRequest(string? Account);

public record ResetPasswordRequest(string? Token, string? Password);

public record PasswordRequest(string? Current, string? Next);

public record DeleteAccountRequest(string? Password);
