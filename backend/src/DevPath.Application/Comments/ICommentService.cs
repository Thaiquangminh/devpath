using DevPath.Application.Comments.Response;

namespace DevPath.Application.Comments;

public interface ICommentService
{
    Task<List<CommentResponse>> GetAsync(string topicId, int day);
    Task<CommentResponse> AddAsync(string topicId, int day, string? body);

    /// <summary>Người viết hoặc quản trị viên mới xóa được.</summary>
    Task DeleteAsync(long id);
}
