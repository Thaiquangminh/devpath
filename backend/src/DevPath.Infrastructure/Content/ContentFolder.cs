namespace DevPath.Infrastructure.Content;

/// <summary>Đường dẫn tuyệt đối tới thư mục content/ (cấu hình <c>ContentDir</c>, tính từ thư mục chạy của DevPath.Api).</summary>
public sealed record ContentFolder(string Path);
