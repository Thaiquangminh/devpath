-- =====================================================================
-- LAB NGÀY 014 — ÔN TẬP TUẦN 2: INDEX, PLAN, PHÂN TRANG
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Tạo bảng trước/sau và chỉ ra index nào thực sự hữu ích.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Tự đặt hẹn giờ 90 phút. Trộn các dạng bài của tuần 2. Mỗi bài cần EXPLAIN hoặc kết quả chứng minh.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer, lab.lineitem;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
CREATE TABLE lab.lineitem AS SELECT * FROM public.lineitem;
ANALYZE lab.orders; ANALYZE lab.customer; ANALYZE lab.lineitem;
SET search_path = lab, public;

SELECT 'region' AS bang, COUNT(*) AS so_dong FROM region   UNION ALL
SELECT 'nation',         COUNT(*)            FROM nation   UNION ALL
SELECT 'supplier',       COUNT(*)            FROM supplier UNION ALL
SELECT 'customer',       COUNT(*)            FROM customer UNION ALL
SELECT 'part',           COUNT(*)            FROM part     UNION ALL
SELECT 'partsupp',       COUNT(*)            FROM partsupp UNION ALL
SELECT 'orders',         COUNT(*)            FROM orders   UNION ALL
SELECT 'lineitem',       COUNT(*)            FROM lineitem;


-- =====================================================================
-- PHẦN 1 — VÍ DỤ MẪU (đọc hiểu, đã có lời giải) (15 phút)
-- Chạy từng câu, đọc kết quả và phần giải thích. Đây là khuôn mẫu cho các phần sau.
-- =====================================================================

-- Ví dụ 1:
-- Tạo index một cột cho lab.orders(o_custkey) và chứng minh nó được dùng với EXPLAIN.
CREATE INDEX idx_o_cust ON lab.orders (o_custkey);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;

-- Ví dụ 2:
-- Liệt kê index của lab.orders cùng kích thước.
SELECT indexrelname, pg_size_pretty(pg_relation_size(indexrelid)) FROM pg_stat_user_indexes WHERE schemaname = 'lab' AND relname = 'orders';


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Viết lại cho sargable: WHERE EXTRACT(YEAR FROM o_orderdate) = 1996 → dạng khoảng.
-- TODO


-- Bài 2.2
-- Viết lại: WHERE o_custkey + 0 = 100 và WHERE o_custkey = 100 có cùng plan không?
-- TODO


-- Bài 2.3
-- Chọn index cho truy vấn: đơn của khách theo ngày giảm dần, 10 dòng đầu. Tạo và chứng minh.
-- TODO


-- Bài 2.4
-- Dùng pg_stat_user_indexes tìm index nào đã được scan (idx_scan > 0) sau các bài trên.
-- TODO


-- Bài 2.5
-- Phân trang OFFSET trang 3 (20 dòng) theo o_orderkey.
-- TODO


-- Bài 2.6
-- Phân trang keyset sau o_orderkey = 1000.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Covering index cho truy vấn: sum o_totalprice theo khách (o_custkey = 100).
-- TODO


-- Bài 3.2
-- Partial index cho đơn mở (o_orderstatus = 'O'), truy vấn theo ngày.
-- TODO


-- Bài 3.3
-- Index trên lineitem để tăng tốc join với orders. Tạo index và chứng minh bằng EXPLAIN ANALYZE.
-- TODO


-- Bài 3.4
-- So sánh NOT IN và NOT EXISTS cho khách chưa mua hàng (EXPLAIN ANALYZE cả hai).
-- TODO


-- Bài 3.5
-- Thống kê: xem n_distinct của o_custkey và so với count(DISTINCT).
-- TODO


-- Bài 3.6
-- Ép Seq Scan để so sánh với index scan cho o_custkey = 100.
-- TODO


-- Bài 3.7
-- Sort ra đĩa: giảm work_mem và quan sát Sort Method.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Xác định index thừa: tìm index có tiền tố trùng với index khác trên lab.orders.
-- TODO


-- Bài 4.2
-- Đo ảnh hưởng của index lên INSERT: chèn 50000 dòng vào bản sao có nhiều index và không index.
-- TODO


-- Bài 4.3
-- Viết báo cáo top 10 khách theo doanh thu 1996, tạo index để EXPLAIN ANALYZE dùng Index Only Scan.
-- TODO


-- Bài 4.4
-- Keyset phân trang theo (o_totalprice DESC, o_orderkey DESC): viết trang kế và index.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: LIKE '%abc' có dùng được B-tree không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: index trên cột 3 giá trị có giúp WHERE o_orderstatus = 'F' không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: OFFSET sâu và keyset sâu chênh lệch bao nhiêu lần thời gian?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE INDEX idx ON lab.orders(o_custkey DESC NULLS BEFORE).
-- TODO


-- Bài 6.2
-- Sửa: DROP INDEX lab.idx_khong_ton_tai gây lỗi, viết lại an toàn.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Mini review: liệt kê 5 quy tắc index bạn rút ra tuần 2 thành các truy vấn chứng minh (viết mỗi quy tắc kèm một EXPLAIN).
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Ôn tập tuần 2: index, plan, phân trang" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Tạo bảng trước/sau và chỉ ra index nào thực sự hữu ích.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
