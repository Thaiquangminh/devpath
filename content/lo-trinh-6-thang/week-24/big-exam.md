---
title: Test lớn 6 (tuần 21–24): Bảo mật dữ liệu, refactor, quan sát
---

<!-- exercise -->
1. Phân loại dữ liệu CatHub và cách bảo vệ.
2. Viết một ADR ngắn cho việc thêm Redis.
3. Nêu kế hoạch tìm nguyên nhân khi p99 tăng gấp đôi sau một lần deploy.

**Phần B. Đọc code và tìm lỗi (25 phút)**

4. Endpoint sau có ít nhất 6 vấn đề đã học trong tháng 6. Chỉ ra từng chỗ, nêu hậu quả, viết lại:

```csharp
app.MapGet("/api/users/{id}/applications", async (long id, CatHubDb db, ILogger<Program> log) =>
{
    var user = await db.Users.FindAsync(id);
    log.LogInformation($"Tải đơn của {user!.Email}");
    var apps = await db.Applications.Where(a => a.UserId == id).ToListAsync();
    foreach (var a in apps)
        a.Cat = await db.Cats.FindAsync(a.CatId);
    cache.Set("applications", apps);
    return Results.Ok(apps);
});
```

**Phần C. Tình huống (25 phút)**

5. Công cụ quét báo khóa truy cập cloud nằm trong một commit cũ của repo công khai. Viết thứ tự việc làm trong giờ đầu tiên.
6. Cần đổi cột `full_name` thành `display_name` trên bảng 5 triệu dòng, không ngừng dịch vụ. Viết từng đợt và cách lùi.
7. Một người dùng yêu cầu xóa toàn bộ dữ liệu. Nêu những nơi phải xử lý và cách trả lời họ về backup.

**Phần D. Tính toán (10 phút)**

8. `/owners` trung bình chạy 101 query, mỗi query 3 ms, nối tiếp nhau. Riêng phần database mất bao lâu? Gộp còn 2 query thì bao lâu?
9. Metric có label `route` (30 giá trị), `status` (5), `instance` (4). Bao nhiêu chuỗi? Thêm `userId` với 20.000 người thì sao?


<!-- answer -->
1. Công khai (tên, ảnh mèo); cá nhân (email, địa chỉ): TLS, mã hóa khi lưu, phân quyền, không ghi log; secret: secret manager và xoay vòng.
2. Bối cảnh: đọc nhiều, p95 vượt mục tiêu. Quyết định: cache-aside cho danh sách. Hệ quả: thêm thành phần phải vận hành, dữ liệu trễ tối đa bằng TTL.
3. So metric trước và sau deploy; rollback nếu ảnh hưởng người dùng; dùng trace tìm span chậm; kiểm tra query plan; thêm guard hiệu năng.

**Phần B**

4. Sáu vấn đề:
   - Không kiểm quyền: đổi `id` là đọc đơn của người khác.
   - `user!` gây lỗi 500 khi id không tồn tại.
   - Ghi email vào log, lại nội suy chuỗi nên mất trường.
   - `FindAsync` trong vòng lặp là N+1.
   - Key cache không chứa `userId`: lẫn dữ liệu giữa các người dùng.
   - Trả thẳng entity: lộ cột nội bộ, có thể lỗi vòng tham chiếu.

   Thêm: không phân trang, không nhận `CancellationToken`. Sửa: lấy id từ phiên đăng nhập, một truy vấn chiếu ra DTO, có giới hạn số dòng, log `UserId`, bỏ cache hoặc key theo người.

**Phần C**

5. Vô hiệu khóa ngay và cấp khóa mới → xem log hoạt động của khóa cũ → tìm và xóa tài nguyên lạ → báo người liên quan → bỏ khỏi repo, bật quét secret → viết postmortem.
6. Thêm cột `display_name` cho phép `NULL` → code ghi cả hai cột → backfill theo lô → code đọc cột mới → ngừng ghi cột cũ → xóa cột cũ ở đợt sau. Trước đợt cuối, bước nào cũng lùi được bằng cách deploy bản trước.
7. Database, object storage gồm các phiên bản, cache, chỉ mục tìm kiếm, nhà cung cấp email, log. Trả lời rõ: backup không sửa từng dòng, sẽ hết hạn sau N ngày, và nếu phải restore thì áp lại yêu cầu xóa.

**Phần D**

8. `101 × 3 = 303 ms`; còn `2 × 3 = 6 ms` (giả sử mỗi câu vẫn 3 ms).
9. `30 × 5 × 4 = 600` chuỗi; thêm `userId` thành 12.000.000.
