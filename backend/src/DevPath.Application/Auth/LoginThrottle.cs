using DevPath.Application.Common.Exceptions;

namespace DevPath.Application.Auth;

/// <summary>
/// Khóa tạm một tên đăng nhập khi sai mật khẩu nhiều lần, để dò mật khẩu từ nhiều địa chỉ IP cũng không nhanh hơn.
/// Tính cho cả tên không tồn tại, nên không lộ tên nào có thật. Phiên đang đăng nhập không bị ảnh hưởng.
/// </summary>
public sealed class LoginThrottle(TimeProvider clock)
{
    public const int MaxFailures = 10;
    public static readonly TimeSpan Window = TimeSpan.FromMinutes(15);
    private const int MaxNames = 10_000;

    private readonly object gate = new();
    private readonly Dictionary<string, (int Count, DateTimeOffset Since)> failures = new();

    public void Check(string username)
    {
        lock (gate)
            if (failures.TryGetValue(username, out var f) && f.Count >= MaxFailures && clock.GetUtcNow() - f.Since < Window)
                throw new TooManyRequestsException("Sai mật khẩu quá nhiều lần. Hãy thử lại sau 15 phút.");
    }

    public void Fail(string username)
    {
        var now = clock.GetUtcNow();
        lock (gate)
        {
            if (failures.Count >= MaxNames)
                foreach (var old in failures.Where(f => now - f.Value.Since >= Window).Select(f => f.Key).ToList()) failures.Remove(old);
            if (failures.Count >= MaxNames) failures.Clear();
            failures[username] = failures.TryGetValue(username, out var f) && now - f.Since < Window ? (f.Count + 1, f.Since) : (1, now);
        }
    }

    public void Clear(string username)
    {
        lock (gate) failures.Remove(username);
    }
}
