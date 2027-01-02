using System.Text.Json;
using System.Text.RegularExpressions;

namespace DevPath.Application.Ai;

/// <summary>Đọc câu trả lời của mô hình và chuẩn bị chữ của người học trước khi gửi đi. Mô hình hay trả sai kiểu nên hàm nào cũng có đường lui, không ném lỗi.</summary>
public static partial class AiText
{
    [GeneratedRegex(@"<(?=/?(selection|lesson|exercise|reference|student_answer|history|user_message|word|context|essay)\b)", RegexOptions.IgnoreCase)]
    private static partial Regex OurTag();

    /// <summary>Vô hiệu các thẻ dùng để bao dữ liệu, để chữ của người học không tự đóng thẻ rồi giả làm lệnh.</summary>
    public static string Escape(string text) => OurTag().Replace(text, "&lt;");

    public static string Cut(string text, int max)
    {
        if (text.Length <= max) return text;
        if (char.IsHighSurrogate(text[max - 1])) max--;   // không cắt đôi emoji
        return text[..max] + "…";
    }

    /// <summary>Lấy đối tượng JSON trong câu trả lời (mô hình đôi khi bọc thêm chữ hoặc khối mã).</summary>
    public static JsonElement? ExtractJson(string text)
    {
        var start = text.IndexOf('{');
        var end = text.LastIndexOf('}');
        if (start < 0 || end <= start) return null;
        try
        {
            using var document = JsonDocument.Parse(text[start..(end + 1)]);
            return document.RootElement.Clone();
        }
        catch (JsonException) { return null; }
    }

    public static string Str(JsonElement e, string name) =>
        e.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString()!.Trim() : "";

    /// <summary>Số nguyên; nhận cả số lẻ (7.5) và số viết trong chuỗi ("7", "7/10").</summary>
    public static int? Int(JsonElement e, string name)
    {
        if (!e.TryGetProperty(name, out var v)) return null;
        var text = v.ValueKind switch
        {
            JsonValueKind.Number => v.GetRawText(),
            JsonValueKind.String => v.GetString()!.Split('/')[0].Trim(),
            _ => "",
        };
        return double.TryParse(text, System.Globalization.CultureInfo.InvariantCulture, out var number) && Math.Abs(number) < 1_000_000
            ? (int)Math.Round(number, MidpointRounding.AwayFromZero) : null;
    }

    /// <summary>Số có phần lẻ (band 6.5); nhận cả số viết trong chuỗi.</summary>
    public static double? Number(JsonElement e, string name)
    {
        if (!e.TryGetProperty(name, out var v)) return null;
        var text = v.ValueKind switch
        {
            JsonValueKind.Number => v.GetRawText(),
            JsonValueKind.String => v.GetString()!.Split('/')[0].Trim(),
            _ => "",
        };
        return double.TryParse(text, System.Globalization.CultureInfo.InvariantCulture, out var number) && double.IsFinite(number) ? number : null;
    }

    public static List<string> Strings(JsonElement e, string name, int max) =>
        Items(e, name).Where(x => x.ValueKind == JsonValueKind.String).Select(x => x.GetString()!.Trim()).Where(x => x.Length > 0).Take(max).ToList();

    public static IEnumerable<JsonElement> Objects(JsonElement e, string name, int max) =>
        Items(e, name).Where(x => x.ValueKind == JsonValueKind.Object).Take(max);

    private static IEnumerable<JsonElement> Items(JsonElement e, string name) =>
        e.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.Array ? v.EnumerateArray() : Enumerable.Empty<JsonElement>();
}
