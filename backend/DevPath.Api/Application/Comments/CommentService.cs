using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Comments.Response;
using DevPath.Api.Application.Learning;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.Social;

namespace DevPath.Api.Application.Comments;

/// <summary>Thảo luận dưới mỗi bài. Chỉ người đã mở được bài mới đọc và viết được.</summary>
public sealed class CommentService(ITopicCatalog catalog, ILearningStateService learning, ICommentRepository repository, ICurrentUser user)
    : ICommentService
{
    private const int MaxLength = 2000;

    public async Task<List<CommentResponse>> GetAsync(string topicId, int day)
    {
        var topic = await RequireOpenAsync(topicId, day);
        return (await repository.GetAsync(topic, day)).Select(ToResponse).ToList();
    }

    public async Task<CommentResponse> AddAsync(string topicId, int day, string? body)
    {
        var topic = await RequireOpenAsync(topicId, day);
        var text = (body ?? "").Trim();
        if (text.Length is 0 or > MaxLength) throw new BadRequestException($"Bình luận dài 1–{MaxLength} ký tự.");
        return ToResponse(await repository.AddAsync(user.Id, topic, day, text));
    }

    public async Task DeleteAsync(long id)
    {
        var found = await repository.FindAsync(id) ?? throw new NotFoundException();
        if (found.UserId != user.Id && !user.IsAdmin) throw new ForbiddenException();
        await repository.DeleteAsync(id);
    }

    private async Task<string> RequireOpenAsync(string topicId, int day)
    {
        var topic = catalog.GetReady(topicId);
        var node = (await learning.GetAsync(topic)).Nodes.FirstOrDefault(n => n.Id == $"day-{day}") ?? throw new NotFoundException();
        if (node.Status == "locked") throw new LockedException();
        return topic.Id;
    }

    private CommentResponse ToResponse(Comment c) =>
        new(c.Id, c.Author, c.Body, c.CreatedAt, c.UserId == user.Id, c.UserId == user.Id || user.IsAdmin);
}
