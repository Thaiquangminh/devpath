namespace DevPath.Application.Leaderboard;

/// <summary>
/// Cách tính điểm đua top: điểm tối đa của bài × tỉ lệ đúng. Dưới một nửa số câu đúng thì không có điểm (đoán bừa không lợi).
/// Bài đã từng làm thì tính 70%, vì đáp án đã xem rồi. Đổi các số này thì sửa cả phần dựng lại dữ liệu cũ ở DatabaseInitializer
/// và bảng giải thích ở trang Xếp hạng.
/// </summary>
public static class PointRules
{
    public const int Day = 20, Week = 100, Big = 300, Final = 500, Mock = 100, Quick = 100, ToeicFull = 500, ToeicHalf = 250, ToeicPart = 50, IeltsPaper = 200, IeltsPart = 50;
    /// <summary>Thi thử ít câu hơn số này thì điểm tối đa giảm theo, để chia nhỏ đề không lợi hơn.</summary>
    public const int MockFullCount = 20;
    public const double Repeat = 0.7;

    public static int OfQuiz(string quizId) => quizId == "final" ? Final : quizId.StartsWith("big-") ? Big : quizId.StartsWith("day-") ? Day : Week;

    public static int OfToeic(string mode) => mode switch { "full" => ToeicFull, "listening" or "reading" => ToeicHalf, _ => ToeicPart };

    public static int OfIelts(string mode) => mode is "listening" or "reading" ? IeltsPaper : IeltsPart;

    public static (int First, int Repeat) Points(double max, int score, int total)
    {
        if (total <= 0 || score * 2 < total) return (0, 0);
        var full = max * score / total;
        return (Round(full), Round(full * Repeat));
    }

    private static int Round(double value) => (int)Math.Round(value, MidpointRounding.AwayFromZero);
}
