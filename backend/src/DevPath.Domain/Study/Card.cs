namespace DevPath.Domain.Study;

/// <summary>Thẻ ghi nhớ do người học tự tạo (từ đoạn bôi đen hoặc ghi chú). Ôn bằng cùng thuật toán hộp Leitner với câu hỏi test.</summary>
public record Card(long Id, string TopicId, int Day, string Front, string Back, int? Box, DateOnly Due, DateTime CreatedAt, string? Memory = null);

/// <summary>Đoạn chữ người học tô sáng trong bài. Lưu nội dung và lần xuất hiện thứ mấy của nội dung đó trong bài để tô lại đúng chỗ.</summary>
public record Highlight(long Id, string TopicId, int Day, string Quote, int Occurrence, string Color, DateTime CreatedAt);

public record MockAttempt(long Id, int Score, int Total, int Seconds, DateTime CreatedAt);
