using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;

namespace DevPath.Api.Application.Search;

/// <summary>So khớp không phân biệt dấu tiếng Việt và hoa thường ("cau lenh" tìm được "Câu lệnh").</summary>
public static partial class TextSearch
{
    [GeneratedRegex(@"```.*?```", RegexOptions.Singleline)]
    private static partial Regex CodeBlock();
    [GeneratedRegex(@"<!--.*?-->|!?\[([^\]]*)\]\([^)]*\)|[#*_`>|~]+")]
    private static partial Regex MarkdownMarks();
    [GeneratedRegex(@"\s+")]
    private static partial Regex Spaces();

    /// <summary>Bỏ dấu từng ký tự, giữ nguyên độ dài để vị trí khớp dùng lại được trên chuỗi gốc.</summary>
    public static string Fold(string text)
    {
        var result = new StringBuilder(text.Length);
        foreach (var c in text)
        {
            if (c < 128) { result.Append(char.ToLowerInvariant(c)); continue; }
            if (c is 'đ' or 'Đ') { result.Append('d'); continue; }
            var bare = c.ToString().Normalize(NormalizationForm.FormD)
                .Where(x => CharUnicodeInfo.GetUnicodeCategory(x) != UnicodeCategory.NonSpacingMark).ToArray();
            result.Append(char.ToLowerInvariant(bare.Length == 1 ? bare[0] : c));
        }
        return result.ToString();
    }

    /// <summary>Vị trí khớp đầu tiên từ <paramref name="from"/>, chỉ tính chỗ bắt đầu một từ ("chi" khớp "chỉ mục" nhưng không khớp "caching").</summary>
    public static int WordIndex(string folded, string term, int from = 0)
    {
        for (var i = folded.IndexOf(term, from, StringComparison.Ordinal); i >= 0; i = folded.IndexOf(term, i + 1, StringComparison.Ordinal))
            if (i == 0 || !char.IsLetterOrDigit(folded[i - 1])) return i;
        return -1;
    }

    public static int Count(string folded, string term)
    {
        var n = 0;
        for (var i = WordIndex(folded, term); i >= 0; i = WordIndex(folded, term, i + term.Length)) n++;
        return n;
    }

    public static string[] Terms(string query) =>
        Fold(query).Split(' ', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Distinct().Take(8).ToArray();

    /// <summary>Markdown → chữ thường một dòng (bỏ khối code, ký hiệu định dạng, đường dẫn).</summary>
    public static string Plain(string markdown) =>
        Spaces().Replace(MarkdownMarks().Replace(CodeBlock().Replace(markdown, " "), "$1"), " ").Trim();

    /// <summary>Đoạn trích quanh chỗ khớp đầu tiên; không khớp thì lấy đầu văn bản.</summary>
    public static string Snippet(string plain, string[] terms, int width = 160)
    {
        var folded = Fold(plain);
        var phrase = WordIndex(folded, string.Join(' ', terms));
        var at = phrase >= 0 ? phrase : terms.Select(t => WordIndex(folded, t)).Where(i => i >= 0).DefaultIfEmpty(0).Min();
        var start = Math.Max(0, at - width / 3);
        if (start > 0) { var space = plain.IndexOf(' ', start); if (space > 0 && space < at) start = space + 1; }
        var end = Math.Min(plain.Length, start + width);
        return (start > 0 ? "…" : "") + plain[start..end].Trim() + (end < plain.Length ? "…" : "");
    }
}
