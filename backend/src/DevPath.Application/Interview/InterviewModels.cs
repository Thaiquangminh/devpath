namespace DevPath.Application.Interview;

/// <param name="Role">"ai" (người phỏng vấn) hoặc "user" (ứng viên).</param>
public record InterviewTurn(string? Role, string? Text);

/// <param name="Level">junior, middle, senior.</param>
/// <param name="Language">vi hoặc en.</param>
/// <param name="History">Cả buổi phỏng vấn tới giờ, cũ trước mới sau; rỗng thì AI mở đầu. Server không lưu.</param>
public record InterviewRequest(string? Track, string? Level, string? Language, List<InterviewTurn>? History);

public record InterviewTrackResponse(string Id, string Title, string Description);

public record InterviewOptionsResponse(List<InterviewTrackResponse> Tracks, int Questions);

public record InterviewFix(string Said, string Better, string Why);

/// <param name="Fixes">Lỗi tiếng Anh trong câu vừa trả lời (chỉ có khi phỏng vấn bằng tiếng Anh).</param>
/// <param name="Done">Đã hết số câu hỏi: chỉ còn xem nhận xét.</param>
public record InterviewReplyResponse(string Reply, List<InterviewFix> Fixes, bool Done);

public record InterviewAnswerReview(string Question, string Feedback, string Better);

/// <summary>Nhận xét buổi phỏng vấn. English null khi phỏng vấn bằng tiếng Việt.</summary>
public record InterviewReportResponse(int Knowledge, int Reasoning, int Communication, int? English, string Verdict, string Summary,
    List<string> Strengths, List<string> Improve, List<InterviewAnswerReview> Answers);
