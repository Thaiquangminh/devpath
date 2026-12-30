-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 010 — SELECTIVITY, THỐNG KÊ VÀ CÁC LOẠI SCAN
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Giải thích vì sao có index nhưng planner vẫn có thể không dùng.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
SELECT round(count(*) FILTER (WHERE l_shipmode = 'AIR')::numeric / count(*), 4) AS sel FROM lab.lineitem;

-- Bài 2.2
-- Xem thống kê planner lưu cho l_shipmode trong pg_stats (n_distinct, most_common_vals, most_common_freqs).
SELECT n_distinct, most_common_vals, most_common_freqs FROM pg_stats WHERE schemaname = 'lab' AND tablename = 'lineitem' AND attname = 'l_shipmode';

-- Bài 2.3
-- EXPLAIN WHERE l_partkey = 100 (rất chọn lọc). Loại scan?
EXPLAIN SELECT * FROM lab.lineitem WHERE l_partkey = 100;
-- Giải thích: Index Scan hoặc Bitmap Heap Scan.

-- Bài 2.4
-- EXPLAIN WHERE l_shipmode = 'AIR' (khoảng 1/7 bảng). Loại scan?
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipmode = 'AIR';
-- Giải thích: Thường Seq Scan hoặc Bitmap Heap Scan vì khớp nhiều.

-- Bài 2.5
-- EXPLAIN truy vấn lấy khoảng ngày rất hẹp (1 ngày) so với khoảng rất rộng (cả bảng).
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate = DATE '1995-06-01';
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate >= DATE '1992-01-01';
-- Giải thích: Tỉ lệ dòng khớp càng lớn, Seq Scan càng có lợi.

-- Bài 2.6
-- Đọc plan: trong EXPLAIN ANALYZE, so sánh "rows" ước lượng và "actual rows" cho l_partkey = 100.
EXPLAIN ANALYZE SELECT * FROM lab.lineitem WHERE l_partkey = 100;
-- Giải thích: Chênh lệch lớn nghĩa là thống kê lệch.

-- Bài 2.7
-- Index Only Scan: truy vấn chỉ lấy l_shipdate với điều kiện khoảng, sau VACUUM.
EXPLAIN SELECT l_shipdate FROM lab.lineitem WHERE l_shipdate >= DATE '1998-01-01';

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Bitmap Scan: tìm cách ép planner chọn Bitmap bằng cách tắt Index Scan (SET enable_indexscan = off) và quan sát.
SET enable_indexscan = off;
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate BETWEEN DATE '1995-01-01' AND DATE '1995-01-31';
RESET enable_indexscan;
-- Giải thích: Chỉ dùng enable_* để thí nghiệm, đừng để trong production.

-- Bài 3.2
-- Ép Seq Scan và Index Scan lần lượt cho cùng truy vấn l_shipmode = 'AIR', so sánh Execution Time.
SET enable_seqscan = off;
EXPLAIN (ANALYZE) SELECT count(*) FROM lab.lineitem WHERE l_shipmode = 'AIR';
RESET enable_seqscan;
SET enable_indexscan = off; SET enable_bitmapscan = off;
EXPLAIN (ANALYZE) SELECT count(*) FROM lab.lineitem WHERE l_shipmode = 'AIR';
RESET enable_indexscan; RESET enable_bitmapscan;

-- Bài 3.3
-- random_page_cost: đổi SET random_page_cost = 1.1 (SSD) và xem plan của l_shipdate khoảng vừa phải có đổi không.
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate BETWEEN DATE '1995-01-01' AND DATE '1995-06-30';
SET random_page_cost = 1.1;
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate BETWEEN DATE '1995-01-01' AND DATE '1995-06-30';
RESET random_page_cost;
-- Giải thích: random_page_cost thấp khiến Index Scan rẻ hơn so với Seq Scan.

-- Bài 3.4
-- Điểm cắt: tìm khoảng ngày bắt đầu khiến planner đổi từ Index/Bitmap sang Seq Scan (thử 1 tuần, 1 tháng, 6 tháng, 2 năm).
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate < DATE '1992-01-08';
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate < DATE '1992-02-01';
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate < DATE '1992-07-01';
EXPLAIN SELECT * FROM lab.lineitem WHERE l_shipdate < DATE '1994-01-01';

-- Bài 3.5
-- Tương quan vật lý: xem pg_stats.correlation của l_shipdate và l_partkey. Cột nào quét index hiệu quả hơn?
SELECT attname, correlation FROM pg_stats WHERE schemaname = 'lab' AND tablename = 'lineitem' AND attname IN ('l_shipdate','l_partkey','l_orderkey');
-- Giải thích: correlation gần ±1 nghĩa là dữ liệu sắp theo cột đó trên đĩa nên quét index ít nhảy trang.

-- Bài 3.6
-- CLUSTER lab.lineitem theo l_shipdate rồi xem lại correlation.
CLUSTER lab.lineitem USING idx_l_ship;
ANALYZE lab.lineitem;
SELECT attname, correlation FROM pg_stats WHERE schemaname = 'lab' AND tablename = 'lineitem' AND attname = 'l_shipdate';
-- Giải thích: CLUSTER khóa bảng và chỉ sắp một lần; dữ liệu mới không tự theo.

-- Bài 3.7
-- Ước lượng sai: truy vấn hai điều kiện tương quan (l_shipmode = 'AIR' AND l_shipinstruct = 'DELIVER IN PERSON'). So rows ước lượng và thực tế.
EXPLAIN ANALYZE SELECT * FROM lab.lineitem WHERE l_shipmode = 'AIR' AND l_shipinstruct = 'DELIVER IN PERSON';
-- Giải thích: Planner giả định các cột độc lập nên có thể ước lượng lệch.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Thống kê mở rộng: CREATE STATISTICS cho (l_shipmode, l_shipinstruct) rồi ANALYZE và xem estimate.
CREATE STATISTICS st_ship (dependencies, ndistinct) ON l_shipmode, l_shipinstruct FROM lab.lineitem;
ANALYZE lab.lineitem;
EXPLAIN ANALYZE SELECT * FROM lab.lineitem WHERE l_shipmode = 'AIR' AND l_shipinstruct = 'DELIVER IN PERSON';

-- Bài 4.2
-- Tăng độ chi tiết thống kê: ALTER COLUMN l_partkey SET STATISTICS 500, ANALYZE, so sánh n_distinct.
ALTER TABLE lab.lineitem ALTER COLUMN l_partkey SET STATISTICS 500;
ANALYZE lab.lineitem;
SELECT n_distinct FROM pg_stats WHERE schemaname='lab' AND tablename='lineitem' AND attname='l_partkey';

-- Bài 4.3
-- Parallel Seq Scan: EXPLAIN count(*) toàn bảng và tìm "Workers Planned". Giải thích điều kiện để có song song.
EXPLAIN SELECT count(*) FROM lab.lineitem;
-- Giải thích: Bảng đủ lớn và max_parallel_workers_per_gather > 0.

-- Bài 4.4
-- Tắt song song (SET max_parallel_workers_per_gather = 0) và so sánh thời gian thực.
SET max_parallel_workers_per_gather = 0;
EXPLAIN ANALYZE SELECT count(*) FROM lab.lineitem;
RESET max_parallel_workers_per_gather;

-- Bài 4.5
-- Tính chi phí: đọc phần "cost=" của Seq Scan và giải thích công thức (relpages*seq_page_cost + rows*cpu_tuple_cost).
SELECT relpages, reltuples, relpages*1.0 + reltuples*0.01 AS cost_uoc_tinh FROM pg_class WHERE oid = 'lab.lineitem'::regclass;
EXPLAIN SELECT * FROM lab.lineitem;
-- Giải thích: Con số gần với cost cuối của Seq Scan (mặc định seq_page_cost=1, cpu_tuple_cost=0.01).

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sau khi INSERT thêm nhiều dòng mà chưa ANALYZE, planner có ước lượng đúng không? Thí nghiệm bằng cách thêm 50000 dòng của 1 l_partkey mới.
INSERT INTO lab.lineitem SELECT * FROM lab.lineitem WHERE l_partkey = 100 LIMIT 5;
EXPLAIN ANALYZE SELECT * FROM lab.lineitem WHERE l_partkey = 100;
ANALYZE lab.lineitem;
EXPLAIN ANALYZE SELECT * FROM lab.lineitem WHERE l_partkey = 100;
-- Giải thích: Autovacuum thường tự ANALYZE, nhưng ngay sau thay đổi lớn có thể lệch.

-- Bài 5.2
-- Dự đoán: LIMIT 1 trên điều kiện hiếm khớp làm plan nhanh hay chậm? Thử l_partkey = -1 LIMIT 1.
EXPLAIN ANALYZE SELECT * FROM lab.lineitem WHERE l_partkey = -1 LIMIT 1;
-- Giải thích: Không có dòng khớp nên Index Scan trả về ngay.

-- Bài 5.3
-- Dự đoán: count(*) có dùng Index Only Scan nhanh hơn Seq Scan không? Thử trên lab.lineitem.
EXPLAIN ANALYZE SELECT count(*) FROM lab.lineitem;
-- Giải thích: PostgreSQL phải kiểm tra visibility nên count(*) toàn bảng luôn tốn kém.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa lỗi cú pháp: EXPLAIN ANALYZE VERBOSE BUFFERS SELECT 1.
EXPLAIN (ANALYZE, VERBOSE, BUFFERS) SELECT 1;
-- Giải thích: Các tùy chọn đặt trong ngoặc, ngăn cách bằng dấu phẩy.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "bảng tra cứu" 3 dòng cho CatHub: tỉ lệ selectivity ước tính khi nào dùng Index, Bitmap, Seq Scan trên lineitem, dựa trên số liệu bạn đã đo. Viết thành truy vấn tổng hợp 3 mức (hẹp / vừa / rộng).
SELECT 'hep' AS muc, count(*) FILTER (WHERE l_partkey = 100) AS khop, count(*) AS tong FROM lab.lineitem
UNION ALL SELECT 'vua', count(*) FILTER (WHERE l_shipdate BETWEEN DATE '1995-01-01' AND DATE '1995-03-31'), count(*) FROM lab.lineitem
UNION ALL SELECT 'rong', count(*) FILTER (WHERE l_shipmode = 'AIR'), count(*) FROM lab.lineitem;
-- Giải thích: Ghi kết quả vào sổ tay: tỉ lệ khớp nhỏ thì Index, trung bình thì Bitmap, lớn thì Seq Scan.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Index Scan hoặc Bitmap Heap Scan.
--   • Thường Seq Scan hoặc Bitmap Heap Scan vì khớp nhiều.
--   • Tỉ lệ dòng khớp càng lớn, Seq Scan càng có lợi.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
