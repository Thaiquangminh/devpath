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

Các phần dưới đây là phần mở rộng, làm trong 75 phút, chấm riêng 10 điểm.

**Phần D. Đọc code và tìm lỗi (25 phút)**

9. LRU cache này sai ở đâu? Tìm 3 lỗi:

```csharp
class LruCache(int capacity)
{
    private readonly Dictionary<int, LinkedListNode<int>> _map = [];
    private readonly LinkedList<int> _order = new(); // chỉ lưu giá trị

    public int? Get(int key) => _map.TryGetValue(key, out var node) ? node.Value : null;

    public void Put(int key, int value)
    {
        if (_map.Count == capacity)
        {
            var oldest = _order.Last!;
            _order.RemoveLast();
            _map.Remove(oldest.Value);
        }
        _map[key] = _order.AddFirst(value);
    }
}
```

10. Bài ba lô: mỗi món lấy tối đa một lần. Vì sao hàm này trả về 60 thay vì 30 với `weights = [2]`, `values = [30]`, `capacity = 4`?

```csharp
for (var i = 0; i < weights.Length; i++)
    for (var w = weights[i]; w <= capacity; w++)
        dp[w] = Math.Max(dp[w], dp[w - weights[i]] + values[i]);
```

**Phần E. Đúng hay sai, giải thích một câu (15 phút)**

11. Với mỗi phát biểu:
    - (a) Dijkstra vẫn đúng nếu đồ thị có cạnh âm nhưng không có vòng âm.
    - (b) Tìm nhị phân dùng được trên mảng chưa sắp xếp trong một số bài.
    - (c) `List<T>.Sort` giữ nguyên thứ tự của các phần tử bằng nhau.
    - (d) Tham lam "lấy đồng lớn nhất trước" đúng với mọi bộ mệnh giá có đồng 1.
    - (e) Thuật toán O(n²) có thể nhanh hơn O(n log n) khi n nhỏ.

**Phần F. Viết mã (20 phút)**

12. `MinDays(int[] days, int[][] edges)`: mỗi việc mất `days[i]` ngày, cạnh `[trước, sau]`, làm song song thoải mái. Trả số ngày ít nhất, -1 nếu có vòng.

**Phần G. Thiết kế (15 phút)**

13. Bảng xếp hạng game 5 triệu người: cập nhật điểm 2.000 lần mỗi giây, hiển thị top 100, và cho mỗi người biết **hạng của mình**. Nêu cấu trúc trong một máy, chỗ khó nhất, và khi dùng Redis thì chọn kiểu dữ liệu nào.

### Phần bổ sung
1. Tìm chuỗi con đảo chữ của mẫu p trong văn bản s. Viết hàm O(n).
2. Lịch họp của một người, chèn cuộc mới và gộp chồng lấn.
3. Đếm số đường đi trên lưới có vật cản, chỉ đi phải hoặc xuống.
4. Gợi ý 3 từ phổ biến nhất theo tiền tố. Chọn cấu trúc và nói đánh đổi.
5. Thiết kế kho khóa có hạn sống: `Set(k, v, ttl)`, `Get(k)`.
6. Lời giải của bạn đúng nhưng O(n²), người phỏng vấn hỏi “tốt hơn được không?”. Bạn làm gì?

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

**Phần D** (3 điểm)

9. Ba lỗi:
- `Get` không đưa mục lên đầu, nên đây là FIFO chứ không phải LRU.
- Danh sách chỉ lưu **giá trị**, nhưng `_map.Remove` lại cần **khóa**. Mục bị bỏ vẫn nằm trong `_map`, hoặc xóa nhầm khóa khác. Nút phải chứa cả khóa.
- `Put` với khóa đã có không gỡ nút cũ, để lại nút rác trong danh sách. Khi cache đầy, nó còn bỏ oan một mục khác dù chỉ là cập nhật.

10. Sức chứa được duyệt **tăng dần**, nên `dp[4]` dùng `dp[2]` đã có món đó: món bị lấy hai lần. Duyệt từ `capacity` xuống `weights[i]`.

**Phần E** (2 điểm)

11. Mỗi ý 0,4 điểm:
- (a) Sai. Dijkstra chốt đỉnh khi lấy ra, còn cạnh âm có thể làm rẻ hơn sau đó.
- (b) Đúng. Ví dụ tìm đỉnh, hoặc tìm nhị phân trên đáp án. Chỉ cần biết nửa nào chứa đáp án.
- (c) Sai. Nó không ổn định. Danh sách từ 16 phần tử trở xuống tình cờ giữ thứ tự, nên test nhỏ không lộ ra.
- (d) Sai. Mệnh giá 1, 3, 4 và số tiền 6.
- (e) Đúng. Hằng số nhỏ hơn. Vì vậy `Array.Sort` dùng insertion sort cho đoạn ngắn.

**Phần F** (2,5 điểm)

12. Sắp xếp tô pô, mỗi việc bắt đầu khi việc trước **muộn nhất** xong:

```csharp
static int MinDays(int[] days, int[][] edges)
{
    var graph = Enumerable.Range(0, days.Length).Select(_ => new List<int>()).ToArray();
    var waiting = new int[days.Length];
    foreach (var e in edges) { graph[e[0]].Add(e[1]); waiting[e[1]]++; }

    var start = new int[days.Length];
    var ready = new Queue<int>(Enumerable.Range(0, days.Length).Where(i => waiting[i] == 0));
    int done = 0, finish = 0;
    while (ready.TryDequeue(out var u))
    {
        done++;
        var end = start[u] + days[u];
        finish = Math.Max(finish, end);
        foreach (var v in graph[u])
        {
            start[v] = Math.Max(start[v], end);
            if (--waiting[v] == 0) ready.Enqueue(v);
        }
    }
    return done == days.Length ? finish : -1;
}
```

Lấy tổng `days` là sai vì quên song song. Lấy max mà quên vòng thì được một nửa điểm.

**Phần G** (2,5 điểm)

13. Trong một máy: `Dictionary<người, điểm>` cộng cây cân bằng theo (điểm, mã người). Cập nhật là xóa nút cũ rồi thêm nút mới, O(log n); top 100 đọc từ đầu cây.

Chỗ khó nhất là **hạng của một người**: `SortedSet` không trả lời nhanh được câu "có bao nhiêu phần tử lớn hơn". Cần cây lưu thêm số nút của mỗi cây con, hoặc Fenwick tree theo điểm nếu điểm nằm trong khoảng nhỏ.

Redis: Sorted Set, với `ZADD` để cập nhật, `ZREVRANGE 0 99` cho top 100 và `ZREVRANK` cho hạng, đều O(log n) (top 100 thêm phần đọc 100 phần tử). Nêu thêm: hai người bằng điểm thì xếp thế nào, và top 100 có thể cache 1 giây.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Cửa sổ cố định dài |p|, đếm tần suất và số ký tự đã khớp; O(n).
2. Thêm các khoảng đứng trước, gộp các khoảng chồng, thêm phần còn lại; O(n). Hỏi rõ đầu mút chạm.
3. `dp[r, c] = dp[r-1, c] + dp[r, c-1]`, ô cản bằng 0; nén một hàng.
4. Trie lưu sẵn top 3 ở mỗi nút (đọc nhanh, ghi và bộ nhớ tốn) hoặc mảng sắp xếp cộng tìm nhị phân rồi chọn bằng heap.
5. `Dictionary` kèm thời điểm hết hạn, kiểm khi đọc; min-heap hoặc quét nền để dọn; nói về đa luồng.
6. Chỉ ra thao tác lặp lại, thử bảng băm, sắp xếp, tiền tố hoặc stack đơn điệu; nói ra suy nghĩ và đánh đổi bộ nhớ.
