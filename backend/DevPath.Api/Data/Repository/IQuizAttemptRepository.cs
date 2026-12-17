using DevPath.Api.Models.Learning;

namespace DevPath.Api.Data.Repository;

public interface IQuizAttemptRepository
{
    Task<List<Attempt>> GetAsync(int user, string topic);

    /// <summary>Các lần thi kèm câu đã chọn, cũ trước. Dùng để tìm câu làm sai.</summary>
    Task<List<(string QuizId, int AttemptNo, Dictionary<string, int> Answers)>> GetAnswersAsync(int user, string topic);

    /// <summary>Trả về false nếu lần thi này đã được nộp rồi. Nộp thành công thì ghi vào nhật ký học.</summary>
    Task<bool> AddAsync(int user, string topic, string quiz, int attemptNo, int score, int total, bool passed, Dictionary<string, int> answers);
}
