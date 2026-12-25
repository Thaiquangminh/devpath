using DevPath.Application.Notes.Response;

namespace DevPath.Application.Notes;

public interface INoteService
{
    /// <summary>Mọi bài có ghi chú hoặc được đánh dấu, mới sửa trước.</summary>
    Task<List<NoteResponse>> GetAllAsync();
}
