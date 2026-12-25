namespace DevPath.Application.Abstractions.Persistence;

public interface IProgressRepository
{
    /// <summary>Tham số null nghĩa là giữ nguyên giá trị cũ. Lần đầu tick xong lý thuyết/thực hành thì ghi thêm vào nhật ký học.</summary>
    Task SaveAsync(int user, string topic, int day, bool? theory, bool? practice, string? note, bool? bookmarked = null);

    /// <summary>Các ngày có ghi chú hoặc được đánh dấu, ở mọi chủ đề, mới sửa trước.</summary>
    Task<List<(string Topic, int Day, string Note, bool Bookmarked, DateTime UpdatedAt)>> GetMarkedAsync(int user);
}
