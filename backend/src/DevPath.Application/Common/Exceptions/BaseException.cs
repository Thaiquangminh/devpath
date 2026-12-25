namespace DevPath.Application.Common.Exceptions;

/// <summary>Lỗi nghiệp vụ: service ném ra, BaseExceptionHandler ở DevPath.Api đổi thành mã HTTP.</summary>
public abstract class BaseException(string? message = null) : Exception(message)
{
    /// <summary>Lời nhắn cho người dùng; null nếu chỉ cần mã lỗi.</summary>
    public string? Detail { get; } = message;
}

public sealed class BadRequestException(string message) : BaseException(message);

public sealed class LockedException() : BaseException("Bài này đang khóa. Hãy hoàn thành các chặng trước.");

public sealed class NotFoundException : BaseException;

public sealed class ConflictException(string message) : BaseException(message);

public sealed class UnauthorizedException(string? message = null) : BaseException(message ?? "Bạn cần đăng nhập.");

public sealed class ForbiddenException(string? message = null) : BaseException(message ?? "Bạn không có quyền làm việc này.");

public sealed class TooManyRequestsException(string message) : BaseException(message);

/// <summary>Tính năng cần cấu hình thêm (ví dụ chưa có khóa API của trợ lý).</summary>
public sealed class UnavailableException(string message) : BaseException(message);

/// <summary>Dịch vụ bên ngoài (Anthropic) lỗi hoặc trả về thứ không đọc được.</summary>
public sealed class UpstreamException(string message) : BaseException(message);
