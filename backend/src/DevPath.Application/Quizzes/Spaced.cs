using System.Globalization;

namespace DevPath.Application.Quizzes;

/// <summary>
/// Ôn tập ngắt quãng theo FSRS-5 (https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm), tham số mặc định,
/// hai mức chấm: đúng = Good, sai = Again. Mỗi mục nhớ hai số: độ bền trí nhớ S (số ngày để khả năng nhớ còn 90%) và độ khó D (1–10);
/// hẹn ôn lại đúng lúc khả năng nhớ xuống 90%. Sai thì đến hạn ngay hôm nay.
/// <c>Box</c> vẫn là số lần đúng liên tiếp (tối đa 6), dùng cho thống kê "đã thuộc".
/// </summary>
public static class Spaced
{
    public const int MaxBox = 6, MaxInterval = 365;

    private static readonly double[] W =
        [0.40255, 1.18385, 3.173, 15.69105, 7.1949, 0.5345, 1.4604, 0.0046, 1.54575, 0.1192, 1.01925, 1.9395, 0.11, 0.29605, 2.2698, 0.2315, 2.9898, 0.51655, 0.6621];

    private const double Decay = -0.5, Factor = 19.0 / 81;
    private const int Again = 1, Good = 3, Easy = 4;

    /// <summary>Mục đã ôn theo cách cũ (chưa có trạng thái): coi độ bền bằng khoảng cách của hộp đang ở.</summary>
    private static readonly int[] BoxDays = [1, 2, 4, 7, 15, 30, 60];

    /// <param name="memory">Trạng thái đã lưu "S|D|ngày ôn"; null khi chưa ôn lần nào, vừa bị làm sai ở bài kiểm tra, hoặc dữ liệu cũ.</param>
    public static (int Box, DateOnly Due, string Memory) Next(int? box, string? memory, bool correct, DateOnly today)
    {
        var grade = correct ? Good : Again;
        double s, d;
        if (Parse(memory) is { } old)
        {
            var days = Math.Max(0, today.DayNumber - old.Last.DayNumber);
            (s, d) = (Stability(old.S, old.D, days, grade), Difficulty(old.D, grade));
        }
        else if (box is { } b)
        {
            var known = BoxDays[Math.Clamp(b, 0, MaxBox)];
            (s, d) = (Stability(known, InitialDifficulty(Good), known, grade), Difficulty(InitialDifficulty(Good), grade));
        }
        else (s, d) = (W[grade - 1], InitialDifficulty(grade));

        var state = string.Create(CultureInfo.InvariantCulture, $"{s:0.####}|{d:0.####}|{today:yyyy-MM-dd}");
        if (!correct) return (0, today, state);
        var interval = (int)Math.Clamp(Math.Round(s, MidpointRounding.AwayFromZero), 1, MaxInterval);
        return (Math.Min((box ?? -1) + 1, MaxBox), today.AddDays(interval), state);
    }

    private static double InitialDifficulty(int grade) => Math.Clamp(W[4] - Math.Exp(W[5] * (grade - 1)) + 1, 1, 10);

    private static double Difficulty(double d, int grade)
    {
        var damped = d - W[6] * (grade - 3) * (10 - d) / 9;
        return Math.Clamp(W[7] * InitialDifficulty(Easy) + (1 - W[7]) * damped, 1, 10);
    }

    private static double Stability(double s, double d, int days, int grade)
    {
        if (days == 0) return Math.Max(0.1, s * Math.Exp(W[17] * (grade - 3 + W[18])));   // ôn lại trong ngày
        var recall = Math.Pow(1 + Factor * days / s, Decay);
        if (grade == Again)
            return Math.Clamp(W[11] * Math.Pow(d, -W[12]) * (Math.Pow(s + 1, W[13]) - 1) * Math.Exp(W[14] * (1 - recall)), 0.1, s);
        return s * (1 + Math.Exp(W[8]) * (11 - d) * Math.Pow(s, -W[9]) * (Math.Exp(W[10] * (1 - recall)) - 1));
    }

    private static (double S, double D, DateOnly Last)? Parse(string? memory)
    {
        var parts = memory?.Split('|');
        return parts is { Length: 3 }
            && double.TryParse(parts[0], CultureInfo.InvariantCulture, out var s) && s is > 0 and < 100_000
            && double.TryParse(parts[1], CultureInfo.InvariantCulture, out var d) && d is >= 1 and <= 10
            && DateOnly.TryParseExact(parts[2], "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var last)
            ? (s, d, last) : null;
    }
}
