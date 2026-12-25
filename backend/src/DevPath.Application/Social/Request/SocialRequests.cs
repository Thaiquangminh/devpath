namespace DevPath.Application.Social.Request;

public record MessageRequest(string? Body);

public record ReadRequest(long UpTo);
