namespace DevPath.Application.English.Request;

// Từ vựng
public record AddWordRequest(string? Word, string? Pos, string? Meaning, string? Example, string? Source, DateOnly Today);
public record ReviewWordRequest(bool Correct, DateOnly Today);
public record AddDeckRequest(DateOnly Today);

// Bài đọc
public record AnswersRequest(Dictionary<string, int>? Answers, DateOnly? Today = null);
/// <param name="Accuracy">Phần trăm từ đọc đúng (0–100), tính ở trình duyệt từ kết quả nhận giọng nói.</param>
public record ReadingLogRequest(int Accuracy, int Seconds);

// Ngữ pháp: câu chọn đáp án gửi chỉ số ("2"), câu điền gửi chữ đã gõ
public record GrammarAnswersRequest(Dictionary<string, string>? Answers, DateOnly? Today = null);

// Nghe chép và nói theo: điểm do trình duyệt tính (so câu gõ hoặc câu nói với câu gốc)
/// <param name="Mode">"dictation" (nghe chép) hoặc "shadowing" (nói theo).</param>
public record ListeningLogRequest(string? Mode, int Score);

// Thi thử
public record TestSubmitRequest(int Seed, Dictionary<string, int>? Answers, int Seconds, DateOnly? Today = null);

// TOEIC
/// <param name="Mode">full, listening, reading hoặc part1–part7.</param>
/// <param name="Token">Mã lần làm do trình duyệt sinh lúc bắt đầu; nộp lại cùng mã thì trả kết quả cũ, không tạo bản ghi mới.</param>
/// <param name="Answers">Số câu → chỉ số lựa chọn (0 là A).</param>
public record ToeicSubmitRequest(string? Mode, string? Token, Dictionary<string, int>? Answers, int Seconds, DateOnly? Today = null);

// Câu từng làm sai (tự chấm ở trình duyệt, như ôn tập phần lập trình)
public record ReviewMistakeRequest(string? Source, string? Ref, bool Correct, DateOnly Today);

// Nhật ký cho hoạt động chấm ở trình duyệt (bài kiểm tra từ vựng)
public record LogRequest(string? Kind, int Score);

// Luyện viết
public record WritingCheckRequest(string? Text);

// Trợ lý
public record DefineRequest(string? Word, string? Context);
public record ChatTurn(string? Role, string? Text);
/// <param name="History">Các lượt gần nhất, cũ trước mới sau; rỗng thì AI mở đầu cuộc trò chuyện.</param>
public record ChatRequest(string? Scenario, List<ChatTurn>? History);
