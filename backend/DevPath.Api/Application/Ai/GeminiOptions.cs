namespace DevPath.Api.Application.Ai;

/// <summary>Cấu hình Gemini, đọc từ mục "Gemini" (biến môi trường Gemini__ApiKey). Dùng khi không có khóa Anthropic; khóa miễn phí lấy ở aistudio.google.com.</summary>
public sealed class GeminiOptions
{
    public string ApiKey { get; set; } = "";
    public string Model { get; set; } = "gemini-3.5-flash-lite";
    public string BaseUrl { get; set; } = "https://generativelanguage.googleapis.com";
}
