---
title: Test lớn 1 (tuần 1–4): Từ mảng đến đồ thị
---

<!-- exercise -->
Làm trong 90 phút, viết bằng C#, chưa chạy thử cho tới khi viết xong:
1. **CatHub: ảnh trùng.** Cho danh sách mã băm của ảnh theo thứ tự tải lên, trả về mã đầu tiên bị lặp. O(n).
2. **Đoạn giờ cao điểm.** Cho số lượt truy cập mỗi phút, tìm k phút **liên tiếp** có tổng lớn nhất.
3. **Tìm kiếm.** Cho các mốc thời gian đã sắp xếp, đếm số lượt trong khoảng [a, b], O(log n).
4. **Top 10.** Có luồng 1 tỉ lượt thích, mỗi lượt là một mã ảnh. Mô tả cách lấy 10 ảnh nhiều lượt thích nhất và bộ nhớ cần dùng.
5. **Build.** Cho các project và phụ thuộc, in thứ tự build hoặc báo có vòng.
6. Với mỗi bài: nêu độ phức tạp thời gian, bộ nhớ và hai ca kiểm thử biên.

Các phần dưới đây làm thêm trong 60 phút, chấm riêng 10 điểm.

**Phần B. Đọc code và tìm lỗi (20 phút)**

7. Hàm sau phải trả về độ dài đoạn liên tiếp ngắn nhất có tổng ≥ `target` (các số dương), 0 nếu không có. Tìm 3 lỗi, mỗi lỗi kèm một đầu vào làm lộ ra nó:

```csharp
static int MinLength(int[] a, int target)
{
    int left = 0, sum = 0, best = a.Length;
    for (var right = 0; right < a.Length; right++)
    {
        sum += a[right];
        if (sum >= target)
        {
            best = Math.Min(best, right - left);
            sum -= a[left++];
        }
    }
    return best;
}
```

8. Đoạn sau chạy đúng nhưng quá chậm khi `orders` và `customers` đều có 100.000 dòng. Nêu độ phức tạp hiện tại, viết lại và nêu độ phức tạp mới:

```csharp
foreach (var o in orders)
{
    var c = customers.First(x => x.Id == o.CustomerId);
    if (!result.Any(r => r.Id == c.Id)) result.Add(c);
}
```

**Phần C. Chọn cấu trúc dữ liệu (15 phút)**

9. Mỗi yêu cầu chọn một cấu trúc và nêu độ phức tạp của thao tác chính:
   - (a) Hàng chờ khám: cấp cứu trước, cùng mức thì ai đến trước khám trước.
   - (b) Hỏi hàng nghìn lần tổng doanh thu từ ngày x đến ngày y, dữ liệu không đổi.
   - (c) Cho biết hai tài khoản có cùng nhóm bạn không, quan hệ được thêm dần.
   - (d) Lấy mọi lịch hẹn trong khoảng 9h đến 11h, lịch được thêm và hủy liên tục.
   - (e) Nút "Hoàn tác" của trình soạn thảo.

**Phần D. Tính toán (10 phút)**

10. Một hàm mất 40 ms với n = 10.000 và 160 ms với n = 20.000. Dự đoán thời gian với n = 1.000.000. Có chấp nhận được không?
11. Đồ thị 1 triệu đỉnh, 5 triệu cạnh vô hướng, mỗi số `int` 4 byte. Danh sách kề cần tối thiểu bao nhiêu MB cho phần số hàng xóm? Ma trận kề 1 bit mỗi ô cần bao nhiêu GB?

**Phần E. Tình huống (15 phút)**

12. Đồng nghiệp nói: "BFS của em ra đúng kết quả trên lưới 5 × 5, nhưng lên 20 × 20 thì hết bộ nhớ." Nêu nguyên nhân khả dĩ nhất, cách xác nhận chỉ bằng một dòng log, và cách sửa.

### Phần bổ sung
1. Cho log đăng nhập theo thời gian, tìm người có 3 lần sai trong 60 giây. Nêu cấu trúc và độ phức tạp.
2. Cho cây thư mục, in 5 thư mục nặng nhất. Bộ nhớ thêm bao nhiêu?
3. Cho lưới kho hàng có nhiều trạm sạc, tính khoảng cách từ mỗi ô tới trạm gần nhất.
4. Tìm sức chứa xe nhỏ nhất để chở hết các kiện theo đúng thứ tự trong d ngày.
5. Mạng quan hệ được thêm dần, sau mỗi lần thêm in số nhóm.
6. Cho giá vé giữa các thành phố, tìm đường rẻ nhất đi qua tối đa hai trạm dừng.

<!-- answer -->
Tự chấm 10 điểm, đạt khi từ 7 điểm.

1. (1 điểm) `HashSet`, trả về khi `Add` cho `false`; không có thì trả `null`.
2. (2 điểm) Cửa sổ độ dài cố định:
```csharp
static int BestWindow(int[] visits, int k) // chỉ số bắt đầu
{
    if (k <= 0 || k > visits.Length) throw new ArgumentOutOfRangeException(nameof(k));
    long sum = 0;
    for (var i = 0; i < k; i++) sum += visits[i];
    long best = sum;
    var start = 0;
    for (var i = k; i < visits.Length; i++)
    {
        sum += visits[i] - visits[i - k];
        if (sum > best) { best = sum; start = i - k + 1; }
    }
    return start;
}
```
3. (2 điểm) Số phần tử ≤ b trừ số phần tử < a, tức là vị trí đầu tiên > b trừ vị trí đầu tiên ≥ a. Hai lần tìm nhị phân.
4. (2 điểm) Đếm bằng `Dictionary`, bộ nhớ tỉ lệ với số ảnh **khác nhau**; rồi min-heap cỡ 10. Không vừa bộ nhớ thì chia theo hash của mã ảnh ra nhiều máy, mỗi máy lấy top 10 rồi gộp: đúng vì mọi lượt của một ảnh nằm trên cùng một máy.
5. (1 điểm) Kahn; kết quả thiếu đỉnh thì có vòng.
6. (2 điểm) Nêu đúng độ phức tạp và ca biên: rỗng, một phần tử, k bằng độ dài, tất cả bằng nhau, đỉnh không có cạnh.

**Phần B** (3 điểm)

7. Ba lỗi:
- `if` phải là `while`: cửa sổ chỉ co được một bước. Với `[1, 1, 1, 1, 8]`, target 8, đáp án là 1, còn hàm này chỉ co được một ô rồi dừng.
- Độ dài phải là `right - left + 1`. Với `[5]`, target 5 hàm trả 0 thay vì 1.
- `best` khởi tạo bằng `a.Length` nên không phân biệt được "không có đáp án". Với `[1, 1]`, target 10 hàm trả 2 thay vì 0. Dùng `int.MaxValue` rồi đổi sang 0 ở cuối.

Ngoài ra `sum` kiểu `int` có thể tràn với dữ liệu lớn.

8. Hiện tại O(orders · customers): xấu nhất 10 tỉ phép so, cộng thêm phần `Any` trên `result`. Viết lại O(orders + customers):

```csharp
var byId = customers.ToDictionary(c => c.Id);
var seen = new HashSet<int>();
foreach (var o in orders)
    if (seen.Add(o.CustomerId)) result.Add(byId[o.CustomerId]);
```

**Phần C** (2,5 điểm)

9. Đáp án gợi ý:
- (a) `PriorityQueue` với độ ưu tiên `(mức, số thứ tự)`, O(log n).
- (b) Tổng tiền tố, O(1) mỗi câu hỏi.
- (c) Union-Find, gần O(1).
- (d) `SortedSet` theo (giờ, mã), dùng `GetViewBetween`. Thêm và hủy O(log n).
- (e) Ngăn xếp, O(1). Muốn có cả "Làm lại" thì dùng hai ngăn xếp.

**Phần D** (2 điểm)

10. n gấp đôi, thời gian gấp 4: O(n²). Từ 10.000 lên 1.000.000 là gấp 100 lần, thời gian gấp 10.000 lần: 400 giây, gần 7 phút. Không chấp nhận được cho một request.
11. Mỗi cạnh nằm trong hai danh sách: 10 triệu số × 4 byte = 40 MB, chưa kể phần quản lý của 1 triệu `List`. Ma trận: 10^12 bit = 125 GB.

**Phần E** (2,5 điểm)

12. Đánh dấu ô lúc **lấy ra** thay vì lúc đưa vào hàng đợi, nên một ô bị đưa vào rất nhiều lần. Xác nhận: in số lần `Enqueue`, nếu lớn hơn số ô thì đúng là lỗi này. Sửa: đặt `seen` ngay trước `Enqueue`, và đánh dấu cả ô xuất phát.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. `Dictionary` người dùng → `Queue` mốc sai, bỏ mốc cũ hơn 60 giây; O(n) thời gian.
2. DFS sau thứ tự tính tổng, min-heap cỡ 5; O(n) thời gian, O(chiều cao) cộng hằng số.
3. BFS nhiều nguồn, đánh dấu lúc đưa vào; O(R · C).
4. Tìm nhị phân trên sức chứa từ kiện nặng nhất tới tổng; mỗi lần kiểm O(n).
5. Union-Find, bắt đầu với n nhóm, mỗi lần `Union` thành công thì giảm một.
6. Bellman-Ford ba vòng, mỗi vòng làm trên bản sao mảng giá; O(3 · E).
