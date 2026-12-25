namespace DevPath.Application.Comments.Response;

public record CommentResponse(long Id, string Author, string Body, DateTime CreatedAt, bool Mine, bool CanDelete, int AuthorId, int AuthorAvatar);
