namespace DevPath.Application.Email;

/// <summary>Mục "Email" trong appsettings.json. Bỏ trống Host thì tắt mọi tính năng cần email.</summary>
public sealed class EmailOptions
{
    public string Host { get; set; } = "";
    public int Port { get; set; } = 587;
    /// <summary>Mã hóa bằng STARTTLS. Chỉ tắt khi dùng hộp thư thử trên máy (Mailpit).</summary>
    public bool StartTls { get; set; } = true;
    public string User { get; set; } = "";
    public string Password { get; set; } = "";
    public string From { get; set; } = "Miu <miu@localhost>";
    /// <summary>Địa chỉ web để ghép link trong email. Không suy từ request, vì header Host do người gọi tự đặt được.</summary>
    public string PublicUrl { get; set; } = "http://localhost:5173";
}
