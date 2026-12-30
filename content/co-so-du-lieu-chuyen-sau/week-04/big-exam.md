---
title: Bài test lớn: PostgreSQL từ trong ra ngoài
---

<!-- exercise -->
Thời gian 90 phút. Phần B làm với database `shop` trong lab.

**A. Giải thích (mỗi câu 2 điểm)**
1. Vì sao cập nhật một cột boolean có thể sinh nhiều WAL và làm phình mọi index?
2. Truy vấn có index phù hợp mà vẫn quét cả bảng. Nêu bốn nguyên nhân.
3. Read Committed và Repeatable Read khác nhau ở đâu? Mức nào chặn write skew?
4. Vì sao một lệnh ALTER 5 ms có thể làm hệ thống dừng 10 phút? Cách phòng?
5. Replica khác sao lưu ở điểm nào?

**B. Thực hành (mỗi câu 5 điểm)**
6. Trang quản trị cần: 20 đơn mới nhất của trạng thái bất kỳ, tổng số đơn theo trạng thái trong 7 ngày, tìm khách theo một phần email. Viết truy vấn, tạo **ít index nhất**, chứng minh bằng `EXPLAIN (ANALYZE, BUFFERS)`.
7. Thêm cột `orders.kenh text NOT NULL` với giá trị suy ra từ `id % 3` cho dữ liệu cũ, không khóa bảng quá một giây. Viết đủ các bước và chạy.

### Phần bổ sung
1. Sau một đợt phát hành, CPU database lên 90%. Trình tự tìm truy vấn gây ra.
2. Bảng 200 GB chỉ có 40 GB dữ liệu sống. Tìm nguyên nhân và xử lý không dừng hệ thống.
3. Trang hóa đơn thỉnh thoảng hiện tổng sai lúc nhiều người thao tác. Phân tích theo mức cô lập.
4. Migration `ADD COLUMN` treo ở production. Bạn làm gì ngay và viết lại migration thế nào?
5. Replica trễ 20 phút vào giờ cao điểm. Nêu ba nguyên nhân và cách kiểm.
6. Khách báo mất đơn đặt hôm qua. Cách dùng bản sao lưu và WAL để xác minh mà không đụng production.

<!-- answer -->
Tổng 20 điểm, đạt từ 14.

**A.**
1. Ghi phiên bản dòng mới; không HOT được thì mọi index thêm mục mới; lần chạm đầu sau checkpoint ghi cả trang.
2. Bọc hàm, khác kiểu dữ liệu, trả về quá nhiều dòng, thống kê cũ, sai thứ tự cột trong index ghép, `LIKE '%x'`.
3. Ảnh chụp theo câu lệnh và theo transaction. Chỉ Serializable chặn write skew.
4. ALTER chờ một truy vấn dài, mọi truy vấn sau xếp hàng sau nó. `lock_timeout` và thử lại.
5. Replica chép ngay cả lệnh xóa nhầm; sao lưu cho quay về quá khứ.

**B.**
6. `(status, created_at DESC)` phục vụ truy vấn đầu; truy vấn hai cần index theo thời gian: `(created_at) INCLUDE (status)`; trigram GIN trên `email`. Điểm tối đa khi có số `Buffers` trước và sau.
7. `ADD COLUMN kenh text` → `SET DEFAULT` hoặc trigger cho dòng mới → chép theo lô kèm commit → `CHECK … NOT VALID` → `VALIDATE` → `SET NOT NULL` → bỏ CHECK. Mỗi lệnh ALTER có `lock_timeout`.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. `pg_stat_statements` theo tổng thời gian, so trước và sau phát hành, `EXPLAIN (ANALYZE, BUFFERS)` câu nặng nhất, quay lui mã hoặc thêm index bằng `CONCURRENTLY`.
2. Dòng chết do transaction cũ, slot bỏ quên hoặc autovacuum thưa; gỡ vật cản, chỉnh autovacuum cho bảng, `pg_repack`.
3. Read Committed cho mỗi câu một ảnh chụp nên đọc nhiều câu lệch nhau; đọc trong một câu, hoặc Repeatable Read cho báo cáo; khi ghi thì khóa hoặc cập nhật có điều kiện.
4. Hủy migration (nó đang chặn mọi truy vấn sau), tìm transaction giữ khóa; đặt `lock_timeout`, thử lại, tách bước chép dữ liệu.
5. Ghi dồn hoặc transaction lớn, truy vấn dài trên replica, mạng hoặc đĩa replica yếu; xem `pg_stat_replication`, truy vấn đang chạy, tải đĩa.
6. Khôi phục ra máy riêng tới thời điểm cần xem, tra đơn, so với log ứng dụng và log thanh toán; chỉ chép lại dòng thiếu sau khi xác nhận.
