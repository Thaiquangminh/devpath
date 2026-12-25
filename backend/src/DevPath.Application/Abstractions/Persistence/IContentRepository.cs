namespace DevPath.Application.Abstractions.Persistence;

public interface IContentRepository
{
    /// <summary>topic id → (đường dẫn file → nội dung).</summary>
    Task<Dictionary<string, Dictionary<string, string>>> GetAllAsync();

    /// <summary>Các file của một chủ đề; rỗng nếu chưa có.</summary>
    Task<Dictionary<string, string>> GetAsync(string topicId);

    /// <summary>topic id → (số file, có file nguồn một-file hay không).</summary>
    Task<Dictionary<string, (int Files, bool Single)>> CountAsync();

    /// <summary>Thêm mới hoặc ghi đè các file, trong một giao dịch.</summary>
    /// <param name="replace">true: xóa các file cũ không còn trong bộ mới.</param>
    Task SaveAsync(string topicId, IReadOnlyDictionary<string, string> files, bool replace = false);

    Task<bool> DeleteTopicAsync(string topicId);
}
