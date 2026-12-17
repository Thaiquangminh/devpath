using DevPath.Api.Application.Notes.Response;

namespace DevPath.Api.Application.Notes;

public interface INoteService
{
    /// <summary>Mọi bài có ghi chú hoặc được đánh dấu, mới sửa trước.</summary>
    Task<List<NoteResponse>> GetAllAsync();
}
