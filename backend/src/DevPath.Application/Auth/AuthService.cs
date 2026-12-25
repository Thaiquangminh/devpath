using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using DevPath.Application.Abstractions.Email;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth.Request;
using DevPath.Application.Auth.Response;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Email;
using DevPath.Domain.Auth;
using Microsoft.Extensions.Options;

namespace DevPath.Application.Auth;

public sealed partial class AuthService(IUserRepository users, IAccountRepository account, ICurrentUser current, IOptions<AuthOptions> options,
    LoginThrottle throttle, IEmailOutbox outbox, AccountEmails emails, TimeProvider clock) : IAuthService
{
    public const int MaxEmailsPerDay = 6;
    private const int MaxAvatarSide = 1024;
    private static readonly TimeSpan VerifyLife = TimeSpan.FromHours(24), ResetLife = TimeSpan.FromHours(1), ResendWait = TimeSpan.FromMinutes(1);

    [GeneratedRegex(@"^[a-z0-9.!#$%&'*+/=?^_`{|}~-]{1,64}@([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$")]
    private static partial Regex EmailRule();

    [GeneratedRegex("^[a-z0-9_.-]{3,32}$")]
    private static partial Regex UsernameRule();

    public async Task<AuthStateResponse> StateAsync(int? userId)
    {
        var user = userId is { } id ? await users.GetAsync(id) : null;
        var any = user is not null || await users.AnyAsync();
        return new AuthStateResponse(user is null ? null : ToResponse(user), any, !any || options.Value.AllowRegister, outbox.Enabled);
    }

    public async Task<User> RegisterAsync(RegisterRequest request)
    {
        var username = Username(request.Username);
        var name = DisplayName(request.DisplayName ?? username);
        var password = NewPassword(request.Password);
        var email = string.IsNullOrWhiteSpace(request.Email) ? null : Email(request.Email);
        if (!options.Value.AllowRegister && await users.AnyAsync()) throw new ForbiddenException("Máy chủ này không mở đăng ký. Hãy hỏi người quản trị.");
        // Không báo "email đã có người dùng" ở đây (sẽ lộ ai có tài khoản): chỉ người mở được hộp thư mới biết, lúc bấm xác minh
        var user = await users.CreateAsync(username, name, PasswordHasher.Hash(password), email)
                   ?? throw new ConflictException("Tên đăng nhập này đã có người dùng.");
        if (email is not null) await SendVerifyAsync(user, email);
        return user;
    }

    public async Task<User> LoginAsync(LoginRequest request)
    {
        var user = await FindAsync(request.Username);
        // Đếm số lần sai theo tài khoản, để thử bằng email rồi thử bằng tên không được gấp đôi số lần
        var typed = (request.Username ?? "").Trim().ToLowerInvariant();
        var key = user?.Username ?? (typed.Length <= 254 ? typed : "");
        throttle.Check(key);
        // Luôn kiểm tra băm (kể cả khi không có tài khoản) để thời gian trả lời không tiết lộ tên nào tồn tại
        var ok = PasswordHasher.Verify(request.Password ?? "", user?.PasswordHash ?? PasswordHasher.Dummy);
        if (!ok || user is null)
        {
            if (key.Length > 0) throttle.Fail(key);
            throw new UnauthorizedException("Sai tên đăng nhập hoặc mật khẩu.");
        }
        throttle.Clear(key);
        return user;
    }

    public async Task<User> LogoutEverywhereAsync()
    {
        await users.BumpStampAsync(current.Id);
        return await Me();
    }

    public async Task<User> UpdateProfileAsync(ProfileRequest request)
    {
        var user = await Me();
        var bio = request.Bio is null ? user.Bio : Regex.Replace(request.Bio, @"\s+", " ").Trim();
        if (bio.Length > 160) throw new BadRequestException("Lời giới thiệu dài tối đa 160 ký tự.");
        await users.UpdateProfileAsync(user.Id, DisplayName(request.DisplayName), bio);
        return await Me();
    }

    public async Task<User> ChangeEmailAsync(EmailRequest request)
    {
        var user = await Me();
        var email = string.IsNullOrWhiteSpace(request.Email) ? null : Email(request.Email);
        // Ai giữ email thì đặt lại được mật khẩu, nên đổi email phải có mật khẩu
        if (!PasswordHasher.Verify(request.Password ?? "", user.PasswordHash)) throw new BadRequestException("Mật khẩu không đúng.");
        if (email == user.Email) return user;
        await users.UpdateEmailAsync(user.Id, email);
        await account.ClearTokensAsync(user.Id);
        if (user.EmailVerified)
            outbox.Send(emails.Notice(user.Email!, user.DisplayName, $"Email của tài khoản @{user.Username} vừa được {(email is null ? "gỡ" : "đổi sang địa chỉ khác")}."));
        if (email is not null) await SendVerifyAsync(user, email);
        return await Me();
    }

    public async Task ResendVerificationAsync()
    {
        var user = await Me();
        RequireEmail();
        if (user.Email is null) throw new BadRequestException("Tài khoản chưa có email.");
        if (user.EmailVerified) throw new BadRequestException("Email này đã được xác minh.");
        var (count, last) = await account.SentAsync(user.Email);
        if (count >= MaxEmailsPerDay) throw new TooManyRequestsException("Đã gửi tới email này nhiều lần hôm nay. Hãy thử lại vào ngày mai.");
        if (last is { } at && clock.GetUtcNow() - at < ResendWait) throw new TooManyRequestsException("Vừa gửi xong. Đợi một phút rồi thử lại, và xem cả mục Thư rác.");
        await SendVerifyAsync(user, user.Email);
    }

    public async Task VerifyEmailAsync(TokenRequest request)
    {
        var token = await account.UseTokenAsync(HashToken(request.Token), EmailTokenKind.Verify) ?? throw BadLink();
        switch (await users.VerifyEmailAsync(token.UserId, token.Email))
        {
            case null: throw new ConflictException("Email này đã được xác minh ở một tài khoản khác.");
            case false: throw BadLink();   // đã đổi sang email khác sau khi gửi link
        }
    }

    public async Task ForgotPasswordAsync(ForgotPasswordRequest request)
    {
        RequireEmail();
        var user = await FindAsync(request.Account);
        // Luôn trả lời giống nhau: không cho biết tài khoản hay email có tồn tại không
        if (user is not { EmailVerified: true, Email: { } email }) return;
        var (count, last) = await account.SentAsync(email);
        if (count >= MaxEmailsPerDay || last is { } at && clock.GetUtcNow() - at < ResendWait) return;
        outbox.Send(emails.Reset(email, user.DisplayName, user.Username, await NewTokenAsync(user.Id, EmailTokenKind.Reset, email, ResetLife)));
    }

    public async Task ResetPasswordAsync(ResetPasswordRequest request)
    {
        var password = NewPassword(request.Password);   // kiểm tra trước, để mật khẩu quá ngắn không làm mất link
        var token = await account.UseTokenAsync(HashToken(request.Token), EmailTokenKind.Reset) ?? throw BadLink();
        var user = await users.GetAsync(token.UserId);
        if (user is null || user.Email != token.Email) throw BadLink();
        await users.UpdatePasswordAsync(user.Id, PasswordHasher.Hash(password));
        await account.ClearTokensAsync(user.Id);
        throttle.Clear(user.Username);
        outbox.Send(emails.Notice(token.Email, user.DisplayName, $"Mật khẩu của tài khoản @{user.Username} vừa được đặt lại. Mọi thiết bị đã bị đăng xuất."));
    }

    public async Task<User> SetAvatarAsync(byte[] data)
    {
        if (ImageCheck.Read(data) is not { } image) throw new BadRequestException("Ảnh phải là PNG, JPEG hoặc WebP.");
        if (image.Width > MaxAvatarSide || image.Height > MaxAvatarSide) throw new BadRequestException($"Ảnh đại diện tối đa {MaxAvatarSide} × {MaxAvatarSide} điểm ảnh.");
        await account.SetAvatarAsync(current.Id, image.ContentType, data);
        return await Me();
    }

    public async Task<User> RemoveAvatarAsync()
    {
        await account.RemoveAvatarAsync(current.Id);
        return await Me();
    }

    public async Task<(string ContentType, byte[] Data)> GetAvatarAsync(int userId) =>
        await account.GetAvatarAsync(userId) ?? throw new NotFoundException();

    public async Task<User> ChangePasswordAsync(PasswordRequest request)
    {
        var user = await Me();
        if (!PasswordHasher.Verify(request.Current ?? "", user.PasswordHash))
            throw new BadRequestException("Mật khẩu hiện tại không đúng.");
        await users.UpdatePasswordAsync(user.Id, PasswordHasher.Hash(NewPassword(request.Next)));
        await account.ClearTokensAsync(user.Id);
        if (user.EmailVerified) outbox.Send(emails.Notice(user.Email!, user.DisplayName, $"Mật khẩu của tài khoản @{user.Username} vừa được đổi."));
        return (await users.GetAsync(user.Id))!;
    }

    public async Task DeleteAccountAsync(DeleteAccountRequest request)
    {
        var user = await Me();
        if (!PasswordHasher.Verify(request.Password ?? "", user.PasswordHash))
            throw new BadRequestException("Mật khẩu không đúng.");
        await users.DeleteAsync(user.Id);
    }

    public UserResponse ToResponse(User user) => new(user.Id, user.Username, user.DisplayName, user.IsAdmin, user.CreatedAt,
        user.Email, user.EmailVerified, user.Bio, user.AvatarVersion);

    private async Task<User> Me() => await users.GetAsync(current.Id) ?? throw new UnauthorizedException();

    /// <summary>Tìm theo tên đăng nhập, hoặc theo email đã xác minh nếu có dấu @ (tên đăng nhập không bao giờ có dấu này).</summary>
    private async Task<User?> FindAsync(string? typed)
    {
        var value = (typed ?? "").Trim().ToLowerInvariant();
        if (value.Contains('@')) return EmailRule().IsMatch(value) ? await users.FindByEmailAsync(value) : null;
        return UsernameRule().IsMatch(value) ? await users.FindAsync(value) : null;
    }

    private async Task SendVerifyAsync(User user, string email)
    {
        // Quá hạn mức thì im lặng: không để ai dùng app này dội thư vào hộp thư người khác
        if (!outbox.Enabled || (await account.SentAsync(email)).Count >= MaxEmailsPerDay) return;
        outbox.Send(emails.Verify(email, user.DisplayName, await NewTokenAsync(user.Id, EmailTokenKind.Verify, email, VerifyLife)));
    }

    private async Task<string> NewTokenAsync(int user, string kind, string email, TimeSpan life)
    {
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant();
        await account.AddTokenAsync(HashToken(token), new EmailToken(user, kind, email), life);
        return token;
    }

    private static string HashToken(string? token) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token ?? "")));

    private static BadRequestException BadLink() => new("Link không đúng, đã dùng rồi hoặc đã hết hạn. Hãy yêu cầu gửi link mới.");

    private void RequireEmail()
    {
        if (!outbox.Enabled) throw new UnavailableException("Máy chủ chưa bật gửi email. Hãy hỏi người quản trị.");
    }

    private static string Email(string value)
    {
        var email = value.Trim().ToLowerInvariant();
        return email.Length <= 254 && EmailRule().IsMatch(email) ? email : throw new BadRequestException("Email không đúng dạng, ví dụ: ten@gmail.com");
    }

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
