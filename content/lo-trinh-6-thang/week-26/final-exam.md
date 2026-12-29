---
title: Bài test cuối khóa: toàn bộ 26 tuần
---

<!-- exercise -->
**Phần A. Thiết kế (45 phút)**

Làm một bài system design 45 phút cho **CatHub ở 100.000 người dùng/ngày**: yêu cầu, ước lượng tải, API, data model, sơ đồ, nút thắt, đánh đổi, vận hành.

**Phần B. Đọc code và tìm lỗi (30 phút)**

2. Đoạn sau nhận một đơn nhận nuôi và báo cho người duyệt. Tìm ít nhất 7 vấn đề, nêu hậu quả, viết lại:

```csharp
app.MapPost("/applications", async (Application body, CatHubDb db, IEmailSender email) =>
{
    var cat = db.Cats.Find(body.CatId);
    if (cat!.Status == "available" &&
        !db.Applications.Any(a => a.CatId == body.CatId && a.UserId == body.UserId))
    {
        db.Applications.Add(body);
        await db.SaveChangesAsync();
        _ = Task.Run(() => email.SendAsync("admin@cathub.example", $"Đơn mới: {body.Phone} {body.Address}"));
    }
    return Results.Ok(body);
});
```

**Phần C. Tình huống (30 phút)**

3. 9 giờ sáng, p95 toàn API từ 200 ms lên 8 giây, CPU database 100%, không ai deploy. Viết thứ tự kiểm tra và cách giảm thiệt hại.
4. Một đồng nghiệp đề xuất tách CatHub thành 8 microservice. Đội có 3 người. Viết phản hồi: câu hỏi cần hỏi, phương án thay thế, điều kiện để đổi ý.
5. Database bị xóa nhầm bảng `applications` lúc 14:30. Có backup đêm và PITR. Viết các bước khôi phục mà không mất dữ liệu các bảng khác ghi sau 14:30.

**Phần D. Tính toán (15 phút)**

6. 100.000 người dùng/ngày, mỗi người 30 request. Tính request/giây trung bình, và đỉnh với hệ số 5.
7. Mỗi ngày 5.000 ảnh mới, 3 MB mỗi ảnh. Dung lượng một năm? Nếu giữ thêm thumbnail 100 KB mỗi ảnh?
8. Ở đỉnh, mỗi request giữ kết nối 20 ms. Trung bình cần bao nhiêu kết nối?

### Phần bổ sung
1. Giải thích cho người mới: vì sao "gửi lại" và "làm đúng một lần" không mâu thuẫn.
2. Hệ đặt lịch: hai người đặt cùng khung giờ. Nêu hai cách chặn ở database và so sánh.
3. API chạy 3 instance, job hằng đêm bị chạy 3 lần. Sửa thế nào?
4. Nhẩm tải: 5 triệu người dùng, mỗi người 20 request mỗi ngày, đỉnh gấp 4.
5. Sếp muốn chuyển sang microservices. Bạn hỏi gì và đề xuất gì?
6. Kể một quyết định kỹ thuật bạn đã đảo lại trong 6 tháng qua, và vì sao.

<!-- answer -->
Tự chấm, mỗi mục 1 điểm: (1) hỏi rõ phạm vi; (2) ước lượng RPS trung bình và đỉnh, dung lượng ảnh; (3) API có phân trang và idempotency; (4) schema và index theo truy vấn; (5) API stateless sau load balancer; (6) ảnh ở object storage và CDN; (7) cache và cách invalidation; (8) việc nặng qua queue; (9) phân quyền, secret, rate limit; (10) SLO, giám sát, backup đã thử restore. Đạt khi từ 8 điểm.

**Phần B (mỗi vấn đề đúng 1 điểm, đạt từ 5)**

2. Các vấn đề:
   - Bind thẳng entity: client tự đặt `Status`, `Id`, `UserId` (mass assignment).
   - `UserId` do client khai: nộp đơn dưới tên người khác. Lấy từ phiên đăng nhập.
   - `cat!` gây lỗi 500 khi không có mèo; phải trả 404.
   - Kiểm trùng rồi mới ghi: hai request đồng thời tạo hai đơn. Cần unique index.
   - `Find` và `Any` đồng bộ, chặn thread.
   - `Task.Run` bắn rồi quên: mất thư khi app khởi động lại, lỗi không ai thấy. Dùng outbox.
   - Gửi số điện thoại và địa chỉ qua email: lộ dữ liệu cá nhân.
   - Luôn trả 200 kể cả khi không tạo gì; cần 201, 404, 409.
   - Không kiểm đầu vào, không rate limit.

**Phần C**

3. Xác nhận phạm vi và thời điểm → `pg_stat_activity`, khóa đang chờ, `pg_stat_statements` → có job hay báo cáo vừa chạy không, lưu lượng có tăng không, plan có đổi không (thống kê) → giảm thiệt hại: hủy câu nặng, tắt job, giới hạn tải, bật cache cho trang đọc → xác nhận, viết postmortem.
4. Hỏi: đang đau ở đâu, đo được không, ai trực 8 service. Đề xuất modular monolith có ranh giới rõ và test kiến trúc. Đổi ý khi có module cần scale hoặc deploy riêng, hoặc đội đủ người.
5. Chặn ghi vào bảng liên quan → PITR ra **instance mới** tại 14:29 → xuất riêng bảng `applications` từ đó → nạp vào database chính, kiểm khóa ngoại và đơn phát sinh sau 14:30 → mở ghi lại, đối chiếu. Không khôi phục đè cả database.

**Phần D**

6. `3.000.000 / 86.400 ≈ 35` request/giây; đỉnh khoảng 175.
7. `5.000 × 3 MB × 365 ≈ 5,5 TB`; thumbnail thêm khoảng 180 GB.
8. `175 × 0,02 = 3,5`, tức khoảng 4 kết nối bận trung bình.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Mạng chỉ cho giao ít nhất một lần; khóa idempotency hoặc bảng tin đã xử lý trong cùng transaction làm hiệu ứng chỉ xảy ra một lần.
2. Ràng buộc duy nhất hoặc loại trừ so với khóa dòng cha rồi kiểm; ràng buộc gọn và chắc hơn, khóa linh hoạt cho quy tắc phức tạp.
3. Bản ghi lần chạy có khóa duy nhất, advisory lock, hoặc bộ lập lịch riêng; job vẫn nên idempotent.
4. 100 triệu mỗi ngày ≈ 1.160 mỗi giây, đỉnh khoảng 4.600.
5. Vấn đề cụ thể, số đo, cơ cấu đội, khả năng vận hành; đề xuất modular monolith, tách một phần khi có ngưỡng.
6. Bối cảnh cũ, tín hiệu làm đổi ý, cái giá khi đổi, điều rút ra.
