using DevPath.Application.Common.Exceptions;
using DevPath.Application.Quizzes.Request;
using DevPath.Application.Quizzes.Response;
using DevPath.Domain.Learning;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

public class QuizServiceTests
{
    private const string T = Sample.TopicId;
    private static World New() => new(Sample.Topic());

    [Theory]
    [InlineData(14, true)]
    [InlineData(13, false)]
    public async Task Test_tuan_dat_tu_70_phan_tram(int right, bool passed)
    {
        var world = New().Finish(1, 2);
        var result = await world.TakeAsync("week-1", right);
        Assert.Equal((right, 20, passed), (result.Score, result.Total, result.Passed));
    }

    [Theory]
    [InlineData(16, true)]
    [InlineData(15, false)]
    public async Task Thi_vuot_can_80_phan_tram(int right, bool passed)
    {
        var world = New();
        var quiz = await world.Quizzes.GetAsync(T, "week-1");
        Assert.True(quiz.TestOut);
        Assert.Equal(80, quiz.PassPercent);
        Assert.Equal(passed, (await world.TakeAsync("week-1", right)).Passed);
    }

    [Theory]
    [InlineData("week-2")]
    [InlineData("big-4")]
    [InlineData("final")]
    public async Task Khong_vuot_duoc_tuan_sau_test_lon_va_test_cuoi(string quizId)
    {
        var world = New();
        await Assert.ThrowsAsync<LockedException>(() => world.Quizzes.GetAsync(T, quizId));
        await Assert.ThrowsAsync<LockedException>(() => world.Quizzes.SubmitAsync(T, quizId, new SubmitQuizRequest(1, new())));
        Assert.Empty(world.Attempts);
    }

    [Theory]
    [InlineData("day-1")]
    [InlineData("week-9")]
    [InlineData("linh-tinh")]
    public async Task Ma_test_khong_co_thi_404(string quizId) =>
        await Assert.ThrowsAsync<NotFoundException>(() => New().Quizzes.GetAsync(T, quizId));

    private static World WithDayQuiz()
    {
        var files = Sample.Files();
        files["week-01/day-001.md"] += "\n<!-- quiz -->\n" + Sample.DayQuiz(1, 10);
        files["week-01/day-002.md"] += "\n<!-- quiz -->\n" + Sample.DayQuiz(2, 5);
        return new World(DevPath.Application.Library.ContentLoader.LoadTopic(T, files));
    }

    [Fact]
    public async Task Trac_nghiem_ngay_lam_het_cau_cua_ngay_va_cham_70_phan_tram()
    {
        var world = WithDayQuiz();
        var quiz = await world.Quizzes.GetAsync(T, "day-1");
        Assert.Equal((10, 70, false, false), (quiz.Questions.Count, quiz.PassPercent, quiz.Done, quiz.TestOut));
        Assert.All(quiz.Questions, q => Assert.Contains("ngày 1", q.Text));
        Assert.False((await world.TakeAsync("day-1", 6)).Passed);
        Assert.True((await world.TakeAsync("day-1", 7)).Passed);
        Assert.True((await world.Quizzes.GetAsync(T, "day-1")).Done);
        Assert.Equal((14, 10), (world.Points[1].First, world.Points[1].Repeat));

        var day = await world.Days.GetAsync(T, 1);
        Assert.Equal((10, 70, true), (day.Quiz!.Count, day.Quiz.Best, day.Quiz.Passed));
        Assert.Empty(day.Day.Quiz);   // trong đó có đáp án
    }

    [Fact]
    public async Task Trac_nghiem_ngay_khong_mo_bai_sau_va_theo_khoa_bai()
    {
        var world = WithDayQuiz();
        await world.TakeAsync("day-1", 10);
        await Assert.ThrowsAsync<LockedException>(() => world.Quizzes.GetAsync(T, "day-2"));
        await Assert.ThrowsAsync<LockedException>(() => world.Quizzes.SubmitAsync(T, "day-2", new SubmitQuizRequest(1, new())));
        world.Finish(1);
        Assert.Equal(5, (await world.Quizzes.GetAsync(T, "day-2")).Questions.Count);
        await Assert.ThrowsAsync<NotFoundException>(() => world.Finish(2).Quizzes.GetAsync(T, "day-3"));
    }

    [Fact]
    public async Task Nop_lai_de_cu_bi_tu_choi_va_de_moi_co_so_lan_ke_tiep()
    {
        var world = New().Finish(1, 2);
        await world.TakeAsync("week-1", 6);
        await Assert.ThrowsAsync<ConflictException>(() => world.Quizzes.SubmitAsync(T, "week-1", new SubmitQuizRequest(1, new())));
        await Assert.ThrowsAsync<ConflictException>(() => world.Quizzes.SubmitAsync(T, "week-1", new SubmitQuizRequest(5, new())));
        Assert.Equal(2, (await world.Quizzes.GetAsync(T, "week-1")).AttemptNo);
    }

    [Fact]
    public async Task Bo_trong_tinh_la_sai_va_dap_an_la_khong_duoc_diem()
    {
        var world = New().Finish(1, 2);
        var result = await world.Quizzes.SubmitAsync(T, "week-1", new SubmitQuizRequest(1, new() { ["w1-1"] = 99, ["khong-co"] = 0 }));
        Assert.Equal(0, result.Score);
        Assert.False(result.Passed);
    }

    [Fact]
    public async Task On_tap_chi_gom_tuan_da_hoc_xong_hoac_da_thi()
    {
        Assert.Empty(await New().Quizzes.GetReviewAsync(T));
        var pool = await New().Finish(1, 2).Quizzes.GetReviewAsync(T);
        Assert.Equal(20, pool.Count);
        Assert.All(pool, q => Assert.Equal(1, q.Week));
    }

    [Fact]
    public async Task Cau_sai_khi_thi_vao_danh_sach_cau_sai()
    {
        var world = New().Finish(1, 2);
        await world.TakeAsync("week-1", 14);
        var mistakes = await world.Quizzes.GetMistakesAsync();
        Assert.Equal(6, mistakes.Count);
        Assert.All(mistakes, m => Assert.True(m.Question.StillWrong));
    }

    [Fact]
    public async Task On_dung_thi_len_hop_on_sai_thi_ve_hop_0()
    {
        var world = New().Finish(1, 2);
        var right = await world.Quizzes.AnswerReviewAsync(T, "w1-1", new ReviewAnswerRequest(true, World.Today));
        Assert.Equal(0, right.Box);
        Assert.True(right.Due > World.Today);
        Assert.Equal(1, (await world.Quizzes.AnswerReviewAsync(T, "w1-1", new ReviewAnswerRequest(true, World.Today))).Box);
        var wrong = await world.Quizzes.AnswerReviewAsync(T, "w1-1", new ReviewAnswerRequest(false, World.Today));
        Assert.Equal((0, World.Today), (wrong.Box, wrong.Due));
    }

    [Fact]
    public async Task Khong_on_duoc_cau_cua_tuan_chua_hoc()
    {
        var world = New().Finish(1, 2);
        await Assert.ThrowsAsync<NotFoundException>(() => world.Quizzes.AnswerReviewAsync(T, "w2-1", new ReviewAnswerRequest(true, World.Today)));
        await Assert.ThrowsAsync<BadRequestException>(() => world.Quizzes.AnswerReviewAsync(T, "w1-1", new ReviewAnswerRequest(true, World.Today.AddDays(5))));
    }

    [Fact]
    public async Task On_lai_dung_thi_cau_roi_khoi_muc_dang_sai()
    {
        var world = New().Finish(1, 2);
        await world.TakeAsync("week-1", 19);
        var id = Assert.Single(await world.Quizzes.GetMistakesAsync()).Question.Id;
        await world.Quizzes.AnswerReviewAsync(T, id, new ReviewAnswerRequest(true, World.Today));
        Assert.DoesNotContain(await world.Quizzes.GetMistakesAsync(), m => m.Question.StillWrong);
    }

    [Fact]
    public async Task Cau_on_lai_dung_van_o_danh_sach_nhung_khong_con_dang_sai_sai_lai_thi_quay_lai()
    {
        var world = New().Finish(1, 2);
        await world.TakeAsync("week-1", 19);
        var id = Assert.Single(await world.Quizzes.GetMistakesAsync()).Question.Id;
        await world.Quizzes.AnswerReviewAsync(T, id, new ReviewAnswerRequest(true, World.Today));
        Assert.False(Assert.Single(await world.Quizzes.GetMistakesAsync()).Question.StillWrong);
        await world.Quizzes.AnswerReviewAsync(T, id, new ReviewAnswerRequest(false, World.Today));
        Assert.True(Assert.Single(await world.Quizzes.GetMistakesAsync()).Question.StillWrong);
    }

    [Fact]
    public async Task On_dung_roi_thi_lai_sai_thi_tinh_theo_lan_thi_moi_hon()
    {
        var world = New().Finish(1, 2);
        await world.Quizzes.AnswerReviewAsync(T, "w1-1", new ReviewAnswerRequest(true, World.Today));
        Assert.Empty(await world.Quizzes.GetMistakesAsync());
        await world.TakeAsync("week-1", 0);
        var question = (await world.Quizzes.GetReviewAsync(T)).Single(q => q.Id == "w1-1");
        Assert.Equal(world.Attempts[0].Wrong.Contains("w1-1"), question.StillWrong);
    }

    [Fact]
    public async Task Cau_bo_trong_khi_thi_cung_la_cau_sai()
    {
        var world = New().Finish(1, 2);
        await world.Quizzes.SubmitAsync(T, "week-1", new SubmitQuizRequest(1, new()));
        Assert.Equal(20, (await world.Quizzes.GetMistakesAsync()).Count);
    }

    [Fact]
    public async Task Cau_moi_on_sai_chua_tung_thi_van_vao_danh_sach_cau_sai()
    {
        var world = New().Finish(1, 2);
        await world.Quizzes.AnswerReviewAsync(T, "w1-3", new ReviewAnswerRequest(false, World.Today));
        var mistake = Assert.Single(await world.Quizzes.GetMistakesAsync());
        Assert.Equal(("w1-3", 1, true), (mistake.Question.Id, mistake.Question.Wrong, mistake.Question.StillWrong));
    }

    /// <summary>Dòng lịch ôn ghi bởi bản cũ không có last_correct.</summary>
    [Theory]
    [InlineData(1, false)]
    [InlineData(0, true)]
    public async Task Lich_on_ban_cu_hop_0_khong_ro_dung_sai_thi_coi_la_sai(int box, bool stillWrong)
    {
        var world = New().Finish(1, 2);
        world.Cards["w1-2"] = new ReviewCard(T, "w1-2", box, World.Today, null, world.Tick());
        Assert.Equal(stillWrong, (await world.Quizzes.GetReviewAsync(T)).Single(q => q.Id == "w1-2").StillWrong);
    }

    [Fact]
    public async Task So_lan_thi_bi_nhay_thi_lan_ke_tiep_la_lon_nhat_cong_1()
    {
        var world = New().Finish(1, 2);
        world.Attempts.Add(("week-1", 7, 1, 10, false, new(), [], world.Tick()));
        Assert.Equal(8, (await world.Quizzes.GetAsync(T, "week-1")).AttemptNo);
        await world.TakeAsync("week-1", 20);
        Assert.Equal(9, (await world.Quizzes.GetAsync(T, "week-1")).AttemptNo);
    }

    [Fact]
    public async Task Chi_luu_dap_an_cua_cau_co_trong_de()
    {
        var world = New().Finish(1, 2);
        var quiz = await world.Quizzes.GetAsync(T, "week-1");
        var answers = World.Answer(quiz.Questions, 20);
        for (var i = 0; i < 500; i++) answers[$"rac-{i}"] = i;
        await world.Quizzes.SubmitAsync(T, "week-1", new SubmitQuizRequest(1, answers));
        Assert.Equal(20, world.Attempts[0].Answers.Count);
    }

    [Fact]
    public async Task Tong_ket_on_tap_dem_cau_den_han()
    {
        var world = New().Finish(1, 2);
        await world.Quizzes.AnswerReviewAsync(T, "w1-1", new ReviewAnswerRequest(false, World.Today));
        await world.Quizzes.AnswerReviewAsync(T, "w1-2", new ReviewAnswerRequest(true, World.Today));
        var due = Assert.Single(await world.Quizzes.GetReviewSummaryAsync(World.Today));
        Assert.Equal((1, 18), (due.Due, due.Fresh));
    }
}
