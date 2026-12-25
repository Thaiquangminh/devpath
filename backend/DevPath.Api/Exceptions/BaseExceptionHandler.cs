using Microsoft.AspNetCore.Diagnostics;

namespace DevPath.Api.Exceptions;

/// <summary>
/// Lỗi nghiệp vụ (bài đang khóa, sai mật khẩu…) thành mã HTTP, không ghi log. Lỗi lạ thì ghi log đầy đủ ở đây;
/// log riêng của ASP.NET cho phần này tắt ở Program.cs vì nó ghi cả lỗi nghiệp vụ như sự cố.
/// </summary>
public sealed class BaseExceptionHandler(ILogger<BaseExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext context, Exception exception, CancellationToken ct)
    {
        if (exception is not BaseException error)
        {
            logger.LogError(exception, "Lỗi khi xử lý {Method} {Path}", context.Request.Method, context.Request.Path);
            return false;   // để mặc định trả 500
        }
        await Results.Problem(error.Detail, statusCode: error.StatusCode).ExecuteAsync(context);
        return true;
    }
}
