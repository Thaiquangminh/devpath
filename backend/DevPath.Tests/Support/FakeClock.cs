namespace DevPath.Tests.Support;

/// <summary>Đồng hồ chỉnh tay cho test giới hạn theo thời gian.</summary>
public sealed class FakeClock : TimeProvider
{
    public DateTimeOffset Now { get; set; } = new(2026, 1, 1, 10, 0, 0, TimeSpan.Zero);
    public override DateTimeOffset GetUtcNow() => Now;
}
