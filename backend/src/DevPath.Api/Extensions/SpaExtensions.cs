using Microsoft.AspNetCore.StaticFiles;

namespace DevPath.Api.Extensions;

/// <summary>Phục vụ giao diện React đã build (wwwroot).</summary>
public static class SpaExtensions
{
    public static WebApplication UseSpaFiles(this WebApplication app)
    {
        // File .data của PostgreSQL chạy trong trình duyệt (khung SQL): không khai báo thì server coi là loại lạ và trả 404
        var types = new FileExtensionContentTypeProvider();
        types.Mappings[".data"] = "application/octet-stream";
        app.UseDefaultFiles();
        app.UseStaticFiles(new StaticFileOptions
        {
            ContentTypeProvider = types,
            // File trong /assets có mã băm trong tên nên cache lâu được; index.html luôn hỏi lại
            OnPrepareResponse = c => c.Context.Response.Headers.CacheControl =
                c.Context.Request.Path.StartsWithSegments("/assets") ? "public, max-age=31536000, immutable" : "no-cache"
        });
        return app;
    }

    public static WebApplication MapSpaFallback(this WebApplication app)
    {
        app.MapFallback("/api/{**path}", () => Results.NotFound()).AllowAnonymous();
        app.MapFallbackToFile("index.html", new StaticFileOptions
        {
            OnPrepareResponse = c => c.Context.Response.Headers.CacheControl = "no-cache"
        }).AllowAnonymous();   // trang đăng nhập cũng nằm trong index.html
        return app;
    }
}
