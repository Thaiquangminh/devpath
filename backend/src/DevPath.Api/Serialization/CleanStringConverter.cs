using System.Text.Json;
using System.Text.Json.Serialization;

namespace DevPath.Api.Serialization;

/// <summary>
/// Chữ nhận từ trình duyệt: bỏ ký tự \0 (PostgreSQL không lưu được), và báo 400 thay vì 500 khi có mã Unicode hỏng (nửa emoji).
/// </summary>
public sealed class CleanStringConverter : JsonConverter<string>
{
    public override string? Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options) =>
        reader.TokenType == JsonTokenType.String ? Text(ref reader) : throw new JsonException("Cần một chuỗi.");

    public override void Write(Utf8JsonWriter writer, string value, JsonSerializerOptions options) => writer.WriteStringValue(value);

    public override string ReadAsPropertyName(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options) => Text(ref reader);

    public override void WriteAsPropertyName(Utf8JsonWriter writer, string value, JsonSerializerOptions options) => writer.WritePropertyName(value);

    private static string Text(ref Utf8JsonReader reader)
    {
        try { return reader.GetString()!.Replace("\0", ""); }
        catch (InvalidOperationException e) { throw new JsonException("Chuỗi có ký tự không hợp lệ.", e); }
    }
}
