using System.Buffers.Binary;

namespace DevPath.Application.Auth;

/// <summary>Đọc loại và kích thước thật của ảnh từ phần đầu file, không tin tên file hay Content-Type người gửi đặt.</summary>
public static class ImageCheck
{
    /// <summary>Null nếu không phải PNG, JPEG hoặc WebP đọc được.</summary>
    public static (string ContentType, int Width, int Height)? Read(ReadOnlySpan<byte> d)
    {
        if (d.Length >= 24 && d[..8].SequenceEqual(PngMark) && d[12..16].SequenceEqual("IHDR"u8))
            return Sized("image/png", BinaryPrimitives.ReadInt32BigEndian(d[16..]), BinaryPrimitives.ReadInt32BigEndian(d[20..]));
        if (d.Length >= 30 && d[..4].SequenceEqual("RIFF"u8) && d[8..12].SequenceEqual("WEBP"u8)) return Webp(d);
        if (d.Length >= 4 && d[0] == 0xFF && d[1] == 0xD8) return Jpeg(d);
        return null;
    }

    private static ReadOnlySpan<byte> PngMark => [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

    private static (string, int, int)? Sized(string type, int w, int h) => w > 0 && h > 0 ? (type, w, h) : null;

    private static (string, int, int)? Webp(ReadOnlySpan<byte> d)
    {
        var kind = d[12..16];
        if (kind.SequenceEqual("VP8X"u8)) return Sized("image/webp", 1 + (d[24] | d[25] << 8 | d[26] << 16), 1 + (d[27] | d[28] << 8 | d[29] << 16));
        if (kind.SequenceEqual("VP8L"u8) && d[20] == 0x2F)
        {
            var bits = BinaryPrimitives.ReadUInt32LittleEndian(d[21..]);
            return Sized("image/webp", (int)(bits & 0x3FFF) + 1, (int)(bits >> 14 & 0x3FFF) + 1);
        }
        if (kind.SequenceEqual("VP8 "u8)) return Sized("image/webp", BinaryPrimitives.ReadUInt16LittleEndian(d[26..]) & 0x3FFF, BinaryPrimitives.ReadUInt16LittleEndian(d[28..]) & 0x3FFF);
        return null;
    }

    private static (string, int, int)? Jpeg(ReadOnlySpan<byte> d)
    {
        var i = 2;
        while (i + 9 < d.Length)
        {
            if (d[i] != 0xFF) return null;
            var marker = d[i + 1];
            if (marker == 0xFF) { i++; continue; }
            // SOF0–SOF15 trừ bảng Huffman (C4), JPG (C8), DAC (CC): khung chứa kích thước ảnh
            if (marker is >= 0xC0 and <= 0xCF and not (0xC4 or 0xC8 or 0xCC))
                return Sized("image/jpeg", BinaryPrimitives.ReadUInt16BigEndian(d[(i + 7)..]), BinaryPrimitives.ReadUInt16BigEndian(d[(i + 5)..]));
            var length = BinaryPrimitives.ReadUInt16BigEndian(d[(i + 2)..]);
            if (length < 2) return null;
            i += 2 + length;
        }
        return null;
    }
}
