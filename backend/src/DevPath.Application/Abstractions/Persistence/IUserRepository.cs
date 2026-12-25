using DevPath.Domain.Auth;

namespace DevPath.Application.Abstractions.Persistence;

public interface IUserRepository
{
    Task<User?> GetAsync(int id);
    Task<User?> FindAsync(string username);
    /// <summary>Tìm theo email đã xác minh.</summary>
    Task<User?> FindByEmailAsync(string email);
    Task<bool> AnyAsync();

    /// <summary>Tạo tài khoản. Tài khoản đầu tiên là admin và nhận dữ liệu học có từ trước (user_id = 0). Null nếu tên đã có người dùng.</summary>
    Task<User?> CreateAsync(string username, string displayName, string passwordHash, string? email);

    Task UpdateProfileAsync(int id, string displayName, string bio);

    /// <summary>Đặt email mới (chưa xác minh) hoặc gỡ email.</summary>
    Task UpdateEmailAsync(int id, string? email);

    /// <summary>true: đã xác minh; false: tài khoản không còn dùng email này; null: email đã được xác minh ở tài khoản khác.</summary>
    Task<bool?> VerifyEmailAsync(int id, string email);

    /// <summary>Tăng session_stamp để đăng xuất mọi phiên.</summary>
    Task BumpStampAsync(int id);

    /// <summary>Đổi mật khẩu và tăng session_stamp để đăng xuất mọi phiên cũ.</summary>
    Task<int> UpdatePasswordAsync(int id, string passwordHash);

    /// <summary>Xóa tài khoản và mọi dữ liệu học của nó. Xóa admin cuối cùng thì người cũ nhất còn lại thành admin.</summary>
    Task DeleteAsync(int id);
}
