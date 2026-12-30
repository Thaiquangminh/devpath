---
title: Test lớn 1 (tuần 1–4): Vòng phỏng vấn kỹ thuật
---

<!-- exercise -->
Nhờ một người bạn hỏi, hoặc tự ghi âm. Mỗi câu nói tối đa 3 phút, không nhìn tài liệu:
1. Kể hành trình của một request từ trình duyệt tới database của ứng dụng bạn đang làm.
2. `async` giúp gì cho máy chủ web? Vì sao `.Result` nguy hiểm?
3. Ba vòng đời của DI và một lỗi bạn có thể gặp với chúng.
4. Một trang danh sách đơn hàng mất 6 giây. Trình bày cách tìm nguyên nhân và sửa.
5. Hai người cùng mua món hàng cuối cùng. Làm sao không bán âm kho? Nêu ít nhất hai cách và so sánh.
6. Vẽ luồng xử lý ảnh tải lên: API, lưu trữ, hàng đợi, worker, trạng thái.
7. Đọc đoạn mã này và nêu mọi vấn đề: `public async void Pay(int id) { var o = _db.Orders.First(x => x.Id == id); _http.PostAsync(_url, null).Wait(); o.Paid = true; _db.SaveChanges(); }`

Bảy câu trên là phần A. Các phần dưới đây làm thêm trong 65 phút, chấm riêng 10 điểm.

**Phần B: đọc mã, tìm lỗi (30 phút).** Mỗi đoạn: nêu lỗi, hậu quả khi chạy thật, cách sửa.

8.
```csharp
services.AddSingleton<ReportCache>();          // ReportCache(AppDbContext db)
services.AddDbContext<AppDbContext>(o => o.UseNpgsql(cs));
```

9.
```csharp
foreach (var order in await db.Orders.ToListAsync())
    total += (await db.Lines.Where(l => l.OrderId == order.Id).ToListAsync()).Sum(l => l.Price);
```

10.
```csharp
private static readonly Dictionary<int, User> Cache = new();
public User Get(int id)
{
    if (!Cache.ContainsKey(id)) Cache[id] = _repo.LoadAsync(id).Result;
    return Cache[id];
}
```

11.
```sql
SELECT name FROM customers WHERE id NOT IN (SELECT customer_id FROM orders);  -- orders.customer_id cho phép NULL
```

12.
```csharp
var sql = $"SELECT * FROM products WHERE name ILIKE '%{term}%' ORDER BY {sort}";
```

**Phần C: tính toán (20 phút).** Ghi cả phép tính.

13. 3.000 request mỗi giây, mỗi request mất 40 ms và giữ kết nối database trong 10 ms. Trung bình bao nhiêu request đang xử lý, bao nhiêu kết nối đang bận?
14. Máy 8 lõi, thread pool 8 luồng, mỗi request chặn luồng 500 ms. Thông lượng tối đa?
15. 10.000 lượt đọc mỗi giây, tỉ lệ trúng cache 95%. Database nhận bao nhiêu? Trúng tụt còn 90% thì sao?
16. Bốn thành phần nối tiếp, mỗi cái 99,9%. Mỗi tháng ngừng tối đa khoảng bao lâu?

**Phần D: đúng hay sai, giải thích một câu (15 phút).**

17. `struct` luôn nằm trên stack.
18. `async` làm một request chạy nhanh hơn.
19. Repeatable Read của PostgreSQL chặn được write skew.
20. Index `(a, b)` phục vụ tốt truy vấn chỉ lọc theo `b`.
21. Cookie `HttpOnly` chặn được XSS.
22. `lock` bảo vệ được tài nguyên dùng chung giữa hai máy chủ.

### Phần bổ sung
1. Bộ nhớ của API tăng dần và bị diệt mỗi đêm. Trình bày cách điều tra và ba thủ phạm hay gặp trong .NET.
2. Đồng nghiệp bọc mọi lời gọi async bằng `Task.Run` “cho nhanh”. Bạn giải thích thế nào?
3. Endpoint xuất báo cáo làm chậm cả API. Đề xuất thiết kế lại.
4. API trả 401 cho token hợp lệ sau khi sửa `Program.cs`. Kiểm những gì theo thứ tự?
5. Thiết kế API đặt phòng: tài nguyên, mã trạng thái, chống đặt trùng khi bấm hai lần.
6. Một truy vấn EF nhanh ở máy dev, chậm ở production. Nêu cách tìm khác biệt.

<!-- answer -->
Tự chấm 10 điểm, đạt khi từ 7 điểm.
1. (1 điểm) Đủ DNS, TCP, TLS, cân bằng tải, Kestrel, middleware, action, pool kết nối, truy vấn; nêu được một chỗ có thể chậm.
2. (1 điểm) Trả luồng khi chờ I/O, tăng khả năng chịu tải; `.Result` chặn luồng, cạn thread pool, có thể deadlock khi có `SynchronizationContext`.
3. (1 điểm) Transient, scoped, singleton; captive dependency và cách dùng `IServiceScopeFactory`.
4. (2 điểm) Bắt đầu bằng **đo**: tracing, log SQL. Nêu các giả thuyết N+1, thiếu index, tải thừa, không phân trang; `EXPLAIN ANALYZE`; sửa; đo lại.
5. (2 điểm) `UPDATE ... WHERE stock > 0` nguyên tử; khóa `FOR UPDATE`; cột phiên bản kèm thử lại; giữ chỗ có thời hạn. So sánh theo mức tranh chấp.
6. (1 điểm) Lưu file, ghi trạng thái "đang xử lý", gửi thông điệp qua outbox, trả 202; worker idempotent, có dead-letter queue.
7. (2 điểm) `async void`; `.Wait()` chặn luồng; không kiểm tra mã trả về; đã thanh toán nhưng lưu có thể hỏng; gọi hai lần trả tiền hai lần (thiếu idempotency key, không kiểm tra `Paid`); không kiểm tra đơn của ai; `First` ném lỗi khi không có; dùng API đồng bộ của EF; thiếu `CancellationToken`. Nêu được 5 ý là đủ điểm.

**Chấm phần bổ sung: 10 điểm riêng, đạt khi từ 7.**

**Phần B** (4 điểm, mỗi câu 0,8):
8. Captive dependency: singleton giữ `DbContext` mãi, dữ liệu cũ, lỗi thao tác đồng thời. Development báo lỗi ngay, Production thì im lặng. Sửa: `ReportCache` nhận `IServiceScopeFactory` hoặc `IDbContextFactory`.
9. N+1 và tải thừa: mỗi đơn một truy vấn. Sửa: `await db.Lines.SumAsync(l => l.Price)`, một truy vấn (nếu cần lọc theo đơn thì lọc trong cùng câu).
10. `Dictionary` không an toàn đa luồng; `.Result` chặn luồng; cache không hạn, không giới hạn; sửa hồ sơ xong vẫn trả dữ liệu cũ. Sửa: `IMemoryCache` hoặc `HybridCache`, hàm async.
11. Một `customer_id` NULL làm kết quả **rỗng**. Dùng `NOT EXISTS`.
12. SQL injection ở cả `term` và `sort`. `term` đưa vào tham số (`ILIKE '%' || $1 || '%'`), `sort` chọn từ danh sách cho phép.

**Phần C** (3 điểm, mỗi câu 0,75):
13. 3.000 × 0,04 = **120** request; 3.000 × 0,01 = **30** kết nối.
14. 8 × (1 ÷ 0,5) = **16** request mỗi giây.
15. 5% của 10.000 = **500**; 10% = **1.000**, gấp đôi.
16. 0,999⁴ ≈ 99,6%, khoảng 0,4% của 43.800 phút, gần **3 giờ**.

**Phần D** (3 điểm, mỗi câu 0,5): cả sáu đều **sai**.
17. Tùy thứ chứa nó: trường của class hay phần tử mảng thì ở heap.
18. Một request không nhanh hơn; server phục vụ được nhiều request hơn.
19. Phải dùng Serializable hoặc khóa các dòng đã đọc.
20. Index sắp theo `a` trước.
21. Nó chỉ ngăn đọc trộm cookie; mã độc vẫn gửi request được.
22. `lock` chỉ trong một tiến trình.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Xem biểu đồ sau mỗi lần gen 2, lấy `dotnet-gcdump` hai thời điểm và so. Hay gặp: event không hủy, cache static không giới hạn, đối tượng disposable lấy từ provider gốc.
2. I/O bất đồng bộ không cần luồng; `Task.Run` chỉ chuyển việc sang luồng pool khác, thêm chi phí. Nêu ngoại lệ: việc nặng CPU ngoài đường request.
3. Nhận yêu cầu trả 202, đưa vào hàng đợi, worker tạo tệp, client hỏi trạng thái; giới hạn số báo cáo đồng thời; đọc từ replica.
4. Thứ tự `UseAuthentication` trước `UseAuthorization`, lược đồ mặc định, cấu hình issuer/audience/khóa, đồng hồ lệch, log của handler.
5. `POST /bookings` 201, 409 khi hết phòng; idempotency key lưu với `UNIQUE (user_id, key)`; ràng buộc loại trừ theo khoảng ngày; kiểm quyền sở hữu.
6. Bật log SQL, so số câu (N+1), `EXPLAIN (ANALYZE, BUFFERS)` trên dữ liệu cỡ thật, thống kê, index, tham số khác phân bố.
