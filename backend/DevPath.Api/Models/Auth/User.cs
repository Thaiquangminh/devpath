namespace DevPath.Api.Models.Auth;

public record User(int Id, string Username, string DisplayName, string PasswordHash, bool IsAdmin, int SessionStamp, DateTime CreatedAt);
