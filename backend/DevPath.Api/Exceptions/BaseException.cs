namespace DevPath.Api.Exceptions;

/// <summary>Lỗi nghiệp vụ: service ném ra, BaseExceptionHandler đổi thành mã HTTP.</summary>
public abstract class BaseException(int statusCode, string? message = null) : Exception(message)
{
    public int StatusCode { get; } = statusCode;
    public string? Detail { get; } = message;
}

public sealed class BadRequestException(string message) : BaseException(StatusCodes.Status400BadRequest, message);

public sealed class LockedException()
    : BaseException(StatusCodes.Status403Forbidden, "Bài này đang khóa. Hãy hoàn thành các chặng trước.");

public sealed class NotFoundException() : BaseException(StatusCodes.Status404NotFound);

public sealed class ConflictException(string message) : BaseException(StatusCodes.Status409Conflict, message);

public sealed class UnauthorizedException(string? message = null)
    : BaseException(StatusCodes.Status401Unauthorized, message ?? "Bạn cần đăng nhập.");

public sealed class ForbiddenException(string? message = null)
    : BaseException(StatusCodes.Status403Forbidden, message ?? "Bạn không có quyền làm việc này.");

public sealed class TooManyRequestsException(string message) : BaseException(StatusCodes.Status429TooManyRequests, message);

/// <summary>Tính năng cần cấu hình thêm (ví dụ chưa có khóa API của trợ lý).</summary>
public sealed class UnavailableException(string message) : BaseException(StatusCodes.Status503ServiceUnavailable, message);

/// <summary>Dịch vụ bên ngoài (Anthropic) lỗi hoặc trả về thứ không đọc được.</summary>
public sealed class UpstreamException(string message) : BaseException(StatusCodes.Status502BadGateway, message);
