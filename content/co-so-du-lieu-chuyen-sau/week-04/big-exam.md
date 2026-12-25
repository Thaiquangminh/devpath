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
