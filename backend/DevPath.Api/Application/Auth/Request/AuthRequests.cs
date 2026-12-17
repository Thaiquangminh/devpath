namespace DevPath.Api.Application.Auth.Request;

public record RegisterRequest(string? Username, string? DisplayName, string? Password);

public record LoginRequest(string? Username, string? Password, bool Remember = true);

public record ProfileRequest(string? DisplayName);

public record PasswordRequest(string? Current, string? Next);

public record DeleteAccountRequest(string? Password);
