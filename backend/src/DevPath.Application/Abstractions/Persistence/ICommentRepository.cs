using DevPath.Domain.Social;

namespace DevPath.Application.Abstractions.Persistence;

public interface ICommentRepository
{
    /// <summary>Các bình luận mới nhất của một bài, xếp cũ trước.</summary>
    Task<List<Comment>> GetAsync(string topic, int day, int limit);
    Task<Comment> AddAsync(int user, string topic, int day, string body);
    Task<(int UserId, string Topic, int Day)?> FindAsync(long id);
    Task DeleteAsync(long id);
}
