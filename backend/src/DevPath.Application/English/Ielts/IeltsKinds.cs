using DevPath.Domain.English;

namespace DevPath.Application.English.Ielts;

/// <summary>Dạng câu, suy từ cách ra đề. Chế độ luyện một dạng có dạng "r1-tfng": chỉ các câu dạng đó của một bài.</summary>
public static class IeltsKinds
{
    public static readonly string[] All = ["tfng", "matching", "choice", "gap"];

    public static string Of(IeltsGroup group, IeltsQuestion q) =>
        q.Options is not null ? "choice" : group.Options is null ? "gap" : group.Options.Contains("NOT GIVEN") ? "tfng" : "matching";

    /// <summary>Tách "r1-tfng" thành phần và dạng; chế độ thường thì dạng là null.</summary>
    public static (string Part, string? Kind) Split(string mode)
    {
        var dash = mode.IndexOf('-');
        return dash < 0 ? (mode, null) : (mode[..dash], mode[(dash + 1)..]);
    }

    /// <summary>Giữ lại các câu của một dạng; nhóm không còn câu nào thì bỏ.</summary>
    public static List<IeltsGroup> Only(List<IeltsGroup> groups, string kind) =>
        groups.Select(g => g with { Questions = g.Questions.Where(q => Of(g, q) == kind).ToList() }).Where(g => g.Questions.Count > 0).ToList();

    public static bool ValidMode(string? mode)
    {
        if (mode is "listening" or "reading") return true;
        if (mode is null) return false;
        var (part, kind) = Split(mode);
        return part is "l1" or "l2" or "l3" or "l4" or "r1" or "r2" or "r3" && (kind is null || All.Contains(kind));
    }
}
