using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace DevPath.Api.Extensions;

public static partial class SecurityHeadersExtensions
{
    // 'wasm-unsafe-eval' (ở script-src bên dưới) chỉ cho chạy WebAssembly, cần cho khung SQL trong bài học; không mở eval của JavaScript.
    // Giao diện chỉ tải mọi thứ từ chính server này. style-src cần 'unsafe-inline' vì React đặt style ngay trên thẻ.
    private const string Policy = "default-src 'self'; img-src 'self' data: blob:; style-src 'self' 'unsafe-inline'; font-src 'self' data:; " +
        "connect-src 'self'; media-src 'self' data: blob:; worker-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'";

    [GeneratedRegex("<script>(.*?)</script>", RegexOptions.Singleline)]
    private static partial Regex InlineScript();

    /// <summary>Thêm header bảo mật cho mọi câu trả lời.</summary>
    public static WebApplication UseSecurityHeaders(this WebApplication app)
    {
        // index.html có một đoạn script nằm sẵn (đặt giao diện sáng/tối): cho phép đúng đoạn đó bằng mã băm, tính từ bản build đang chạy
        var page = app.Environment.WebRootFileProvider.GetFileInfo("index.html");
        var html = page.Exists ? new StreamReader(page.CreateReadStream()).ReadToEnd() : "";
        var policy = $"{Policy}; script-src 'self' 'wasm-unsafe-eval'{ScriptHashes(html)}";
        app.Use((context, next) =>
        {
            var headers = context.Response.Headers;
            headers.XContentTypeOptions = "nosniff";
            headers.XFrameOptions = "DENY";
            headers["Referrer-Policy"] = "same-origin";
            headers.ContentSecurityPolicy = policy;
            // Chỉ gửi khi đang chạy HTTPS thật; trên localhost thì trình duyệt sẽ nhớ nhầm
            if (context.Request.IsHttps && context.Request.Host.Host is not ("localhost" or "127.0.0.1"))
                headers.StrictTransportSecurity = "max-age=31536000";
            return next(context);
        });
        return app;
    }

    // Trình duyệt đổi \r\n thành \n trước khi băm
    public static string ScriptHashes(string html) => string.Concat(InlineScript().Matches(html.Replace("\r\n", "\n"))
        .Select(m => $" 'sha256-{Convert.ToBase64String(SHA256.HashData(Encoding.UTF8.GetBytes(m.Groups[1].Value)))}'"));
}
