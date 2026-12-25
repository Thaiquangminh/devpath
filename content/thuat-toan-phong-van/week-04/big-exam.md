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
