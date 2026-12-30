-- =====================================================================
-- LAB NGÀY 009 — COMPOSITE INDEX: THỨ TỰ CỘT, LEFTMOST PREFIX, COVERING
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Ghi quy tắc chọn thứ tự cột dựa trên điều kiện truy vấn.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Làm trên lab.orders. Với mỗi bài EXPLAIN, ghi lại: có Index Scan không, có Sort không, Filter hay Index Cond.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
ANALYZE lab.orders;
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
-- Tạo index ghép (o_custkey, o_orderdate) và liệt kê các cột của nó qua pg_indexes.
CREATE INDEX idx_cd ON lab.orders (o_custkey, o_orderdate);
ANALYZE lab.orders;
SELECT indexdef FROM pg_indexes WHERE indexname = 'idx_cd';

-- Ví dụ 2:
-- Truy vấn lọc cả hai cột: o_custkey = 100 AND o_orderdate >= 1995-01-01. EXPLAIN.
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 AND o_orderdate >= DATE '1995-01-01';


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Chỉ lọc cột đầu o_custkey = 100: index có dùng được không?
-- TODO


-- Bài 2.2
-- Chỉ lọc cột thứ hai o_orderdate = 1995-06-01: index (o_custkey, o_orderdate) có hiệu quả không?
-- TODO


-- Bài 2.3
-- Hai thứ tự cột: tạo thêm index (o_orderdate, o_custkey). Cùng truy vấn bằng ở cả hai cột, planner chọn index nào?
-- TODO


-- Bài 2.4
-- Quy tắc ESR (Equality, Sort, Range): viết WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5, EXPLAIN. Có Sort không?
-- TODO


-- Bài 2.5
-- Đảo lại: WHERE o_orderdate >= 1995-01-01 ORDER BY o_custkey LIMIT 5. Index (o_custkey, o_orderdate) có tránh được Sort không?
-- TODO


-- Bài 2.6
-- Index Cond và Filter khác nhau thế nào? Lấy một ví dụ từ plan của bài trên và mô tả.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Range ở cột đầu chặn cột sau: WHERE o_custkey BETWEEN 100 AND 200 AND o_orderdate = 1995-06-01. Quan sát Index Cond.
-- TODO


-- Bài 3.2
-- Covering: tạo (o_custkey, o_orderdate) INCLUDE (o_totalprice, o_orderstatus). Truy vấn chỉ chọn 3 cột đó có Index Only Scan không?
-- TODO


-- Bài 3.3
-- Thêm SELECT * vào truy vấn trên: Index Only Scan còn không? Giải thích.
-- TODO


-- Bài 3.4
-- INCLUDE khác với thêm cột vào khóa index chỗ nào? So sánh kích thước idx_cover và idx_cd.
-- TODO


-- Bài 3.5
-- Partial + composite: index (o_custkey, o_orderdate) chỉ cho o_orderstatus = 'O'. Truy vấn nào dùng được?
-- TODO


-- Bài 3.6
-- DESC/ASC hỗn hợp: ORDER BY o_custkey ASC, o_orderdate DESC cần index thế nào để khỏi Sort?
-- TODO


-- Bài 3.7
-- Dùng LIMIT lớn và nhỏ: so sánh plan của ORDER BY o_custkey, o_orderdate LIMIT 10 và LIMIT 1000000.
-- TODO


-- Bài 3.8
-- GROUP BY dùng index: GROUP BY o_custkey có thể quét theo index (GroupAggregate)? EXPLAIN.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Chọn thứ tự cột: đếm số giá trị phân biệt của o_custkey, o_orderdate, o_orderstatus để quyết định cột nào đứng trước.
-- TODO


-- Bài 4.2
-- Index skip scan không có sẵn (PG < 18): mô phỏng "WHERE o_orderdate = x" khi index là (o_orderstatus, o_orderdate) bằng cách thêm điều kiện o_orderstatus IN ('F','O','P').
-- TODO


-- Bài 4.3
-- Đo thật: so sánh Execution Time và Buffers khi chạy WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5 trước và sau khi xóa idx_cd/idx_cover/idx_mix.
-- TODO


-- Bài 4.4
-- Index (a,b) đã có thì index (a) đơn lẻ là dư thừa. Viết lại nhận xét và xóa index dư của o_custkey (nếu có).
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: WHERE o_custkey = 100 OR o_orderdate = 1995-06-01 với index (o_custkey,o_orderdate) và (o_orderdate,o_custkey): Bitmap or Seq Scan?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: WHERE o_orderdate::date = ... với cột đã là date có gây khác biệt plan không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: nhiều index hơn có luôn tốt hơn không? Đo kích thước tổng index so với bảng.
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
-- Sửa: CREATE INDEX ON lab.orders (o_custkey, o_custkey) (lặp cột) — tìm lỗi hoặc ý nghĩa.
-- TODO


-- Bài 6.2
-- Sửa: WHERE o_custkey = 100 AND o_orderdate::text LIKE '1995%' để dùng được index theo ngày.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế index cho 3 truy vấn của CatHub (đơn theo khách, đơn theo ngày, đơn theo trạng thái+ngày) sao cho TỐI THIỂU số index. Dùng EXPLAIN chứng minh từng truy vấn.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Composite index: thứ tự cột, leftmost prefix, covering" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Ghi quy tắc chọn thứ tự cột dựa trên điều kiện truy vấn.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
