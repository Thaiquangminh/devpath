namespace DevPath.Domain.Learning;

public record Attempt(string QuizId, int Score, int Total, bool Passed, DateTime CreatedAt, int AttemptNo);

/// <summary>Một lần thi kèm kết quả từng câu, để tìm câu làm sai.</summary>
/// <param name="Answered">Id các câu có trả lời.</param>
/// <param name="Wrong">Id các câu sai hoặc bỏ trống, ghi lúc nộp nên sửa bài sau này không làm lệch.</param>
public record AttemptResult(string TopicId, string QuizId, List<string> Answered, List<string> Wrong, DateTime CreatedAt);

/// <summary>Lịch ôn của một câu hỏi.</summary>
/// <param name="LastCorrect">Lần ôn cuối trả lời đúng không; null với dữ liệu ghi trước khi có cột này.</param>
public record ReviewCard(string TopicId, string QuestionId, int Box, DateOnly Due, bool? LastCorrect, DateTime ReviewedAt, string? Memory = null);
