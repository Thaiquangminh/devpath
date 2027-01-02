using DevPath.Domain.English;

namespace DevPath.Application.Abstractions.Content;

/// <summary>Nội dung tiếng Anh có sẵn, nạp một lần từ thư mục content/english (sửa file rồi khởi động lại là có hiệu lực).</summary>
public interface IEnglishCatalog
{
    IReadOnlyList<Deck> Decks { get; }
    IReadOnlyList<Passage> Passages { get; }
    IReadOnlyList<GrammarUnit> Grammar { get; }
    IReadOnlyList<DictationSet> Dictation { get; }
    IReadOnlyList<WritingPrompt> Writing { get; }
    /// <summary>Các đề TOEIC (thư mục toeic/, mỗi đề một file), xếp theo tên file.</summary>
    IReadOnlyList<ToeicTest> Toeic { get; }
    /// <summary>Các đề IELTS (thư mục ielts/, mỗi đề một file), xếp theo tên file.</summary>
    IReadOnlyList<IeltsTest> Ielts { get; }
}
