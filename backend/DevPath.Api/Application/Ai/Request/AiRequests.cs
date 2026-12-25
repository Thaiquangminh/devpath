namespace DevPath.Api.Application.Ai.Request;

/// <param name="Mode">simpler (giải thích đơn giản hơn), example (cho ví dụ khác), explain (giải thích), custom (câu hỏi riêng).</param>
public record AskRequest(string? TopicId, int Day, string? Selection, string? Mode, string? Question);

public record GradeRequest(string? TopicId, int Day, string? Answer);

public record CardDraftRequest(string? TopicId, int Day, string? Selection);
