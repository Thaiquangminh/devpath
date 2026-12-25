using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Models.Learning;

public record ShuffledQuestion(Question Source, List<string> Options, int Correct)
{
    public static ShuffledQuestion From(Question q, Random random)
    {
        var (options, correct) = Shuffle(q.Options, q.Correct, random);
        return new ShuffledQuestion(q, options, correct);
    }

    /// <summary>Xáo đáp án; trả về danh sách mới và vị trí mới của đáp án đúng. Đổi thứ tự gọi random là đổi mọi đề đã ra.</summary>
    public static (List<string> Options, int Correct) Shuffle(IReadOnlyList<string> options, int correct, Random random)
    {
        var order = Enumerable.Range(0, options.Count).OrderBy(_ => random.Next()).ToList();
        return (order.Select(i => options[i]).ToList(), order.IndexOf(correct));
    }
}
