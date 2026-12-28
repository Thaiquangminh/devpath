namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Một lần thi ghi bởi bản cũ: chưa lưu câu sai, đáp án còn theo mã câu kiểu cũ.</summary>
public record OldAttempt(long Id, string TopicId, string QuizId, int AttemptNo, Dictionary<string, int> Answers, int Total);

/// <summary>Đọc và chuyển dữ liệu cũ dùng mã câu hỏi theo vị trí. Chỉ dùng bởi QuestionIdUpgrade.</summary>
public interface IQuestionIdRepository
{
    Task<List<OldAttempt>> GetOldAttemptsAsync(string[] topics);

    /// <summary>Ghi đáp án theo mã mới và danh sách câu sai; đổi mã câu trong lịch ôn. Tất cả trong một giao dịch.</summary>
    Task SaveAsync(IReadOnlyList<(long Id, Dictionary<string, int> Answers, List<string> Wrong)> attempts,
        IReadOnlyList<(string Topic, string Old, string New)> renamed);
}
