namespace DevPath.Application.English.Ielts;

/// <summary>
/// Quy số câu đúng (trên 40) ra band. Bảng thật thay đổi theo từng đề và không công bố đầy đủ, nên đây là ước tính
/// theo các mốc IELTS thường nêu cho Listening và Academic Reading.
/// </summary>
public static class IeltsBand
{
    private static readonly (int Raw, double Band)[] ListeningTable =
        [(39, 9), (37, 8.5), (35, 8), (32, 7.5), (30, 7), (26, 6.5), (23, 6), (18, 5.5), (16, 5), (13, 4.5), (11, 4), (8, 3.5), (6, 3), (4, 2.5)];

    private static readonly (int Raw, double Band)[] ReadingTable =
        [(39, 9), (37, 8.5), (35, 8), (33, 7.5), (30, 7), (27, 6.5), (23, 6), (19, 5.5), (15, 5), (13, 4.5), (10, 4), (8, 3.5), (6, 3), (4, 2.5)];

    public static double Listening(int raw) => Of(ListeningTable, raw);

    public static double Reading(int raw) => Of(ReadingTable, raw);

    /// <summary>Làm tròn đến nửa band như IELTS: .25 lên .5, .75 lên số nguyên.</summary>
    public static double Round(double value) => Math.Floor(value * 2 + 0.5) / 2;

    private static double Of((int Raw, double Band)[] table, int raw)
    {
        foreach (var (least, band) in table)
            if (raw >= least) return band;
        return raw > 0 ? 2 : 0;
    }
}
