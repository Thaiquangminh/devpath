namespace DevPath.Application.Ai.Request;

/// <param name="Mode">simpler (giải thích đơn giản hơn), example (cho ví dụ khác), explain (giải thích), custom (câu hỏi riêng).</param>
/// <param name="History">Các câu đã hỏi về cùng đoạn này, cũ trước mới sau; rỗng khi hỏi lần đầu.</param>
public record AskRequest(string? TopicId, int Day, string? Selection, string? Mode, string? Question, List<AskExchange>? History = null);

public record AskExchange(string? Question, string? Answer);

public record GradeRequest(string? TopicId, int Day, string? Answer);

public record CardDraftRequest(string? TopicId, int Day, string? Selection);
