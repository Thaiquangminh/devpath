-- =====================================================================
-- LAB NGÀY 010 — SELECTIVITY, THỐNG KÊ VÀ CÁC LOẠI SCAN
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Giải thích vì sao có index nhưng planner vẫn có thể không dùng.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Quan sát khi nào planner chọn Seq Scan, Index Scan, Bitmap Scan, Index Only Scan. Làm trên bản sao lab.lineitem.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.lineitem;
CREATE TABLE lab.lineitem AS SELECT * FROM public.lineitem;
CREATE INDEX idx_l_ship ON lab.lineitem (l_shipdate);
CREATE INDEX idx_l_part ON lab.lineitem (l_partkey);
CREATE INDEX idx_l_mode ON lab.lineitem (l_shipmode);
VACUUM (ANALYZE) lab.lineitem;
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
-- Xem số dòng và số trang của lab.lineitem qua pg_class (reltuples, relpages).
SELECT reltuples::bigint, relpages FROM pg_class WHERE oid = 'lab.lineitem'::regclass;

-- Ví dụ 2:
-- Đếm giá trị phân biệt của l_shipmode, l_partkey, l_shipdate.
SELECT count(DISTINCT l_shipmode) AS mode, count(DISTINCT l_partkey) AS part, count(DISTINCT l_shipdate) AS ship FROM lab.lineitem;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Tính selectivity thực tế của l_shipmode = 'AIR' (tỉ lệ dòng khớp).
-- TODO


-- Bài 2.2
-- Xem thống kê planner lưu cho l_shipmode trong pg_stats (n_distinct, most_common_vals, most_common_freqs).
-- TODO


-- Bài 2.3
-- EXPLAIN WHERE l_partkey = 100 (rất chọn lọc). Loại scan?
-- TODO


-- Bài 2.4
-- EXPLAIN WHERE l_shipmode = 'AIR' (khoảng 1/7 bảng). Loại scan?
-- TODO


-- Bài 2.5
-- EXPLAIN truy vấn lấy khoảng ngày rất hẹp (1 ngày) so với khoảng rất rộng (cả bảng).
-- TODO


-- Bài 2.6
-- Đọc plan: trong EXPLAIN ANALYZE, so sánh "rows" ước lượng và "actual rows" cho l_partkey = 100.
-- TODO


-- Bài 2.7
-- Index Only Scan: truy vấn chỉ lấy l_shipdate với điều kiện khoảng, sau VACUUM.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Bitmap Scan: tìm cách ép planner chọn Bitmap bằng cách tắt Index Scan (SET enable_indexscan = off) và quan sát.
-- TODO


-- Bài 3.2
-- Ép Seq Scan và Index Scan lần lượt cho cùng truy vấn l_shipmode = 'AIR', so sánh Execution Time.
-- TODO


-- Bài 3.3
-- random_page_cost: đổi SET random_page_cost = 1.1 (SSD) và xem plan của l_shipdate khoảng vừa phải có đổi không.
-- TODO


-- Bài 3.4
-- Điểm cắt: tìm khoảng ngày bắt đầu khiến planner đổi từ Index/Bitmap sang Seq Scan (thử 1 tuần, 1 tháng, 6 tháng, 2 năm).
-- TODO


-- Bài 3.5
-- Tương quan vật lý: xem pg_stats.correlation của l_shipdate và l_partkey. Cột nào quét index hiệu quả hơn?
-- TODO


-- Bài 3.6
-- CLUSTER lab.lineitem theo l_shipdate rồi xem lại correlation.
-- TODO


-- Bài 3.7
-- Ước lượng sai: truy vấn hai điều kiện tương quan (l_shipmode = 'AIR' AND l_shipinstruct = 'DELIVER IN PERSON'). So rows ước lượng và thực tế.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Thống kê mở rộng: CREATE STATISTICS cho (l_shipmode, l_shipinstruct) rồi ANALYZE và xem estimate.
-- TODO


-- Bài 4.2
-- Tăng độ chi tiết thống kê: ALTER COLUMN l_partkey SET STATISTICS 500, ANALYZE, so sánh n_distinct.
-- TODO


-- Bài 4.3
-- Parallel Seq Scan: EXPLAIN count(*) toàn bảng và tìm "Workers Planned". Giải thích điều kiện để có song song.
-- TODO


-- Bài 4.4
-- Tắt song song (SET max_parallel_workers_per_gather = 0) và so sánh thời gian thực.
-- TODO


-- Bài 4.5
-- Tính chi phí: đọc phần "cost=" của Seq Scan và giải thích công thức (relpages*seq_page_cost + rows*cpu_tuple_cost).
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sau khi INSERT thêm nhiều dòng mà chưa ANALYZE, planner có ước lượng đúng không? Thí nghiệm bằng cách thêm 50000 dòng của 1 l_partkey mới.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: LIMIT 1 trên điều kiện hiếm khớp làm plan nhanh hay chậm? Thử l_partkey = -1 LIMIT 1.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: count(*) có dùng Index Only Scan nhanh hơn Seq Scan không? Thử trên lab.lineitem.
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
-- Sửa lỗi cú pháp: EXPLAIN ANALYZE VERBOSE BUFFERS SELECT 1.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "bảng tra cứu" 3 dòng cho CatHub: tỉ lệ selectivity ước tính khi nào dùng Index, Bitmap, Seq Scan trên lineitem, dựa trên số liệu bạn đã đo. Viết thành truy vấn tổng hợp 3 mức (hẹp / vừa / rộng).
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Selectivity, thống kê và các loại scan" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Giải thích vì sao có index nhưng planner vẫn có thể không dùng.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
