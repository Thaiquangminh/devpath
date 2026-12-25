using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>
/// Các lần làm đề TOEIC (bảng toeic_attempts). Mỗi lần làm có một mã do trình duyệt sinh lúc bắt đầu:
/// gửi lại cùng mã (mạng chập chờn, bấm nộp hai lần) không tạo thêm bản ghi.
/// </summary>
public interface IToeicRepository
{
    /// <returns>Id của lần làm; nếu mã này đã nộp thì trả id cũ và <c>Created</c> = false.</returns>
    Task<(long Id, bool Created)> AddAsync(int user, string token, ToeicAttempt attempt);
    Task<ToeicAttempt?> FindAsync(int user, long id);
    /// <summary>Các lần làm, mới trước. Không kèm điểm từng Part và bài làm (Parts, Answers để trống) cho nhẹ.</summary>
    Task<List<ToeicAttempt>> GetAllAsync(int user, int limit);
}
