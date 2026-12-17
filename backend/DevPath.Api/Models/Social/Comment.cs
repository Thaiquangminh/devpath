namespace DevPath.Api.Models.Social;

public record Comment(long Id, int UserId, string Author, string Body, DateTime CreatedAt);
