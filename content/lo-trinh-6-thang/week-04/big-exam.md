---
title: Test lớn 1 (tuần 1–4): Database và API
---

<!-- exercise -->
Thiết kế chức năng **nộp đơn nhận nuôi** của CatHub:
1. DDL cho `cats`, `users`, `applications` có đủ PK, FK, CHECK.
2. Ràng buộc: một người không có hai đơn `pending` cho cùng một mèo.
3. Query lấy 20 đơn mới nhất của một mèo, kèm index phù hợp.
4. Endpoint tạo đơn: method, URL, request, các status code.

**Phần B. Đọc code và tìm lỗi (20 phút)**

5. Endpoint sau có ít nhất 6 vấn đề đã học trong tháng 1. Chỉ ra từng chỗ, nêu hậu quả, viết lại:

```csharp
app.MapGet("/getApplications", (int page, int size, string sort, CatHubDb db) =>
{
    try
    {
        return Results.Ok(db.Applications.Include(a => a.User)
            .OrderBy(sort).Skip(page * size).Take(size).ToListAsync().Result);
    }
    catch (Exception e) { return Results.Ok(new { error = e.ToString() }); }
});
```

**Phần C. Tình huống (20 phút)**

6. Trang danh sách đơn chạy 40 ms trên máy bạn, 6 giây ở production. Bảng thật có 3 triệu dòng. Viết ra **thứ tự** các bước bạn kiểm tra và lệnh dùng ở mỗi bước.
7. Người dùng báo: "Em bấm gửi một lần mà thấy hai đơn". Nêu hai nguyên nhân có thể, cách phân biệt chúng bằng log, và cách chặn dứt điểm.
8. Độ trễ tăng vọt lúc 20 giờ, CPU 15%, database gần như rảnh. Bạn nghi điều gì, xem chỉ số nào để xác nhận?

**Phần D. Tính toán (10 phút)**

9. Mỗi request giữ kết nối database 25 ms, pool có 30 kết nối. Tối đa bao nhiêu request mỗi giây? Muốn phục vụ 2.000 request mỗi giây mà không tăng pool thì phải giảm thời gian giữ xuống bao nhiêu?

<!-- answer -->
```sql
CREATE TABLE users (id bigint generated always as identity primary key, email text not null unique);
CREATE TABLE cats (id bigint generated always as identity primary key, name text not null,
  status text not null check (status in ('available','adopted')));
CREATE TABLE applications (id bigint generated always as identity primary key,
  cat_id bigint not null references cats(id), user_id bigint not null references users(id),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now());
CREATE UNIQUE INDEX one_pending ON applications (cat_id, user_id) WHERE status = 'pending';
CREATE INDEX applications_cat_recent ON applications (cat_id, created_at DESC);
SELECT id, user_id, status, created_at FROM applications
WHERE cat_id = 1 ORDER BY created_at DESC LIMIT 20;
```
Endpoint: `POST /api/cats/{id}/applications`. Trả 201 kèm Location; 400 dữ liệu sai; 401 chưa đăng nhập; 404 không có mèo; 409 đã có đơn pending hoặc mèo không còn available.

**Phần B**

5. Các vấn đề: (1) URL có động từ. (2) `size` không giới hạn, `sort` nhận cột bất kỳ. (3) `.Result` chặn luồng. (4) Không có `CancellationToken`. (5) Trả entity kèm cả `User`, có thể lộ email và mật khẩu băm. (6) OFFSET chậm ở trang sâu và lặp dòng khi có đơn mới. (7) Lỗi mà trả 200. (8) Lộ stack trace, không ghi log. (9) Không kiểm tra quyền xem đơn.

```csharp
app.MapGet("/api/v1/cats/{catId:long}/applications", async (long catId, long? after, CatHubDb db, CancellationToken ct, int limit = 20) =>
{
    if (limit is < 1 or > 100) throw new RuleException(400, "limit phải từ 1 đến 100.");
    var last = after ?? long.MaxValue;
    var rows = await db.Applications.AsNoTracking().Where(a => a.CatId == catId && a.Id < last)
        .OrderByDescending(a => a.Id).Take(limit + 1)
        .Select(a => new ApplicationRow(a.Id, a.Status, a.CreatedAt)).ToListAsync(ct);
    var items = rows.Take(limit).ToList();
    return Results.Ok(new { items, next = rows.Count > limit ? items[^1].Id : (long?)null });
}).RequireAuthorization("ShelterStaff");
```

Truy vấn này cần index `(cat_id, id DESC)`.

**Phần C**

6. Lấy đúng câu SQL (log của EF Core hoặc `pg_stat_statements`) → chạy `EXPLAIN (ANALYZE, BUFFERS)` với dữ liệu cỡ thật → tìm `Seq Scan`, chênh lệch giữa số dòng ước lượng và số dòng thật, `Sort` tràn ra đĩa → kiểm tra số câu SQL mỗi request (N+1) → thêm index hoặc sửa câu truy vấn → đo lại bằng cùng cách. Thêm index trước khi đo là đoán mò.
7. (a) Client hoặc proxy tự gửi lại sau timeout: log có hai request, **cùng** `Idempotency-Key` hoặc cách nhau đúng khoảng timeout. (b) Bấm đúp: hai request cách nhau vài chục mili giây, hai mã request khác nhau. Chặn dứt điểm cả hai bằng unique index một phần, trả 409, hoặc trả lại đơn cũ nếu cùng key.
8. Cạn thread pool do có chỗ chặn luồng, hoặc cạn pool kết nối. Xem `ThreadPool Queue Length` và `ThreadPool Thread Count` bằng `dotnet-counters`; nếu là pool kết nối thì log có lỗi timeout khi lấy kết nối. Sau đó tìm `.Result`, `.Wait()`, `Thread.Sleep`, và giao dịch gọi API ngoài.

**Phần D**

9. 30 / 0,025 = **1.200** request mỗi giây. Muốn 2.000 thì 30 / 2.000 = 0,015 giây, tức là giữ không quá **15 ms**.
