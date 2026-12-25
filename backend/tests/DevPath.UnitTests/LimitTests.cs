using DevPath.Application.Ai;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Tests.Support;

namespace DevPath.UnitTests;

public class AiLimiterTests
{
    private readonly FakeClock clock = new();

    [Fact]
    public void Moi_nguoi_co_han_muc_rieng_trong_mot_gio()
    {
        var limiter = new AiLimiter(clock);
        for (var i = 0; i < 3; i++) limiter.Take(1, 3, 0);
        Assert.Throws<TooManyRequestsException>(() => limiter.Take(1, 3, 0));
        limiter.Take(2, 3, 0);
        clock.Now = clock.Now.AddMinutes(59);
        Assert.Throws<TooManyRequestsException>(() => limiter.Take(1, 3, 0));
        clock.Now = clock.Now.AddMinutes(1);
        limiter.Take(1, 3, 0);
    }

    [Fact]
    public void Tao_nhieu_tai_khoan_khong_vuot_duoc_tran_chung_moi_ngay()
    {
        var limiter = new AiLimiter(clock);
        for (var user = 1; user <= 5; user++) limiter.Take(user, 60, 5);
        Assert.Throws<TooManyRequestsException>(() => limiter.Take(99, 60, 5));
        clock.Now = clock.Now.AddDays(1);
        limiter.Take(99, 60, 5);
    }

    [Fact]
    public void Luot_bi_tu_choi_khong_tinh_vao_tran_chung()
    {
        var limiter = new AiLimiter(clock);
        limiter.Take(1, 1, 2);
        for (var i = 0; i < 10; i++) Assert.Throws<TooManyRequestsException>(() => limiter.Take(1, 1, 2));
        limiter.Take(2, 1, 2);
    }

    [Fact]
    public void Cau_hinh_0_luot_mot_gio_van_cho_1_luot() => new AiLimiter(clock).Take(1, 0, 0);

    [Fact]
    public async Task Goi_song_song_khong_vuot_han_muc()
    {
        var limiter = new AiLimiter(clock);
        var ok = 0;
        await Parallel.ForEachAsync(Enumerable.Range(0, 200), (i, _) =>
        {
            try { limiter.Take(i % 7, 1000, 50); Interlocked.Increment(ref ok); }
            catch (TooManyRequestsException) { }
            return ValueTask.CompletedTask;
        });
        Assert.Equal(50, ok);
    }
}

public class LoginThrottleTests
{
    private readonly FakeClock clock = new();

    [Fact]
    public void Khoa_tam_sau_10_lan_sai_va_mo_lai_sau_15_phut()
    {
        var throttle = new LoginThrottle(clock);
        for (var i = 0; i < 10; i++) { throttle.Check("minh"); throttle.Fail("minh"); }
        Assert.Throws<TooManyRequestsException>(() => throttle.Check("minh"));
        throttle.Check("nguoi-khac");
        clock.Now = clock.Now.AddMinutes(15);
        throttle.Check("minh");
        throttle.Fail("minh");   // đếm lại từ đầu
        throttle.Check("minh");
    }

    [Fact]
    public void Dang_nhap_dung_thi_xoa_so_lan_sai()
    {
        var throttle = new LoginThrottle(clock);
        for (var i = 0; i < 9; i++) throttle.Fail("minh");
        throttle.Clear("minh");
        for (var i = 0; i < 9; i++) throttle.Fail("minh");
        throttle.Check("minh");
    }
}
