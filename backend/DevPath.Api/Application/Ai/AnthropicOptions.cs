namespace DevPath.Api.Application.Ai;

/// <summary>Cấu hình trợ lý Claude, đọc từ mục "Anthropic" (biến môi trường Anthropic__ApiKey...). Không có ApiKey thì các tính năng AI tắt.</summary>
public sealed class AnthropicOptions
{
    public string ApiKey { get; set; } = "";
    /// <summary>Mặc định dùng mô hình nhỏ cho nhanh và rẻ; đổi sang claude-sonnet-5-5 nếu muốn trả lời kỹ hơn.</summary>
    public string Model { get; set; } = "claude-haiku-5-5";
    public string BaseUrl { get; set; } = "https://api.anthropic.com";
    /// <summary>Số lần gọi tối đa mỗi người mỗi giờ, để chi phí không vượt tầm kiểm soát.</summary>
    public int PerHour { get; set; } = 60;
    /// <summary>Trần chung của cả server mỗi ngày (mọi tài khoản cộng lại), để tạo nhiều tài khoản cũng không dùng khóa vô hạn. 0 là không giới hạn.</summary>
    public int PerDay { get; set; } = 500;
}
