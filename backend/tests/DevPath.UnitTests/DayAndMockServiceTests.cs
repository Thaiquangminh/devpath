using DevPath.Application.Common.Exceptions;
using DevPath.Application.Days.Request;
using DevPath.Application.Mock.Request;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

public class DayServiceTests
{
    private const string T = Sample.TopicId;

    [Fact]
    public async Task Bai_khoa_khong_doc_duoc_va_khong_tick_duoc()
    {
        var world = new World(Sample.Topic());
        await Assert.ThrowsAsync<LockedException>(() => world.Days.GetAsync(T, 2));
        await Assert.ThrowsAsync<LockedException>(() => world.Days.SaveProgressAsync(T, 2, new ProgressUpdateRequest(true, true, null)));
        Assert.Empty(world.Progress);
        await Assert.ThrowsAsync<NotFoundException>(() => world.Days.GetAsync(T, 999));
    }

    [Fact]
    public async Task Tick_du_hai_phan_thi_mo_bai_sau_bo_tick_thi_khoa_lai()
    {
        var world = new World(Sample.Topic());
        await world.Days.SaveProgressAsync(T, 1, new ProgressUpdateRequest(true, null, null));
        await Assert.ThrowsAsync<LockedException>(() => world.Days.GetAsync(T, 2));
        await world.Days.SaveProgressAsync(T, 1, new ProgressUpdateRequest(null, true, null));
        Assert.Equal(2, (await world.Days.GetAsync(T, 2)).Day.Number);
        await world.Days.SaveProgressAsync(T, 1, new ProgressUpdateRequest(false, null, null));
        await Assert.ThrowsAsync<LockedException>(() => world.Days.GetAsync(T, 2));
    }

    [Fact]
    public async Task Ghi_chu_toi_da_5000_ky_tu()
    {
        var world = new World(Sample.Topic());
        await world.Days.SaveProgressAsync(T, 1, new ProgressUpdateRequest(null, null, new string('a', 5000)));
        await Assert.ThrowsAsync<BadRequestException>(() => world.Days.SaveProgressAsync(T, 1, new ProgressUpdateRequest(null, null, new string('a', 5001))));
    }
}

public class MockServiceTests
{
    private const string T = Sample.TopicId;

    [Fact]
    public async Task Chi_thi_thu_duoc_tuan_da_hoc_xong()
    {
        var world = new World(Sample.Topic()).Finish(1, 2);
        Assert.Equal(1, Assert.Single((await world.Mock.GetOptionsAsync(T)).Weeks).Number);
        await Assert.ThrowsAsync<LockedException>(() => world.Mock.StartAsync(T, new StartMockRequest([1, 2], 10)));
        await Assert.ThrowsAsync<BadRequestException>(() => world.Mock.StartAsync(T, new StartMockRequest([], 10)));
    }

    [Fact]
    public async Task Cham_dung_de_da_phat_cau_sai_vao_lich_on_va_khong_nop_hai_lan()
    {
        var world = new World(Sample.Topic()).Finish(1, 2);
        var start = await world.Mock.StartAsync(T, new StartMockRequest([1], 10));
        var submit = new SubmitMockRequest(start.Seed, [1], 10, World.Answer(start.Questions, 6), 60, World.Today);
        var result = await world.Mock.SubmitAsync(T, submit);
        Assert.Equal((6, 10, 60), (result.Score, result.Total, result.Percent));
        Assert.Equal(4, world.Cards.Count);
        Assert.All(world.Cards.Values, c => Assert.Equal((0, World.Today, false), (c.Box, c.Due, c.LastCorrect)));
        await Assert.ThrowsAsync<ConflictException>(() => world.Mock.SubmitAsync(T, submit));
        Assert.Empty(world.Attempts);   // không ảnh hưởng lộ trình
    }
}
