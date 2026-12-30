-- =====================================================================
-- LAB NGÀY 011 — EXPLAIN ANALYZE: ĐỌC PLAN VÀ TÌM NÚT THẮT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết phân tích một query plan thành lời.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Mỗi bài có một plan để đọc. Ghi lại nút tốn thời gian nhất, rows ước lượng vs thực tế, và đề xuất cải thiện. Dùng bản sao lab.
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
-- Chạy EXPLAIN (không ANALYZE) và EXPLAIN ANALYZE cho SELECT count(*) FROM lab.orders. Khác nhau điểm gì?
EXPLAIN SELECT count(*) FROM lab.orders;
EXPLAIN ANALYZE SELECT count(*) FROM lab.orders;
-- Giải thích: EXPLAIN chỉ ước lượng; ANALYZE thực sự chạy và đo thời gian.

-- Ví dụ 2:
-- Thêm BUFFERS: EXPLAIN (ANALYZE, BUFFERS) và đọc shared hit / read.
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM lab.orders;
-- Giải thích: hit = lấy từ cache; read = đọc từ đĩa/OS cache.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Đọc plan JOIN orders-customer: nút nào là cha, nút nào là con? Mô tả bằng comment.
-- TODO


-- Bài 2.2
-- Xem Join type: truy vấn join nhỏ (một khách) so với join lớn (toàn bộ). Loại join là gì?
-- TODO


-- Bài 2.3
-- Sort: EXPLAIN ANALYZE ORDER BY o_totalprice DESC (không LIMIT). Sort Method là gì, dùng bao nhiêu bộ nhớ?
-- TODO


-- Bài 2.4
-- Ảnh hưởng của work_mem: SET work_mem = '64kB' rồi chạy lại Sort ở trên, so sánh Sort Method.
-- TODO


-- Bài 2.5
-- Aggregate: so sánh HashAggregate và GroupAggregate cho GROUP BY o_custkey.
-- TODO


-- Bài 2.6
-- Loops: giải thích "loops=" và vì sao thời gian hiển thị là trung bình mỗi vòng, thử với Nested Loop.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Phát hiện ước lượng sai: tìm truy vấn có rows ước lượng lệch > 10 lần so với thực tế (thử WHERE o_totalprice > 200000 AND o_orderstatus = 'F').
-- TODO


-- Bài 3.2
-- Rows Removed by Filter: tìm chỉ số này trong plan WHERE o_totalprice > 300000 và nêu ý nghĩa.
-- TODO


-- Bài 3.3
-- Tối ưu theo plan: thêm index cho truy vấn trên và so sánh Execution Time trước/sau.
-- TODO


-- Bài 3.4
-- Subquery tương quan: so sánh plan của NOT EXISTS và NOT IN cho khách chưa mua hàng.
-- TODO


-- Bài 3.5
-- CTE: so sánh plan của WITH ... (mặc định) và WITH ... AS MATERIALIZED / NOT MATERIALIZED.
-- TODO


-- Bài 3.6
-- Tìm n+1 dạng SQL: so sánh 1 truy vấn JOIN lấy 10 khách + đơn với 10 truy vấn riêng lẻ (mô phỏng qua 2 EXPLAIN ANALYZE).
-- TODO


-- Bài 3.7
-- Window function trong plan: EXPLAIN ANALYZE row_number() OVER (PARTITION BY o_custkey ORDER BY o_orderdate).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- auto_explain mô phỏng: LOAD 'auto_explain' và cấu hình log_min_duration = 0 rồi chạy một truy vấn.
-- TODO


-- Bài 4.2
-- pg_stat_statements: kiểm tra extension có sẵn không (nếu có, liệt kê 5 truy vấn tốn tổng thời gian nhất).
-- TODO


-- Bài 4.3
-- Kỹ thuật so sánh plan: viết cùng truy vấn bằng JOIN và bằng subquery IN, so sánh plan.
-- TODO


-- Bài 4.4
-- Xuất plan dạng JSON và tách thời gian thực thi bằng jsonb.
-- TODO


-- Bài 4.5
-- Khóa nhẹ: kiểm chứng EXPLAIN ANALYZE trên INSERT thật sự thực hiện ghi, rồi ROLLBACK để không giữ dữ liệu.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: EXPLAIN ANALYZE DELETE sẽ xóa dữ liệu thật không? Kiểm tra bằng ROLLBACK.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: thời gian "Planning Time" so với "Execution Time" của truy vấn trivial SELECT 1.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: chạy cùng truy vấn hai lần liên tiếp, lần hai nhanh hơn không? So sánh shared read.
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
-- Sửa: EXPLAIN ANALYSE SELECT * FROM lab.nonexistent_table.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Tối ưu một truy vấn báo cáo: top 10 khách theo tổng tiền năm 1996 (join customer-orders). Đo trước/sau khi thêm index phù hợp, và ghi lại 3 thay đổi trong plan.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "EXPLAIN ANALYZE: đọc plan và tìm nút thắt" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết phân tích một query plan thành lời.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
