using System.Text.RegularExpressions;
using DevPath.Api.Application.Auth.Request;
using DevPath.Api.Application.Auth.Response;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Auth;
using Microsoft.Extensions.Options;

namespace DevPath.Api.Application.Auth;

public sealed partial class AuthService(IUserRepository users, ICurrentUser current, IOptions<AuthOptions> options, LoginThrottle throttle)
    : IAuthService
{
    [GeneratedRegex("^[a-z0-9_.-]{3,32}$")]
    private static partial Regex UsernameRule();

    public async Task<AuthStateResponse> StateAsync(int? userId)
    {
        var user = userId is { } id ? await users.GetAsync(id) : null;
        var any = user is not null || await users.AnyAsync();
        return new AuthStateResponse(user is null ? null : ToResponse(user), any, !any || options.Value.AllowRegister);
    }

    public async Task<User> RegisterAsync(RegisterRequest request)
    {
        var username = Username(request.Username);
        var name = DisplayName(request.DisplayName ?? username);
        var password = NewPassword(request.Password);
        if (!options.Value.AllowRegister && await users.AnyAsync()) throw new ForbiddenException("Máy chủ này không mở đăng ký. Hãy hỏi người quản trị.");
        return await users.CreateAsync(username, name, PasswordHasher.Hash(password))
               ?? throw new ConflictException("Tên đăng nhập này đã có người dùng.");
    }

    public async Task<User> LoginAsync(LoginRequest request)
    {
        var username = (request.Username ?? "").Trim().ToLowerInvariant();
        if (!UsernameRule().IsMatch(username)) username = "";   // không thể có tài khoản nào tên như vậy
        throttle.Check(username);
        var user = await users.FindAsync(username);
        // Luôn kiểm tra băm (kể cả khi không có tài khoản) để thời gian trả lời không tiết lộ tên nào tồn tại
        var ok = PasswordHasher.Verify(request.Password ?? "", user?.PasswordHash ?? PasswordHasher.Dummy);
        if (!ok || user is null)
        {
            if (username.Length > 0) throttle.Fail(username);
            throw new UnauthorizedException("Sai tên đăng nhập hoặc mật khẩu.");
        }
        throttle.Clear(username);
        return user;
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
