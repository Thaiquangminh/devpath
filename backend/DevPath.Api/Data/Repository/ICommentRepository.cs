using DevPath.Api.Models.Social;

namespace DevPath.Api.Data.Repository;

public interface ICommentRepository
{
    Task<List<Comment>> GetAsync(string topic, int day);
    Task<Comment> AddAsync(int user, string topic, int day, string body);
    Task<(int UserId, string Topic, int Day)?> FindAsync(long id);
    Task DeleteAsync(long id);

    /// <summary>Số bình luận của từng bài trong một chủ đề.</summary>
    Task<Dictionary<int, int>> CountAsync(string topic);
}
