namespace DevPath.Application.Quizzes.Response;

/// <summary>Câu hỏi để ôn tập (không tính điểm), có sẵn đáp án đúng.</summary>
/// <param name="Options">Thứ tự gốc trong file; giao diện tự xáo.</param>
/// <param name="Wrong">Số lần đã làm sai câu này.</param>
/// <param name="StillWrong">Lần gần nhất gặp câu này vẫn sai (hoặc bỏ trống).</param>
/// <param name="Box">Hộp ôn tập ngắt quãng; null nếu chưa ôn lần nào.</param>
/// <param name="Due">Ngày đến hạn ôn (yyyy-MM-dd); null nếu chưa ôn lần nào (coi như đến hạn).</param>
public record ReviewQuestionResponse(string Id, int Week, string Text, List<string> Options, int Correct, string Explain, int Wrong, bool StillWrong,
    int? Box = null, DateOnly? Due = null, string Body = "");

public record ReviewAnswerRequest(bool Correct, DateOnly Today);

public record ReviewAnswerResponse(int Box, DateOnly Due);

/// <param name="Due">Số câu đã ôn trước đây và đến hạn hôm nay.</param>
/// <param name="Fresh">Số câu chưa ôn lần nào.</param>
public record ReviewSummaryResponse(string TopicId, string Title, int Due, int Fresh);

/// <summary>Câu từng làm sai, kèm chủ đề (trang "Câu sai của tôi" gộp mọi chủ đề).</summary>
public record MistakeResponse(string TopicId, string TopicTitle, ReviewQuestionResponse Question);
