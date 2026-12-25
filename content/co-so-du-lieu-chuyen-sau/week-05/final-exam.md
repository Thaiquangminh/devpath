---
title: Bài test cuối khóa: Cơ sở dữ liệu chuyên sâu
---

<!-- exercise -->
Thời gian 100 phút.

**A. Giải thích ngắn (mỗi câu 2 điểm)**
1. Kể điều xảy ra từ lúc gõ `UPDATE` tới lúc `COMMIT` trả về: trang, WAL, index, đĩa.
2. Hai người cùng rút tiền, số dư âm. Nêu ba cách chặn và khi nào chọn mỗi cách.
3. Kế hoạch ghi `rows=1` nhưng thật là 80.000. Vì sao nguy hiểm, và làm gì?
4. Phân vùng, replica, shard: mỗi cái giải quyết vấn đề gì?
5. Vì sao ghi database rồi **xóa** cache tốt hơn ghi đè cache?

**B. Tình huống (mỗi câu 5 điểm)**
6. 10 giờ sáng, API hết giờ hàng loạt, CPU của database 5%, 190 trên 200 kết nối đang dùng. Viết các truy vấn theo thứ tự, và xử lý cho hai nguyên nhân có thể.
7. Bảng `events` 2 tỉ dòng, `id int` còn 3 tháng là hết. Viết kế hoạch từng bước, có quay lui.
8. Đề xuất kho dữ liệu cho ứng dụng gọi xe: tài khoản, chuyến đi, vị trí tài xế mỗi 3 giây (50.000 tài xế), tìm tài xế gần, lịch sử giá, báo cáo. Có tính toán lượng ghi.

<!-- answer -->
Tổng 25 điểm, đạt từ 17.

**A.**
1. Tìm dòng, khóa dòng, ghi phiên bản mới trong trang ở bộ đệm, thêm mục index (hoặc HOT), ghi WAL vào bộ đệm; commit đẩy WAL xuống đĩa bằng fsync rồi mới trả lời; trang bẩn ghi sau lúc checkpoint.
2. `UPDATE` có điều kiện (đơn giản nhất); `FOR UPDATE` (logic nhiều bước); Serializable kèm thử lại (quy tắc trên nhiều dòng). Thêm `CHECK (so_du >= 0)` làm lưới cuối.
3. Chọn Nested Loop lặp 80.000 lần. `ANALYZE`, thống kê mở rộng, cột sinh, viết lại điều kiện.
4. Xóa và bảo trì dữ liệu lớn; đọc nhiều và dự phòng; ghi và dung lượng vượt một máy.
5. Hai người ghi cùng lúc có thể ghi đè cache ngược thứ tự, để lại giá trị cũ vô thời hạn. Xóa thì lần đọc sau lấy lại từ nguồn sự thật.

**B.**
6. `pg_stat_activity` nhóm theo `state` và `wait_event`; tìm transaction mở lâu nhất; `pg_blocking_pids`. (a) `idle in transaction`: ứng dụng gọi API ngoài trong transaction: cắt kết nối gốc, đặt timeout, sửa mã. (b) Chuỗi khóa do ALTER hoặc job: hủy lệnh gốc, đặt `lock_timeout`. Tăng `max_connections` không phải lời giải.
7. Cột `bigint` mới, trigger, chép theo lô (tính tốc độ: 2 tỉ dòng ở 20.000 dòng mỗi giây là khoảng 28 giờ), index duy nhất `CONCURRENTLY`, cả khóa ngoại trỏ tới, đổi vai trong transaction ngắn có `lock_timeout`, giữ cột cũ một thời gian để quay lui. Phương án tạm: dùng dải số âm để mua thêm thời gian.
8. 50.000 / 3 ≈ 17.000 lượt ghi vị trí mỗi giây: để vị trí **hiện tại** trong Redis GEO, đẩy lịch sử qua Kafka sang ClickHouse hoặc kho phân vùng theo ngày. Tài khoản, chuyến đi, tiền ở PostgreSQL. Báo cáo đọc từ kho phân tích.
