namespace DevPath.Application.Abstractions.Email;

public record EmailMessage(string To, string Subject, string Text, string Html);

/// <summary>Hộp thư đi. Gửi ở nền: gọi xong là về ngay, nên thời gian trả lời không tiết lộ email nào có thật.</summary>
public interface IEmailOutbox
{
    /// <summary>false: máy chủ chưa cấu hình SMTP.</summary>
    bool Enabled { get; }
    void Send(EmailMessage message);
}
