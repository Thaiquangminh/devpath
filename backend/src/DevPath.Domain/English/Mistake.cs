namespace DevPath.Domain.English;

/// <summary>Nơi phát sinh câu sai tiếng Anh, quyết định cách đọc <c>Ref</c>.</summary>
public static class MistakeSource
{
    /// <summary>Ref = "chủ điểm:bài tập".</summary>
    public const string Grammar = "grammar";
    /// <summary>Ref = "bài đọc:câu hỏi".</summary>
    public const string Passage = "passage";
    /// <summary>Ref = "bộ câu:thứ tự câu:thứ tự từ bị khoét".</summary>
    public const string Listening = "listening";
    /// <summary>Ref = "đề:số câu".</summary>
    public const string Toeic = "toeic";
    public const string Ielts = "ielts";
}

/// <summary>Chỉ tới một câu trong nội dung có sẵn. Không lưu chữ của câu: sửa nội dung thì lần ôn sau thấy bản mới.</summary>
public record MistakeKey(string Source, string Ref);

/// <summary>Câu tiếng Anh từng làm sai và lịch ôn của nó (bảng english_mistakes).</summary>
public record EnglishMistake(string Source, string Ref, int Box, DateOnly Due, bool LastCorrect, int WrongCount, DateTime ReviewedAt, string? Memory = null);
