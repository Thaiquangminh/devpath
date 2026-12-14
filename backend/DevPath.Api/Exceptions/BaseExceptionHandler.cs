using Microsoft.AspNetCore.Diagnostics;

namespace DevPath.Api.Exceptions;

public sealed class BaseExceptionHandler : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext context, Exception exception, CancellationToken ct)
    {
        if (exception is not BaseException error) return false;   // lỗi lạ: để mặc định trả 500
        await Results.Problem(error.Detail, statusCode: error.StatusCode).ExecuteAsync(context);
        return true;
    }
}
