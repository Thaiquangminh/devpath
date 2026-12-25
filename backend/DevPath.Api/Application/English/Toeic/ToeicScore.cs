namespace DevPath.Api.Application.English.Toeic;

/// <summary>
/// Quy đổi số câu đúng (0–100 mỗi phần) sang thang 5–495. Đây là bảng ước tính theo các mốc thường gặp,
/// không phải bảng chính thức của ETS (ETS quy đổi riêng cho từng đề). Điểm làm tròn tới bội số của 5.
/// </summary>
public static class ToeicScore
{
    private static readonly (int Raw, int Scaled)[] ListeningTable =
        [(0, 5), (10, 25), (20, 70), (30, 135), (40, 195), (50, 255), (60, 315), (70, 375), (80, 425), (90, 470), (96, 495), (100, 495)];

    private static readonly (int Raw, int Scaled)[] ReadingTable =
        [(0, 5), (10, 15), (20, 50), (30, 105), (40, 160), (50, 215), (60, 275), (70, 335), (80, 390), (90, 440), (97, 495), (100, 495)];

    /// <param name="raw">Số câu đúng.</param>
    /// <param name="total">Số câu của phần (đề chuẩn là 100); khác 100 thì quy về thang 100 trước.</param>
    public static int Listening(int raw, int total = 100) => Scale(ListeningTable, raw, total);

    public static int Reading(int raw, int total = 100) => Scale(ReadingTable, raw, total);

    private static int Scale((int Raw, int Scaled)[] table, int raw, int total)
    {
        if (total <= 0) return 5;
        var x = Math.Clamp(raw * 100.0 / total, 0, 100);
        for (var i = 1; i < table.Length; i++)
        {
            var (r0, s0) = table[i - 1];
            var (r1, s1) = table[i];
            if (x > r1) continue;
            var y = s0 + (s1 - s0) * (x - r0) / (r1 - r0);
            return Math.Clamp((int)Math.Round(y / 5, MidpointRounding.AwayFromZero) * 5, 5, 495);
        }
        return 495;
    }
}
