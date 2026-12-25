using DevPath.Application.Common.Exceptions;
using Microsoft.AspNetCore.Mvc.Filters;

namespace DevPath.Api.Filters;

/// <summary>
/// Chống CSRF: mọi lệnh ghi (không phải GET/HEAD) bắt buộc header riêng. Trang web khác không gửi được header này
/// kèm cookie đăng nhập (trình duyệt chặn ở bước preflight vì server không bật CORS). Được đăng ký cho mọi controller.
/// </summary>
[AttributeUsage(AttributeTargets.Method | AttributeTargets.Class)]
public sealed class RequireAppHeaderAttribute : Attribute, IActionFilter
{
    public void OnActionExecuting(ActionExecutingContext context)
    {
        var method = context.HttpContext.Request.Method;
        if (!HttpMethods.IsGet(method) && !HttpMethods.IsHead(method) && context.HttpContext.Request.Headers["X-DevPath"] != "1") throw new BadRequestException("Yêu cầu không hợp lệ.");
    }

    public void OnActionExecuted(ActionExecutedContext context) { }
}
