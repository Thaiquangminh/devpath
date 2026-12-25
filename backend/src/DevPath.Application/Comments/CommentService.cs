using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Comments.Response;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Learning;
using DevPath.Domain.Social;

namespace DevPath.Application.Comments;

/// <summary>Thảo luận dưới mỗi bài. Chỉ người đã mở được bài mới đọc và viết được.</summary>
public sealed class CommentService(ITopicCatalog catalog, ILearningStateService learning, ICommentRepository repository, ICurrentUser user)
    : ICommentService
{
    private const int MaxLength = 2000, MaxShown = 200;

    public async Task<List<CommentResponse>> GetAsync(string topicId, int day)
    {
        var (topic, _) = await learning.RequireOpenAsync(catalog, topicId, day);
        return (await repository.GetAsync(topic.Id, day, MaxShown)).Select(ToResponse).ToList();
    }

    public async Task<CommentResponse> AddAsync(string topicId, int day, string? body)
    {
        var (topic, _) = await learning.RequireOpenAsync(catalog, topicId, day);
        var text = (body ?? "").Trim();
        if (text.Length is 0 or > MaxLength) throw new BadRequestException($"Bình luận dài 1–{MaxLength} ký tự.");
        return ToResponse(await repository.AddAsync(user.Id, topic.Id, day, text));
    }

    public async Task DeleteAsync(long id)
    {
        var found = await repository.FindAsync(id) ?? throw new NotFoundException();
        if (found.UserId != user.Id && !user.IsAdmin) throw new ForbiddenException();
        await repository.DeleteAsync(id);
    }

    private CommentResponse ToResponse(Comment c) =>
        new(c.Id, c.Author, c.Body, c.CreatedAt, c.UserId == user.Id, c.UserId == user.Id || user.IsAdmin, c.UserId, c.AuthorAvatar);
}
