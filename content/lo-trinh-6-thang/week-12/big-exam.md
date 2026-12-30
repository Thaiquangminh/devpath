---
title: Test lớn 3 (tuần 9–12): Hệ phân tán, bảo mật, kiến trúc
---

<!-- exercise -->
Thời gian gợi ý: 100 phút. Không xem lại bài.

**Phần A. Câu ngắn (15 phút)**

1. Vẽ (bằng chữ) kiến trúc API chạy 2 instance, có health check.
2. Đảm bảo duyệt đơn thì event `ApplicationApproved` không bị mất.
3. Chặn người dùng xem đơn của người khác.
4. Đặt quy tắc "chỉ duyệt đơn khi mèo available" vào tầng nào?

**Phần B. Đọc số liệu (20 phút)**

5. Hàng đợi ảnh: việc tới 60 cái/giây trong 10 phút, mỗi worker làm 5 cái/giây, có 8 worker. a) Tồn đọng lúc hết đợt? b) Mất bao lâu nữa thì hết? c) Cần bao nhiêu worker để không tồn đọng?
6. Sau một tuần: bảng `orders` có 100.000 đơn mới, bảng khử trùng của consumer có 99.940 dòng, tổng số lần nhận message là 103.100. a) Có bao nhiêu lần giao trùng? b) 60 đơn thiếu có thể đang ở đâu? Nêu ba chỗ và cách kiểm tra. c) Giao trùng như vậy có phải là bug không?
7. `/login` băm mật khẩu tốn 93 ms CPU, máy có 4 lõi. a) Tối đa bao nhiêu lần đăng nhập mỗi giây? b) Điều này nói gì về giới hạn tốc độ?

**Phần C. Đọc code (30 phút)**

8. Tìm ít nhất 8 vấn đề, xếp theo mức nghiêm trọng:

```csharp
app.UseCors(p => p.SetIsOriginAllowed(_ => true).AllowCredentials().AllowAnyHeader().AllowAnyMethod());

app.MapPost("/applications/{id}/approve", async (int id, string note, Db db, IModel channel, ILogger<Program> log, HttpContext http) =>
{
    log.LogInformation("Duyệt {Id} bởi {Auth}", id, http.Request.Headers.Authorization);
    await db.Database.ExecuteSqlRawAsync($"UPDATE applications SET status = 'approved', note = '{note}' WHERE id = {id}");
    var application = await db.Applications.Include(a => a.Cat).Include(a => a.User).FirstAsync(a => a.Id == id);
    application.Cat.Status = "adopted";
    channel.BasicPublish("events", "approved", null, JsonSerializer.SerializeToUtf8Bytes(application.User));
    await db.SaveChangesAsync();
    return Results.Ok(application);
}).RequireAuthorization();
```

9. Viết lại phần này: endpoint, handler, phương thức domain, và ràng buộc trong database.
10. Consumer của event trên cộng 10 điểm cho người dùng. Viết phần thân bằng SQL trong một transaction, chịu được giao trùng.

**Phần D. Thiết kế (35 phút)**

11. *"Trạm trả tiền cọc cho khách khi đơn bị từ chối, qua cổng thanh toán bên ngoài. Cổng đôi khi timeout, và webhook của họ có thể tới hai lần hoặc tới trước khi lời gọi của ta trả về."* Nộp:
   - Bảng dữ liệu và các trạng thái của một lần hoàn tiền.
   - Luồng xử lý khi mọi thứ bình thường, và khi timeout.
   - Cách xử lý webhook: xác thực, khử trùng, sai thứ tự.
   - Job đối soát: so gì với gì, bao lâu một lần.
   - Ba mối đe dọa theo STRIDE và biện pháp.
   - Module nào sở hữu phần này, giao diện công khai gồm những gì.

### Phần bổ sung

Mỗi câu trả lời ngắn: nguyên nhân hoặc lựa chọn, lý do, và cách kiểm tra.

12. Visibility timeout 30 giây, một loại ảnh lớn mất 45 giây để xử lý. Mô tả chuyện xảy ra với ảnh đó và nêu cách sửa.
13. API có session trong bộ nhớ, chạy 1 instance thì đúng, lên 3 instance thì người dùng "lúc được lúc không". Giải thích và nêu hai việc phải chuyển ra ngoài instance ngoài session.
14. Nhân viên trạm A gọi `PUT /cats/{id}` với id mèo của trạm B và thành công, dù endpoint yêu cầu vai trò `shelter`. Sửa thế nào, và test nào giữ cho lỗi không quay lại?
15. Dịch vụ tính phí vận chuyển chậm 8 giây làm cả trang không liên quan cũng treo. Nêu nguyên nhân và ba lớp phòng theo thứ tự ưu tiên.
16. Một đồng nghiệp đề xuất thêm `IRepository<T>` với `GetAll/Add/Update/Delete` cho mọi bảng "để dễ test và đổi database". Đánh giá.
17. Module Adoption cần tên của 50 mèo thuộc module Catalog. Viết giao diện thế nào, và vì sao không `JOIN` thẳng bảng?

<!-- answer -->
**Phần A**

1. Client → load balancer (kiểm readiness) → 2 API stateless → PostgreSQL và Redis; cần dự phòng DB.
2. Outbox: cập nhật đơn và chèn event cùng giao dịch; publisher gửi vào queue; consumer lưu message id để chống trùng; có DLQ.
3. Query lọc theo `user_id` lấy từ token, hoặc kiểm tra quyền sở hữu ở server; trả 404.
4. Domain (method `Approve` kiểm tra trạng thái), cộng điều kiện ở câu UPDATE để an toàn khi đồng thời.

**Phần B**

5. a) Xử lý 40/giây, dư 20/giây × 600 giây = **12.000**. b) 12.000 / 40 = **300 giây**. c) **12** worker thì vừa bằng tải; nên 14–15 để có dư.
6. a) 103.100 − 99.940 = **3.160** lần. b) Trong outbox chưa gửi (`sent_at IS NULL`); trong hàng đợi hoặc DLQ (xem số message); đơn được tạo bởi đường không ghi outbox, ví dụ script nhập liệu (tìm đơn không có dòng outbox tương ứng). c) Không: giao ít nhất một lần thì trùng khoảng 3% là chuyện thường, miễn là consumer khử trùng. Tỉ lệ tăng đột ngột mới đáng xem, thường do visibility timeout quá ngắn.
7. a) 4 × 1.000 / 93 ≈ **43**. b) Vài chục request mỗi giây là đủ làm cả máy đứng, nên phải giới hạn **trước** bước băm.

**Phần C**

8. Theo mức nghiêm trọng:
   1. SQL injection qua `note`.
   2. Không kiểm tra người gọi là nhân viên của trạm sở hữu đơn: ai đăng nhập cũng duyệt được.
   3. CORS cho mọi origin kèm cookie: trang lạ đọc và gửi được mọi thứ.
   4. Ghi token vào log.
   5. Gửi nguyên `User` vào hàng đợi, trả nguyên entity ra ngoài: lộ `PasswordHash` và dữ liệu cá nhân.
   6. Không kiểm tra trạng thái đơn và mèo: duyệt được đơn đã hủy.
   7. `UPDATE` chạy và commit ngay, tách khỏi `SaveChanges`: chết ở giữa thì đơn duyệt mà mèo vẫn trống.
   8. Gửi event trước khi lưu, không chờ xác nhận, message không bền, không có mã: có thể mất, có thể ma, không khử trùng được.
   9. Hai người duyệt hai đơn của một mèo cùng lúc.
   10. Không có audit; đơn không tồn tại trả 500.

9. Mẫu:

```csharp
app.MapPost("/applications/{id}/approve", async (int id, ApproveBody body, ClaimsPrincipal user, ApproveHandler handler, CancellationToken ct) =>
    await handler.HandleAsync(id, user.ShelterId(), user.Id(), body.Note, ct) switch
    {
        ApproveResult.Ok => Results.NoContent(),
        ApproveResult.NotFound => Results.NotFound(),
        _ => Results.Conflict(new { message = "Đơn đã được xử lý hoặc mèo đã có chủ." }),
    }).RequireAuthorization("staff");

// handler
var request = await db.Requests.Include(r => r.Cat).FirstOrDefaultAsync(r => r.Id == id && r.Cat.ShelterId == shelterId, ct);
if (request is null) return ApproveResult.NotFound;
if (!request.TryApprove(clock.GetUtcNow(), note)) return ApproveResult.Conflict;   // domain: đơn đang chờ và mèo còn trống
db.Outbox.Add(OutboxRow.From(new ApplicationApproved(request.Id, request.CatId, request.UserId)));
db.Audit.Add(new AuditEvent(staffId, "application.approve", $"application:{id}"));
try { await db.SaveChangesAsync(ct); }
catch (DbUpdateException e) when (e.InnerException is PostgresException { ConstraintName: "one_approved" }) { return ApproveResult.Conflict; }
return ApproveResult.Ok;
```

```sql
CREATE UNIQUE INDEX one_approved ON applications (cat_id) WHERE status = 'approved';
```

   Index này chặn hai đơn của một mèo, không chặn hai lần duyệt **cùng một đơn** bấm cùng lúc (hai event, hai dòng audit). Thêm concurrency token (`xmin`) cho đơn và trả 409 khi `DbUpdateConcurrencyException`.

10. Cộng điểm chỉ khi ghi dấu thành công:

```sql
BEGIN;
WITH mark AS (
  INSERT INTO processed_messages (consumer, message_id) VALUES ('points', $1)
  ON CONFLICT DO NOTHING RETURNING 1
)
UPDATE users SET points = points + 10 WHERE id = $2 AND EXISTS (SELECT 1 FROM mark);
COMMIT;
```

Xác nhận message **sau** `COMMIT`.

**Phần D**

11. Các ý chính:
   - **Bảng** `refunds (id uuid, application_id UNIQUE, amount, currency, status, gateway_ref, attempts, next_try_at, updated_at)`. Trạng thái: `requested → sent → succeeded | failed`, cộng `unknown` khi timeout. `UNIQUE (application_id)` bảo đảm một đơn chỉ hoàn một lần.
   - **Bình thường:** từ chối đơn và tạo `refunds` cùng transaction. Worker gọi cổng với khóa idempotency là `refunds.id`. Không gọi cổng trong transaction.
   - **Timeout:** chưa biết là hỏng hay thành công. Chuyển `unknown`, **hỏi trạng thái** hoặc gọi lại với **cùng** khóa. Không bao giờ tạo lần hoàn tiền mới.
   - **Webhook:** kiểm tra HMAC trên phần thân gốc, lưu mã sự kiện với `UNIQUE`, trả 200 ngay rồi xử lý. Tới sớm thì vẫn tìm được dòng, vì `refunds.id` đã được lưu trước khi gọi. Chỉ cho tiến tới: đã `succeeded` thì bỏ qua `pending` tới muộn.
   - **Đối soát:** mỗi giờ hỏi lại các dòng `sent` hoặc `unknown` quá 15 phút; mỗi ngày so tổng tiền và danh sách với báo cáo của cổng. Lệch là phải báo người, không tự sửa.
   - **STRIDE:** webhook giả (chữ ký); nhân viên tự hoàn tiền cho người quen (người khác duyệt khi vượt mức, có audit); chối đã nhận tiền (lưu mã giao dịch và nguyên webhook).
   - **Module** Payments sở hữu `refunds`. Giao diện: `RequestRefundAsync(applicationId, amount)`, `GetStatusAsync(applicationIds)`, và event `RefundCompleted`. Adoption không đọc thẳng bảng.

**Thang điểm** (100): A 12; B 20 (câu 5: 7, câu 6: 8, câu 7: 5); C 36 (câu 8: 16, câu 9: 13, câu 10: 7); D 32 (bảng và trạng thái 6, timeout 8, webhook 8, đối soát 4, STRIDE 3, module 3). Thiếu cách xử lý timeout ở phần D thì tối đa 65: đó là chỗ mất tiền thật.

### Phần bổ sung

**Cách chấm:** mỗi câu 2 điểm: 1 điểm cho đúng nguyên nhân hoặc lựa chọn, 1 điểm cho cách làm được và kiểm tra được. Phần này tính riêng, không cộng vào thang 100.

12. Ở giây 30 message hiện lại, consumer khác xử lý song song; số lần nhận tăng và có thể vào DLQ dù không lỗi. Đặt timeout dài hơn thời gian xử lý chậm nhất hoặc gia hạn bằng `ChangeMessageVisibility`, và giữ consumer idempotent. Kiểm tra bằng log số lần nhận theo `messageId`.
13. Phiên nằm ở máy đã đăng nhập, request sau vào máy khác. Chuyển phiên sang kho chung; ngoài ra còn khóa Data Protection, file tải lên, bộ đếm rate limit, khóa hoặc job định kỳ.
14. Chỉ kiểm vai trò, không kiểm phạm vi. Lọc theo `shelter_id` lấy từ token ngay trong truy vấn và trả 404. Thêm test "đúng vai trò nhưng khác trạm".
15. Request chờ giữ tài nguyên chung như kết nối database. Trước hết trả kết nối, đóng transaction trước khi gọi ra ngoài; sau đó giới hạn số lời gọi đồng thời; rồi timeout ngắn và cầu dao kèm biểu phí tạm.
16. `DbSet` và `DbContext` đã là repository và unit of work. `GetAll` dễ tải cả bảng, mock không bắt được lỗi SQL hay constraint. Chỉ viết repository khi gom truy vấn khó hoặc tải đủ aggregate, và test truy vấn bằng PostgreSQL thật.
17. `GetSummariesAsync(ids)` nhận cả lô, tránh gọi 50 lần. `JOIN` thẳng làm Adoption phụ thuộc cấu trúc bảng của Catalog; canh bằng test kiến trúc hoặc quyền trên schema.
