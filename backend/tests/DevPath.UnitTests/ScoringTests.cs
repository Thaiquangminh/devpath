using DevPath.Application.Abstractions.Content;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Grammar;
using DevPath.Application.English.Test;
using DevPath.Application.English.Toeic;
using DevPath.Application.Quizzes;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.UnitTests;

/// <summary>Các hàm tính điểm và lịch ôn thuần, không đụng database.</summary>
public class ScoringTests
{
    [Fact]
    public void Lich_on_ngat_quang()
    {
        var today = new DateOnly(2026, 1, 1);
        int? box = null;
        foreach (var days in new[] { 1, 2, 4, 7, 15, 30, 60, 60 })
        {
            var (next, due) = Spaced.Next(box, true, today);
            Assert.Equal(today.AddDays(days), due);
            box = next;
        }
        Assert.Equal((0, today), Spaced.Next(box, false, today));
    }

    [Fact]
    public void Ngay_cua_trinh_duyet_chi_lech_mot_ngay()
    {
        var utc = DateOnly.FromDateTime(DateTime.UtcNow);
        Assert.Equal(utc.AddDays(1), ClientDate.Check(utc.AddDays(1)));
        Assert.Throws<BadRequestException>(() => ClientDate.Check(utc.AddDays(3)));
        Assert.Throws<BadRequestException>(() => ClientDate.Check(utc.AddDays(-3)));
    }

    [Theory]
    [InlineData(0, 5, 5)]
    [InlineData(50, 255, 215)]
    [InlineData(100, 495, 495)]
    public void Quy_doi_diem_toeic(int raw, int listening, int reading)
    {
        Assert.Equal(listening, ToeicScore.Listening(raw));
        Assert.Equal(reading, ToeicScore.Reading(raw));
    }

    [Fact]
    public void Diem_toeic_khong_giam_khi_dung_them_cau()
    {
        for (var i = 1; i <= 100; i++)
        {
            Assert.True(ToeicScore.Listening(i) >= ToeicScore.Listening(i - 1));
            Assert.True(ToeicScore.Reading(i) >= ToeicScore.Reading(i - 1));
            Assert.Equal(0, ToeicScore.Reading(i) % 5);
        }
        Assert.Equal(5, ToeicScore.Listening(3, 0));
    }

    [Theory]
    [InlineData("  Have   been. ", true)]
    [InlineData("HAVE BEEN", true)]
    [InlineData("has been", false)]
    [InlineData("", false)]
    [InlineData(".", false)]
    public void Cham_cau_dien(string given, bool ok) =>
        Assert.Equal(ok, GrammarService.Check(new GrammarExercise("e", "gap", "", null, 0, ["have been"], ""), given).Correct);

    [Fact]
    public void Cau_dien_nhan_dau_nhay_cong() =>
        Assert.True(GrammarService.Check(new GrammarExercise("e", "gap", "", null, 0, ["don't"], ""), "don’t").Correct);

    [Theory]
    [InlineData("1", true)]
    [InlineData("0", false)]
    [InlineData("9", false)]
    [InlineData("", false)]
    [InlineData("b", false)]
    public void Cham_cau_chon(string given, bool ok)
    {
        var answer = GrammarService.Check(new GrammarExercise("e", "choice", "", ["a", "b"], 1, null, ""), given);
        Assert.Equal(ok, answer.Correct);
        Assert.Equal("b", answer.Expected);
    }

    [Fact]
    public void De_thi_tieng_anh_lap_lai_duoc_theo_seed()
    {
        var catalog = new SmallCatalog();
        static string Print(List<BuiltPart> parts) => System.Text.Json.JsonSerializer.Serialize(parts);
        Assert.Equal(Print(EnglishTestBuilder.Build(catalog, 7)), Print(EnglishTestBuilder.Build(catalog, 7)));
        Assert.NotEqual(Print(EnglishTestBuilder.Build(catalog, 7)), Print(EnglishTestBuilder.Build(catalog, 8)));
        var grammar = EnglishTestBuilder.Build(catalog, 7).Single(p => p.Kind == "grammar");
        Assert.All(grammar.Questions, q => Assert.Equal("đúng", q.Options[q.Correct]));
    }

    private sealed class SmallCatalog : IEnglishCatalog
    {
        public IReadOnlyList<Deck> Decks { get; } = [new("d", "D", "B1", "", Enumerable.Range(1, 20).Select(i => new DeckWord($"word{i}", "n", $"nghĩa {i}", "")).ToList())];
        public IReadOnlyList<Passage> Passages { get; } = [];
        public IReadOnlyList<GrammarUnit> Grammar { get; } = [new("g", "G", "B1", "", [],
            Enumerable.Range(1, 12).Select(i => new GrammarExercise($"e{i}", "choice", $"Câu {i}", ["sai", "đúng", "sai nữa"], 1, null, "")).ToList())];
        public IReadOnlyList<DictationSet> Dictation { get; } = [];
        public IReadOnlyList<WritingPrompt> Writing => [];
        public IReadOnlyList<ToeicTest> Toeic { get; } = [];
    }
}
