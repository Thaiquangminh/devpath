namespace DevPath.Api.Application.Quizzes;

/// <summary>
/// Ôn tập ngắt quãng kiểu hộp Leitner. Đúng thì lên hộp, lần ôn sau cách xa hơn (1, 2, 4, 7, 15, 30, 60 ngày);
/// sai thì về hộp 0 và đến hạn ngay hôm nay.
/// </summary>
public static class Spaced
{
    public static readonly int[] Days = [1, 2, 4, 7, 15, 30, 60];

    public static (int Box, DateOnly Due) Next(int? box, bool correct, DateOnly today)
    {
        if (!correct) return (0, today);
        var next = Math.Min((box ?? -1) + 1, Days.Length - 1);
        return (next, today.AddDays(Days[next]));
    }
}
