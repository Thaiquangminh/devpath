using DevPath.Application.Mock;
using DevPath.Application.Quizzes;
using DevPath.Domain.Learning;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

/// <summary>Đề không được lưu mà dựng lại từ seed, nên cùng đầu vào phải luôn ra cùng một đề.</summary>
public class QuizBuilderTests
{
    private static string Print(IEnumerable<ShuffledQuestion> quiz) =>
        string.Join("\n", quiz.Select(q => $"{q.Source.Id}:{string.Join("|", q.Options)}:{q.Correct}"));

    [Theory]
    [InlineData("week-2", 40)]
    [InlineData("big-4", 100)]
    [InlineData("final", 120)]
    public void Dung_so_cau_khong_lap_va_lap_lai_duoc(string quizId, int count)
    {
        var topic = Sample.Topic(questions: 44);
        var quiz = QuizBuilder.Build(topic, quizId, 1);
        Assert.Equal(count, quiz.Count);
        Assert.Equal(count, quiz.Select(q => q.Source.Id).Distinct().Count());
        Assert.Equal(Print(quiz), Print(QuizBuilder.Build(Sample.Topic(questions: 44), quizId, 1)));
    }

    [Fact]
    public void Lan_thi_khac_thi_de_khac() =>
        Assert.NotEqual(Print(QuizBuilder.Build(Sample.Topic(), "week-1", 1)), Print(QuizBuilder.Build(Sample.Topic(), "week-1", 2)));

    [Fact]
    public void Dap_an_dung_van_dung_sau_khi_xao() =>
        Assert.All(QuizBuilder.Build(Sample.Topic(), "final", 3), q => Assert.StartsWith("Đúng", q.Options[q.Correct]));

    [Fact]
    public void Test_tuan_chi_lay_cau_cua_tuan_do_va_test_lon_khong_lay_tuan_5()
    {
        Assert.All(QuizBuilder.Build(Sample.Topic(), "week-3", 1), q => Assert.StartsWith("w3-", q.Source.Id));
        Assert.DoesNotContain(QuizBuilder.Build(Sample.Topic(), "big-4", 1), q => q.Source.Id.StartsWith("w5-"));
    }

    /// <summary>
    /// Chốt cách xáo hiện tại. Nếu test này đỏ thì mọi lần thi cũ sẽ bị chấm lại sai (lịch sử chỉ lưu số lần thi và đáp án đã chọn).
    /// </summary>
    [Fact]
    public void Cach_xao_khong_duoc_doi_giua_cac_phien_ban()
    {
        var first = QuizBuilder.Build(Sample.Topic(questions: 12), "week-1", 1).Take(3).Select(q => $"{q.Source.Id}/{q.Correct}");
        Assert.Equal("w1-10/2 w1-8/0 w1-6/3", string.Join(" ", first));
    }

    [Fact]
    public void De_thi_thu_lap_lai_duoc_theo_seed_va_chi_lay_tuan_da_chon()
    {
        var a = MockBuilder.Build(Sample.Topic(), [1, 3], 15, 42);
        var b = MockBuilder.Build(Sample.Topic(), [1, 3], 15, 42);
        Assert.Equal(15, a.Count);
        Assert.Equal(Print(a.Select(x => x.Question)), Print(b.Select(x => x.Question)));
        Assert.All(a, x => Assert.Contains(x.Week, new[] { 1, 3 }));
        Assert.All(a, x => Assert.StartsWith("Đúng", x.Question.Options[x.Question.Correct]));
    }
}
