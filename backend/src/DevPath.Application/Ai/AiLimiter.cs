using DevPath.Application.Common.Exceptions;

namespace DevPath.Application.Ai;

/// <summary>
/// Hai trần cho việc gọi trợ lý: mỗi người trong một giờ, và cả server trong một ngày (UTC) để tạo thêm tài khoản cũng không vượt được.
/// Đếm trong bộ nhớ; khởi động lại server thì đếm lại từ đầu.
/// </summary>
public sealed class AiLimiter(TimeProvider clock)
{
    private readonly object gate = new();
    private readonly Dictionary<int, Queue<DateTime>> calls = new();
    private DateOnly day;
    private int today;

    /// <param name="perDay">Số lượt của cả server mỗi ngày; 0 hoặc âm là không giới hạn.</param>
    public void Take(int user, int perHour, int perDay)
    {
        perHour = Math.Max(1, perHour);
        var now = clock.GetUtcNow().UtcDateTime;
        lock (gate)
        {
            if (DateOnly.FromDateTime(now) != day)
            {
                day = DateOnly.FromDateTime(now);
                today = 0;
                foreach (var old in calls.Where(c => c.Value.Count == 0 || c.Value.Last() < now.AddHours(-1)).Select(c => c.Key).ToList()) calls.Remove(old);
            }
            if (!calls.TryGetValue(user, out var queue)) calls[user] = queue = new Queue<DateTime>();
            while (queue.Count > 0 && queue.Peek() <= now.AddHours(-1)) queue.Dequeue();
            if (queue.Count >= perHour)
                throw new TooManyRequestsException($"Bạn đã dùng hết {perHour} lượt hỏi trợ lý trong một giờ. Hãy thử lại sau.");
            if (perDay > 0 && today >= perDay)
                throw new TooManyRequestsException("Trợ lý đã hết lượt dùng chung của hôm nay. Hãy quay lại vào ngày mai.");
            queue.Enqueue(now);
            today++;
        }
    }
}
