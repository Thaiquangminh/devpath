using System.Net;
using System.Net.Mail;
using System.Text;
using System.Threading.Channels;
using DevPath.Application.Abstractions.Email;
using DevPath.Application.Email;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DevPath.Infrastructure.Email;

/// <summary>Gửi email qua SMTP ở nền, thử lại vài lần khi lỗi. Thư đang chờ nằm trong bộ nhớ: tắt server thì mất, người dùng bấm gửi lại được.</summary>
public sealed class SmtpOutbox(IOptions<EmailOptions> options, ILogger<SmtpOutbox> logger) : BackgroundService, IEmailOutbox
{
    private const int Tries = 3;
    private readonly Channel<EmailMessage> queue = Channel.CreateBounded<EmailMessage>(new BoundedChannelOptions(500) { FullMode = BoundedChannelFullMode.DropWrite });

    public bool Enabled => options.Value.Host.Length > 0;

    public void Send(EmailMessage message)
    {
        if (Enabled) queue.Writer.TryWrite(message);
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await foreach (var message in queue.Reader.ReadAllAsync(stoppingToken))
        {
            for (var attempt = 1; attempt <= Tries; attempt++)
            {
                try { await DeliverAsync(message, stoppingToken); break; }
                catch (Exception e) when (e is not OperationCanceledException)
                {
                    // Không ghi địa chỉ hay nội dung: trong thư có link đặt lại mật khẩu
                    logger.LogError(e, "Không gửi được email (lần {Attempt}/{Tries}). Kiểm tra mục Email trong cấu hình", attempt, Tries);
                    if (attempt < Tries) await Task.Delay(TimeSpan.FromSeconds(3 * attempt), stoppingToken);
                }
            }
        }
    }

    private async Task DeliverAsync(EmailMessage message, CancellationToken cancellationToken)
    {
        var o = options.Value;
        using var client = new SmtpClient(o.Host, o.Port) { EnableSsl = o.StartTls, Timeout = 15_000 };
        if (o.User.Length > 0) client.Credentials = new NetworkCredential(o.User, o.Password);
        using var mail = new MailMessage(new MailAddress(o.From), new MailAddress(message.To))
        {
            Subject = message.Subject, SubjectEncoding = Encoding.UTF8, Body = message.Text, BodyEncoding = Encoding.UTF8,
        };
        mail.AlternateViews.Add(AlternateView.CreateAlternateViewFromString(message.Html, Encoding.UTF8, "text/html"));
        using var limit = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        limit.CancelAfter(TimeSpan.FromSeconds(20));
        try { await client.SendMailAsync(mail, limit.Token); }
        catch (OperationCanceledException) when (!cancellationToken.IsCancellationRequested) { throw new TimeoutException("Máy chủ SMTP không trả lời."); }
    }
}
