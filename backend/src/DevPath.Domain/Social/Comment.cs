namespace DevPath.Domain.Social;

public record Comment(long Id, int UserId, string Author, string Body, DateTime CreatedAt, int AuthorAvatar = 0);
