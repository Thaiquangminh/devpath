using System.Text.RegularExpressions;
using DevPath.Api.Application.Auth.Request;
using DevPath.Api.Application.Auth.Response;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Auth;

namespace DevPath.Api.Application.Auth;

public sealed partial class AuthService(IUserRepository users, ICurrentUser current) : IAuthService
{
    [GeneratedRegex("^[a-z0-9_.-]{3,32}$")]
    private static partial Regex UsernameRule();

    public async Task<AuthStateResponse> StateAsync(int? userId)
    {
        var user = userId is { } id ? await users.GetAsync(id) : null;
        return new AuthStateResponse(user is null ? null : ToResponse(user), user is not null || await users.AnyAsync());
    }

    public async Task<User> RegisterAsync(RegisterRequest request)
    {
        var username = Username(request.Username);
        var name = DisplayName(request.DisplayName ?? username);
        var password = NewPassword(request.Password);
        return await users.CreateAsync(username, name, PasswordHasher.Hash(password))
               ?? throw new ConflictException("Tên đăng nhập này đã có người dùng.");
    }

    public async Task<User> LoginAsync(LoginRequest request)
    {
        var user = await users.FindAsync((request.Username ?? "").Trim().ToLowerInvariant());
        // Luôn kiểm tra băm (kể cả khi không có tài khoản) để thời gian trả lời không tiết lộ tên nào tồn tại
        var ok = PasswordHasher.Verify(request.Password ?? "", user?.PasswordHash ?? PasswordHasher.Dummy);
        return ok && user is not null ? user : throw new UnauthorizedException("Sai tên đăng nhập hoặc mật khẩu.");
    }

    public async Task<User> UpdateProfileAsync(ProfileRequest request)
    {
        await users.UpdateNameAsync(current.Id, DisplayName(request.DisplayName));
        return (await users.GetAsync(current.Id))!;
    }

    public async Task<User> ChangePasswordAsync(PasswordRequest request)
    {
        var user = await Me();
        if (!PasswordHasher.Verify(request.Current ?? "", user.PasswordHash))
            throw new BadRequestException("Mật khẩu hiện tại không đúng.");
        await users.UpdatePasswordAsync(user.Id, PasswordHasher.Hash(NewPassword(request.Next)));
        return (await users.GetAsync(user.Id))!;
    }

    public async Task DeleteAccountAsync(DeleteAccountRequest request)
    {
        var user = await Me();
        if (!PasswordHasher.Verify(request.Password ?? "", user.PasswordHash))
            throw new BadRequestException("Mật khẩu không đúng.");
        await users.DeleteAsync(user.Id);
    }

    public async Task<bool> IsSessionValidAsync(int userId, int stamp) =>
        await users.GetAsync(userId) is { } user && user.SessionStamp == stamp;

    public UserResponse ToResponse(User user) => new(user.Id, user.Username, user.DisplayName, user.IsAdmin, user.CreatedAt);

    private async Task<User> Me() => await users.GetAsync(current.Id) ?? throw new UnauthorizedException();

    private static string Username(string? value)
    {
        var username = (value ?? "").Trim().ToLowerInvariant();
        return UsernameRule().IsMatch(username) ? username
            : throw new BadRequestException("Tên đăng nhập dài 3–32 ký tự, chỉ gồm chữ thường không dấu, số và . _ -");
    }

    private static string DisplayName(string? value)
    {
        var name = Regex.Replace(value ?? "", @"\s+", " ").Trim();
        return name.Length is >= 1 and <= 50 ? name : throw new BadRequestException("Tên hiển thị dài 1–50 ký tự.");
    }

    private static string NewPassword(string? value) =>
        value is { Length: >= 8 and <= 128 } ? value : throw new BadRequestException("Mật khẩu dài 8–128 ký tự.");
}
