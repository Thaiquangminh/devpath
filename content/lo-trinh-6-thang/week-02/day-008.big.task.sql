-- =====================================================================
-- LAB NGÀY 008 — INDEX B-TREE: TẠO, ĐỌC PLAN, ĐO HIỆU QUẢ
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Lưu kết quả plan và thời gian chạy.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Làm trên bản sao lab.orders / lab.customer / lab.lineitem để không ảnh hưởng bảng gốc. Mỗi bài EXPLAIN: ghi lại loại scan, cost, số dòng ước lượng.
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
-- Bảng lab.orders chưa có index nào. Liệt kê index hiện có của nó qua pg_indexes.
SELECT indexname, indexdef FROM pg_indexes WHERE schemaname = 'lab' AND tablename = 'orders';
-- Giải thích: Bảng tạo bằng CREATE TABLE AS không thừa kế PK/index.

-- Ví dụ 2:
-- Xem kích thước bảng và số dòng ước lượng của lab.orders.
SELECT pg_size_pretty(pg_relation_size('lab.orders')) AS size, reltuples::bigint AS rows_est FROM pg_class WHERE oid = 'lab.orders'::regclass;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- EXPLAIN truy vấn tìm đơn có o_orderkey = 1000 khi chưa có index. Loại scan là gì?
-- TODO


-- Bài 2.2
-- Tạo index B-tree trên o_orderkey rồi ANALYZE, EXPLAIN lại truy vấn trên.
-- TODO


-- Bài 2.3
-- Index trên o_custkey: tìm các đơn của khách hàng 100.
-- TODO


-- Bài 2.4
-- Index trên o_orderdate: đếm đơn trong tháng 3/1995, EXPLAIN.
-- TODO


-- Bài 2.5
-- So sánh EXPLAIN của o_custkey = 100 và o_custkey <> 100. Vì sao khác?
-- TODO


-- Bài 2.6
-- Xem kích thước các index vừa tạo (pg_relation_size) so với kích thước bảng.
-- TODO


-- Bài 2.7
-- Xóa index idx_o_orderkey và tạo lại bằng CREATE INDEX IF NOT EXISTS.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Truy vấn ORDER BY o_orderdate DESC LIMIT 10: planner có dùng idx_o_orderdate không? EXPLAIN.
-- TODO


-- Bài 3.2
-- Hàm bọc cột làm mất index: so sánh EXPLAIN của WHERE EXTRACT(YEAR FROM o_orderdate) = 1995 với dạng khoảng.
-- TODO


-- Bài 3.3
-- Tạo expression index cho truy vấn WHERE lower(c_name) = 'customer#000000010' và chứng minh planner dùng nó.
-- TODO


-- Bài 3.4
-- LIKE tiền tố: WHERE c_name LIKE 'Customer#00000001%' có dùng B-tree thường không? Thử với text_pattern_ops.
-- TODO


-- Bài 3.5
-- LIKE ký tự đầu là %: WHERE c_name LIKE '%0010' có dùng index được không? Giải thích.
-- TODO


-- Bài 3.6
-- Partial index: chỉ index các đơn chưa hoàn tất (o_orderstatus = 'O'). So sánh kích thước với index đầy đủ.
-- TODO


-- Bài 3.7
-- Truy vấn nào dùng được partial index trên? Thử EXPLAIN hai biến thể (có và không có điều kiện o_orderstatus = 'O').
-- TODO


-- Bài 3.8
-- Covering index: INCLUDE (o_totalprice) để truy vấn chỉ cần Index Only Scan.
-- TODO


-- Bài 3.9
-- Unique index: tạo UNIQUE index trên c_custkey của lab.customer, thử chèn trùng.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Đo chi phí ghi: INSERT 20000 dòng vào bảng không index và bảng có 4 index (dùng EXPLAIN ANALYZE, so sánh Execution Time).
-- TODO


-- Bài 4.2
-- Tìm index chưa từng được dùng: truy vấn pg_stat_user_indexes với idx_scan = 0.
-- TODO


-- Bài 4.3
-- Index trùng lặp: tạo thêm idx_o_custkey_dup giống hệt idx_o_custkey. Viết truy vấn phát hiện hai index cùng định nghĩa cột.
-- TODO


-- Bài 4.4
-- JOIN dùng index: so sánh EXPLAIN join lab.orders với lab.customer theo khóa trước và sau khi có index trên o_custkey (một khách cụ thể).
-- TODO


-- Bài 4.5
-- Hash index: tạo hash index trên o_orderkey và nêu một hạn chế so với B-tree.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sau khi tạo index trên cột có độ chọn lọc rất kém (o_orderstatus chỉ 3 giá trị), planner có dùng không? EXPLAIN WHERE o_orderstatus = 'F'.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: WHERE o_custkey::text = '100' có dùng idx_o_custkey không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: WHERE o_custkey = 100 OR o_totalprice > 400000 có dùng index không? EXPLAIN.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: DROP INDEX idx_o_custkey (lỗi vì thiếu schema khi search_path không có lab).
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Truy vấn dashboard: 20 đơn mới nhất của một khách hàng (o_custkey = 100) sắp theo o_orderdate DESC. Thiết kế index tối ưu và chứng minh bằng EXPLAIN (không có Sort).
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Index B-tree: tạo, đọc plan, đo hiệu quả" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Lưu kết quả plan và thời gian chạy.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
