---
title: Bài test cuối khóa: Thuật toán và phỏng vấn coding
---

<!-- exercise -->
Làm trong 120 phút, chia thành ba phần như một buổi phỏng vấn thật. Viết bằng C#, nói thành tiếng khi nghĩ.

**Phần A: nhận dạng (20 phút).** Nêu thuật toán và độ phức tạp, không cần viết mã:
1. Khoảng cách từ mỗi ô trống tới trạm sạc gần nhất trên lưới.
2. Đếm số cách trả đúng số tiền S với các mệnh giá cho trước.
3. Hai tài khoản có cùng một mạng quen biết không, quan hệ được thêm dần.
4. Chuỗi con ngắn nhất của s chứa đủ mọi ký tự của t.
5. Chia n file cho k máy (giữ thứ tự) sao cho máy nặng nhất nhẹ nhất có thể.

**Phần B: viết mã (70 phút).**
6. `MinWindow(string s, string t)` cho câu 4, O(|s| + |t|).
7. `CountWays(int[] coins, int amount)` cho câu 2, không tính thứ tự các đồng.

**Phần C: thiết kế (30 phút).**
8. Thiết kế `RateLimiter.Allow(userId, now)`: tối đa N lần trong 60 giây gần nhất của mỗi người. Nêu cấu trúc, độ phức tạp, bộ nhớ và cách dọn người không còn hoạt động.

<!-- answer -->
Tự chấm 10 điểm, đạt khi từ 7 điểm.

**Phần A** (mỗi câu 0,8 điểm):
1. BFS nhiều nguồn từ mọi trạm sạc, O(số ô).
2. Quy hoạch động kiểu ba lô không giới hạn, O(số mệnh giá · S).
3. Union-Find, gần O(1) mỗi lệnh.
4. Cửa sổ trượt với bảng đếm, O(|s| + |t|).
5. Tìm nhị phân trên đáp án, kiểm tra bằng tham lam, O(n log tổng).

**Phần B** (mỗi câu 2 điểm):
```csharp
static string MinWindow(string s, string t)
{
    if (t.Length == 0) return "";
    var need = new Dictionary<char, int>();
    foreach (var c in t) need[c] = need.GetValueOrDefault(c) + 1;
    int missing = t.Length, left = 0, start = 0, best = int.MaxValue;
    for (var right = 0; right < s.Length; right++)
    {
        if (need.TryGetValue(s[right], out var n))
        {
            if (n > 0) missing--;
            need[s[right]] = n - 1; // âm nghĩa là đang thừa
        }
        while (missing == 0)
        {
            if (right - left + 1 < best) { best = right - left + 1; start = left; }
            if (need.TryGetValue(s[left], out var m))
            {
                need[s[left]] = m + 1;
                if (m + 1 > 0) missing++;
            }
            left++;
        }
    }
    return best == int.MaxValue ? "" : s.Substring(start, best);
}

static long CountWays(int[] coins, int amount)
{
    var dp = new long[amount + 1];
    dp[0] = 1;
    foreach (var c in coins)                 // đồng xu ở vòng NGOÀI
        for (var x = c; x <= amount; x++)
            dp[x] += dp[x - c];
    return dp[amount];
}
```
Câu 7: nếu đặt số tiền ở vòng ngoài thì 1 + 2 và 2 + 1 bị đếm thành hai cách.

**Phần C** (2 điểm): `Dictionary<userId, Queue<DateTime>>`. Mỗi lần gọi: bỏ các mốc cũ hơn 60 giây ở đầu hàng đợi, còn dưới N thì thêm mốc mới và cho qua. O(1) amortized, bộ nhớ O(N) mỗi người. Dọn định kỳ người có hàng đợi rỗng sau khi đã bỏ mốc cũ. Nêu thêm: cần khóa theo người khi chạy đa luồng; nhiều máy thì chuyển sang Redis; muốn ít bộ nhớ thì đếm theo cửa sổ xấp xỉ hoặc token bucket.
