using System.Text;

namespace DevPath.Api.Application.English;

/// <summary>Tiện ích so khớp chữ tiếng Anh do người học gõ.</summary>
public static class EnglishText
{
    /// <summary>Chuẩn hóa để so đáp án điền: chữ thường, dấu nháy cong thành thẳng, gộp khoảng trắng, bỏ dấu câu ở cuối.</summary>
    public static string Normalize(string? text)
    {
        var sb = new StringBuilder();
        var space = false;
        foreach (var ch in (text ?? "").Trim().ToLowerInvariant())
        {
            var c = ch is '\u2019' or '\u2018' or '`' ? '\'' : ch;
            if (char.IsWhiteSpace(c)) { space = sb.Length > 0; continue; }
            if (space) { sb.Append(' '); space = false; }
            sb.Append(c);
        }
        return sb.ToString().TrimEnd('.', '!', '?', ',', ';', ' ');
    }

    public static int WordCount(string text) => text.Split(new[] { ' ', '\n', '\t' }, StringSplitOptions.RemoveEmptyEntries).Length;

    public static string Cut(string? text, int max) { var t = (text ?? "").Trim(); return t.Length <= max ? t : t[..(char.IsHighSurrogate(t[max - 1]) ? max - 1 : max)]; }
}
