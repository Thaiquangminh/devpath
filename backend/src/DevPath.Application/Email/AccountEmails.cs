using System.Net;
using DevPath.Application.Abstractions.Email;
using Microsoft.Extensions.Options;

namespace DevPath.Application.Email;

/// <summary>Soạn các email về tài khoản.</summary>
public sealed class AccountEmails(IOptions<EmailOptions> options)
{
    // Mã nằm sau dấu #: trình duyệt không gửi phần này lên server, nên không lọt vào log hay header Referer
    private string Link(string path, string token) => $"{options.Value.PublicUrl.TrimEnd('/')}/{path}#{token}";

    public EmailMessage Verify(string to, string name, string token) => Compose(to, "Xác minh email cho tài khoản Miu", name,
        "Bấm nút dưới đây để xác minh email này. Sau đó bạn đăng nhập được bằng email và lấy lại được mật khẩu khi quên.",
        "Xác minh email", Link("verify-email", token), "Link dùng được trong 24 giờ. Nếu bạn không tạo tài khoản Miu, cứ bỏ qua email này.");

    public EmailMessage Reset(string to, string name, string username, string token) => Compose(to, "Đặt lại mật khẩu Miu", name,
        $"Có yêu cầu đặt lại mật khẩu cho tài khoản @{username}. Bấm nút dưới đây để đặt mật khẩu mới.",
        "Đặt mật khẩu mới", Link("reset-password", token), "Link dùng được một lần, trong 1 giờ. Nếu không phải bạn yêu cầu, cứ bỏ qua: mật khẩu hiện tại vẫn giữ nguyên.");

    public EmailMessage Notice(string to, string name, string what) => Compose(to, "Tài khoản Miu của bạn vừa thay đổi", name, what, null, null,
        "Nếu không phải bạn làm, hãy đặt lại mật khẩu ngay hoặc báo cho người quản trị.");

    private static EmailMessage Compose(string to, string subject, string name, string body, string? button, string? link, string footer)
    {
        static string E(string s) => WebUtility.HtmlEncode(s);
        var text = $"Chào {name},\n\n{body}\n\n{(link is null ? "" : link + "\n\n")}{footer}\n\nMiu";
        var action = link is null ? "" : $"""
            <p style="margin:24px 0"><a href="{E(link)}" style="background:#6d4aff;color:#fff;text-decoration:none;font-weight:bold;padding:12px 24px;border-radius:12px;display:inline-block">{E(button!)}</a></p>
            <p style="color:#6b6485;font-size:13px">Nút không bấm được? Mở link này:<br><a href="{E(link)}" style="color:#6d4aff;word-break:break-all">{E(link)}</a></p>
            """;
        var html = $"""
            <!doctype html><html lang="vi"><body style="margin:0;background:#f6f4ff;padding:24px;font-family:Arial,sans-serif;color:#231a3d">
            <div style="max-width:480px;margin:auto;background:#fff;border:2px solid #e6e1f5;border-radius:16px;padding:28px">
            <h1 style="font-size:20px;margin:0 0 16px">{E(subject)}</h1><p>Chào {E(name)},</p><p style="line-height:1.6">{E(body)}</p>{action}
            <p style="color:#6b6485;font-size:13px;line-height:1.6;border-top:2px solid #e6e1f5;padding-top:16px;margin-bottom:0">{E(footer)}</p></div></body></html>
            """;
        return new EmailMessage(to, subject, text, html);
    }
}
