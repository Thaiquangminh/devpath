using DevPath.Domain.Auth;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Phần phụ của tài khoản: link gửi qua email và ảnh đại diện.</summary>
public interface IAccountRepository
{
    /// <summary>Lưu mã mới (đã băm) và vô hiệu mã cũ cùng loại.</summary>
    Task AddTokenAsync(string hash, EmailToken token, TimeSpan life);

    /// <summary>Dùng mã: trả về và đánh dấu đã dùng trong một lệnh, nên không dùng được hai lần. Null nếu sai, hết hạn hoặc đã dùng.</summary>
    Task<EmailToken?> UseTokenAsync(string hash, string kind);

    /// <summary>Vô hiệu mọi mã đang chờ của một người.</summary>
    Task ClearTokensAsync(int user);

    /// <summary>Số email đã gửi tới địa chỉ này trong 24 giờ và lúc gửi gần nhất.</summary>
    Task<(int Count, DateTime? Last)> SentAsync(string email);

    /// <summary>Lưu ảnh, trả về số phiên bản mới.</summary>
    Task<int> SetAvatarAsync(int user, string contentType, byte[] data);
    Task RemoveAvatarAsync(int user);
    Task<(string ContentType, byte[] Data)?> GetAvatarAsync(int user);
}
