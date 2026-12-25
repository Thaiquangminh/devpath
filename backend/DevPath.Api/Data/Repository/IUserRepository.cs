using DevPath.Api.Models.Auth;

namespace DevPath.Api.Data.Repository;

public interface IUserRepository
{
    Task<User?> GetAsync(int id);
    Task<User?> FindAsync(string username);
    Task<bool> AnyAsync();

    /// <summary>Tạo tài khoản. Tài khoản đầu tiên là admin và nhận dữ liệu học có từ trước (user_id = 0). Null nếu tên đã có người dùng.</summary>
    Task<User?> CreateAsync(string username, string displayName, string passwordHash);

    Task UpdateNameAsync(int id, string displayName);

    /// <summary>Đổi mật khẩu và tăng session_stamp để đăng xuất mọi phiên cũ.</summary>
    Task<int> UpdatePasswordAsync(int id, string passwordHash);

    /// <summary>Xóa tài khoản và mọi dữ liệu học của nó. Xóa admin cuối cùng thì người cũ nhất còn lại thành admin.</summary>
    Task DeleteAsync(int id);

    /// <summary>
    /// Mọi tài khoản: số việc làm từ <paramref name="week"/>, và các ngày có học từ <paramref name="since"/>
    /// tính theo giờ UTC cộng <paramref name="offset"/>.
    /// </summary>
    Task<List<(int Id, string DisplayName, int Week, HashSet<DateOnly> Days)>> ActivitySinceAsync(DateTime since, DateTime week, TimeSpan offset);
}
