---
title: Test lớn 2 (tuần 5–8): Hiệu năng, cache, job, thiết kế hệ thống
---

<!-- exercise -->
Thời gian gợi ý: 90 phút. Không xem lại bài.

**Phần A. Trang danh sách mèo có p95 = 1,8 giây (20 phút)**

1. Nêu các bước đo để tìm nút thắt.
2. Thiết kế cache-aside: key, TTL, khi nào xóa.
3. Chống stampede thế nào?
4. Gửi email sau khi duyệt đơn mà không làm chậm API.

**Phần B. Đọc số liệu (20 phút)**

5. `pg_stat_statements` sau 60 giây tải, 1.200 request. Request trung bình mất 210 ms:

```text
 calls | mean_ms | query
 24000 |     1.1 | SELECT url FROM photos WHERE cat_id = $1 LIMIT 1
  1200 |    14.0 | SELECT ... FROM cats WHERE status = $1 ORDER BY created_at DESC LIMIT 20
  1200 |     0.2 | SELECT ... FROM sessions WHERE token = $1
```

a) Mỗi request tốn bao nhiêu mili giây trong database? b) Phần còn lại nằm ở đâu? c) Sửa gì trước?

6. Bảng tải của một API: 10 người 900 req/s, p95 14 ms; 40 người 2.100 req/s, p95 24 ms; 80 người 2.150 req/s, p95 51 ms. Đầu gối ở đâu? Nên vận hành ở mức nào?
7. Hit ratio 98%, 3.000 request/giây, database chịu 500 truy vấn/giây. Redis sập. Chuyện gì xảy ra, và bạn chuẩn bị trước những gì?

**Phần C. Đọc code (25 phút)**

8. Tìm ít nhất 7 vấn đề:

```csharp
app.MapPost("/import", async (IFormFile file, Db db, IConnectionMultiplexer redis) =>
{
    var text = new StreamReader(file.OpenReadStream()).ReadToEnd();
    _ = Task.Run(async () =>
    {
        foreach (var line in text.Split('\n'))
        {
            var p = line.Split(',');
            db.Cats.Add(new Cat { Code = p[0], Name = p[1], Age = int.Parse(p[2]) });
            await db.SaveChangesAsync();
        }
        await redis.GetDatabase().ExecuteAsync("FLUSHALL");
    });
    return Results.Ok("Đã nhập xong");
});
```

9. Viết lại phần nhận yêu cầu, và mô tả worker bằng 5–8 dòng.

**Phần D. Thiết kế (25 phút)**

10. *"Thông báo cho người theo dõi khi trạm đăng mèo mới. 200.000 người dùng, mỗi trạm trung bình 300 người theo dõi, trạm lớn nhất 40.000, 500 mèo mới mỗi ngày. Chậm 1 phút là được, không gửi trùng."* Nộp: 3 câu hỏi làm rõ, ước lượng, bảng dữ liệu, luồng xử lý, hành vi khi worker chết giữa chừng, và một điều kiện khiến bạn phải thiết kế lại.

### Phần bổ sung

Mỗi câu trả lời ngắn: nguyên nhân hoặc lựa chọn, lý do, và cách kiểm tra.

11. Trang hồ sơ trạm gọi database, dịch vụ bản đồ và kho ảnh, mỗi nơi khoảng 120 ms, code `await` lần lượt. Đổi thế nào, phần nào được phép thiếu, và khi nào cách đổi này không còn giúp?
12. Job gửi email nhắc lịch thỉnh thoảng gửi hai lần cho cùng một người. Có 3 worker, hạn thuê 1 phút, lô 500 email mất khoảng 90 giây. Giải thích và sửa.
13. Ảnh tải bằng presigned URL nhưng nhiều bản ghi nằm mãi ở `pending`, trong kho lại có file. Nêu nguyên nhân và hai cách bù.
14. Yêu cầu: "API gửi tin sẵn sàng 99,95%". Request đi qua load balancer 99,99%, API 99,95%, database 99,95% và dịch vụ kiểm duyệt 99,5% gọi đồng bộ. Ước tính availability và đề xuất thay đổi.
15. Để chịu tải gấp đôi, nhóm tăng API từ 2 lên 8 instance, mỗi instance pool 50. Sau đó độ trễ tăng và có lỗi `too many clients already`. Vì sao, và bạn làm gì?
16. Sau khi chuyển truy vấn đọc sang read replica, người dùng sửa tên mèo xong tải lại vẫn thấy tên cũ. Giải thích và nêu hai cách xử lý.

<!-- answer -->
**Phần A**

1. Đo p50/p95 từng chặng; xem log SQL (N+1); `EXPLAIN (ANALYZE, BUFFERS)` query chậm; đo CPU, GC, thread pool bằng dotnet-counters.
2. Key `cats:list:{bộ lọc}:{trang}:v{phiên bản}`; TTL 60 giây cộng jitter; khi mèo đổi thì tăng phiên bản.
3. Lock theo key để một request nạp lại, hoặc làm mới sớm; TTL lệch ngẫu nhiên.
4. Ghi job vào bảng outbox trong cùng giao dịch duyệt đơn; BackgroundService đọc và gửi, retry có giới hạn, idempotent.

**Phần B**

5. a) Ảnh: 20 lần × 1,1 = 22 ms; danh sách 14 ms; phiên 0,2 ms. Tổng khoảng **36 ms**. b) 174 ms còn lại không nằm trong database: 22 lượt đi về, chờ kết nối, tạo JSON. c) Gộp 20 câu lấy ảnh vào câu danh sách: bớt 20 lượt đi về **và** phần lớn 22 ms. Sau đó index `(status, created_at DESC)` cho câu 14 ms. Bắt đầu bằng index là chỉ chạm vào 14 trên 210 ms.
6. Đầu gối quanh **40** người: từ 40 lên 80, thông lượng thêm 2%, p95 gấp đôi. Vận hành khoảng 50–70% của 2.100, tức 1.000–1.500 request/giây, để có chỗ cho lúc tăng đột ngột.
7. Bình thường database nhận 60 truy vấn/giây, đột ngột nhận 3.000, gấp 6 lần sức chịu, và sập theo. Chuẩn bị: timeout ngắn và cầu dao cho Redis; giới hạn số truy vấn đồng thời xuống database, phần dư trả bản cũ hoặc 503; lớp cache nhỏ trong bộ nhớ; diễn tập trước.

**Phần C**

8. (1) Đọc cả file vào bộ nhớ, không giới hạn kích thước. (2) `Task.Run` rồi bỏ đó: mất việc khi khởi động lại, lỗi không ai thấy. (3) Dùng `db` của request sau khi request đã kết thúc. (4) Báo "Đã nhập xong" khi chưa làm gì. (5) `SaveChanges` từng dòng. (6) Một context theo dõi mọi mèo, phình bộ nhớ và chậm dần. (7) `int.Parse` lỗi ở một dòng là dừng cả file, không biết dòng nào. (8) `Split(',')` sai với ngoặc kép. (9) Chạy lại thì trùng, không có `ON CONFLICT`. (10) `FLUSHALL` xóa mọi thứ trong Redis, kể cả phiên đăng nhập và bộ đếm giới hạn. (11) Không kiểm tra quyền.
9. Endpoint: kiểm tra quyền, kích thước, loại file; lưu file vào kho; thêm một dòng `import_jobs`; trả **202** kèm `Location: /imports/{id}`. Worker: thuê job bằng `SKIP LOCKED` và `locked_until`; đọc từng dòng bằng thư viện CSV; gom lô 1.000; mỗi lô một transaction gồm dữ liệu (`ON CONFLICT`), dòng lỗi và vị trí đã xong; mất kết nối thì thử lại lô với backoff; xong thì đổi trạng thái và tăng thế hệ của key danh sách trong cache.

**Phần D**

10. Câu hỏi đổi thiết kế: kênh nào (trong app, email, đẩy)? Trạm đăng 20 mèo liền thì gộp hay gửi 20 tin? Người vừa bỏ theo dõi có còn nhận không?

Ước lượng: 500 × 300 = **150.000** thông báo/ngày, khoảng 2 mỗi giây. Ca nặng: 40.000 tin cho một mèo, phải xong trong 60 giây, tức **670 mỗi giây**. Đỉnh mới quyết định thiết kế, không phải trung bình.

Bảng: `follows (shelter_id, user_id, PRIMARY KEY)`; `outbox (id, cat_id, created_at, done_at)`; `notifications (user_id, cat_id, created_at, read_at, PRIMARY KEY (user_id, cat_id))`.

Luồng: đăng mèo và ghi `outbox` trong cùng transaction → worker lấy sự kiện, đi qua người theo dõi theo lô 1.000 bằng con trỏ `user_id > last`, `INSERT ... SELECT ... ON CONFLICT DO NOTHING` → việc gửi email hoặc đẩy là hàng đợi riêng cho từng lô.

Worker chết giữa chừng: chạy lại từ con trỏ đã lưu, hoặc từ đầu; khóa chính chặn thông báo trong app bị trùng. Với tin đẩy ra ngoài thì chỉ có thể giảm trùng: dùng khóa idempotency của nhà cung cấp.

Thiết kế lại khi: có trạm trên 1 triệu người theo dõi (chuyển sang tính lúc đọc cho trạm đó), hoặc yêu cầu dưới 1 giây.

**Thang điểm:** A 20, B 25, C 25, D 30. Từ 70 trở lên là vững. Dưới 50 ở phần nào thì làm lại lab của tuần tương ứng: B tuần 5, A tuần 6, C tuần 7, D tuần 8.

### Phần bổ sung

**Cách chấm:** mỗi câu 2 điểm: 1 điểm cho đúng nguyên nhân hoặc lựa chọn, 1 điểm cho cách làm được và kiểm tra được.

11. Tạo cả ba Task rồi `await Task.WhenAll`, tổng còn gần 120 ms. Dữ liệu trạm là bắt buộc; bản đồ và ảnh bắt lỗi riêng, đặt timeout ngắn và trả trang thiếu phần đó. Khi các việc cùng giành một pool hoặc một dịch vụ đã đầy tải thì lợi ích mất.
12. Lô chạy lâu hơn hạn thuê nên worker khác lấy lại khi worker đầu còn đang gửi. Thuê lô nhỏ hơn hoặc gia hạn định kỳ, kiểm tra quyền giữ khi báo xong, ghi dấu đã gửi theo từng email và dùng khóa idempotency nếu nhà cung cấp hỗ trợ.
13. Client tải xong nhưng không gọi `complete`, ví dụ đóng tab hoặc mất mạng. Cách bù: nhận sự kiện từ kho file, hoặc job định kỳ kiểm tra bản ghi `pending` cũ, object hợp lệ thì chuyển `ready`, không có thì xóa.
14. 99,99% × 99,95% × 99,95% × 99,5% ≈ 99,39%, không đạt. Đưa kiểm duyệt ra khỏi đường chính bằng hàng đợi thì còn khoảng 99,89%, vẫn thấp hơn 99,95%: cần dự phòng thêm cho API và database, hoặc thỏa thuận lại mục tiêu.
15. 8 × 50 = 400 kết nối, vượt `max_connections` mặc định 100 và làm database tranh CPU. Đo xem nút thắt ở đâu, chia tổng pool theo sức database cho số instance, tối ưu truy vấn và cache, cân nhắc PgBouncer.
16. Replica chép dữ liệu có độ trễ. Đọc từ primary trong vài giây sau khi người đó ghi, trả dữ liệu mới ngay trong response của lệnh ghi, hoặc chỉ đưa các truy vấn chịu được dữ liệu cũ sang replica. Kiểm tra bằng cách sửa rồi đọc lại liên tục và đo độ trễ sao chép.
