-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 014 — ÔN TẬP TUẦN 2: INDEX, PLAN, PHÂN TRANG
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Tạo bảng trước/sau và chỉ ra index nào thực sự hữu ích.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
SELECT count(*) FROM lab.orders WHERE o_orderdate >= DATE '1996-01-01' AND o_orderdate < DATE '1997-01-01';

-- Bài 2.2
-- Viết lại: WHERE o_custkey + 0 = 100 và WHERE o_custkey = 100 có cùng plan không?
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey + 0 = 100;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;

-- Bài 2.3
-- Chọn index cho truy vấn: đơn của khách theo ngày giảm dần, 10 dòng đầu. Tạo và chứng minh.
CREATE INDEX idx_o_cust_date ON lab.orders (o_custkey, o_orderdate DESC);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 10;

-- Bài 2.4
-- Dùng pg_stat_user_indexes tìm index nào đã được scan (idx_scan > 0) sau các bài trên.
SELECT indexrelname, idx_scan FROM pg_stat_user_indexes WHERE schemaname = 'lab' ORDER BY idx_scan DESC;

-- Bài 2.5
-- Phân trang OFFSET trang 3 (20 dòng) theo o_orderkey.
SELECT o_orderkey FROM lab.orders ORDER BY o_orderkey LIMIT 20 OFFSET 40;

-- Bài 2.6
-- Phân trang keyset sau o_orderkey = 1000.
SELECT o_orderkey FROM lab.orders WHERE o_orderkey > 1000 ORDER BY o_orderkey LIMIT 20;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Covering index cho truy vấn: sum o_totalprice theo khách (o_custkey = 100).
CREATE INDEX idx_o_cover ON lab.orders (o_custkey) INCLUDE (o_totalprice);
VACUUM (ANALYZE) lab.orders;
EXPLAIN SELECT sum(o_totalprice) FROM lab.orders WHERE o_custkey = 100;

-- Bài 3.2
-- Partial index cho đơn mở (o_orderstatus = 'O'), truy vấn theo ngày.
CREATE INDEX idx_o_open ON lab.orders (o_orderdate) WHERE o_orderstatus = 'O';
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'O' AND o_orderdate >= DATE '1998-06-01';

-- Bài 3.3
-- Index trên lineitem để tăng tốc join với orders. Tạo index và chứng minh bằng EXPLAIN ANALYZE.
CREATE INDEX idx_l_ok ON lab.lineitem (l_orderkey);
ANALYZE lab.lineitem;
EXPLAIN ANALYZE SELECT o.o_orderkey, sum(l.l_extendedprice) FROM lab.orders o JOIN lab.lineitem l ON l.l_orderkey = o.o_orderkey WHERE o.o_custkey = 100 GROUP BY 1;

-- Bài 3.4
-- So sánh NOT IN và NOT EXISTS cho khách chưa mua hàng (EXPLAIN ANALYZE cả hai).
EXPLAIN ANALYZE SELECT count(*) FROM lab.customer c WHERE NOT EXISTS (SELECT 1 FROM lab.orders o WHERE o.o_custkey = c.c_custkey);
-- Cẩn thận: với work_mem mặc định (4MB), bảng băm cho 1,5 triệu o_custkey không vừa bộ nhớ nên NOT IN quét lại
-- danh sách cho từng khách và chạy rất lâu (hàng giờ). Xem plan đó bằng EXPLAIN, rồi tăng work_mem mới chạy thật.
EXPLAIN SELECT count(*) FROM lab.customer c WHERE c.c_custkey NOT IN (SELECT o_custkey FROM lab.orders);   -- SubPlan thường
SET work_mem = '256MB';
EXPLAIN ANALYZE SELECT count(*) FROM lab.customer c WHERE c.c_custkey NOT IN (SELECT o_custkey FROM lab.orders);   -- hashed SubPlan
RESET work_mem;

-- Bài 3.5
-- Thống kê: xem n_distinct của o_custkey và so với count(DISTINCT).
SELECT (SELECT n_distinct FROM pg_stats WHERE schemaname='lab' AND tablename='orders' AND attname='o_custkey') AS uoc_luong, (SELECT count(DISTINCT o_custkey) FROM lab.orders) AS thuc_te;

-- Bài 3.6
-- Ép Seq Scan để so sánh với index scan cho o_custkey = 100.
SET enable_indexscan = off; SET enable_bitmapscan = off;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 100;
RESET enable_indexscan; RESET enable_bitmapscan;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 100;

-- Bài 3.7
-- Sort ra đĩa: giảm work_mem và quan sát Sort Method.
SET work_mem = '64kB';
EXPLAIN (ANALYZE) SELECT * FROM lab.orders ORDER BY o_totalprice LIMIT 100000;
RESET work_mem;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Xác định index thừa: tìm index có tiền tố trùng với index khác trên lab.orders.
SELECT a.indexrelid::regclass AS ngan_hon, b.indexrelid::regclass AS dai_hon FROM pg_index a JOIN pg_index b ON a.indrelid = b.indrelid AND a.indexrelid <> b.indexrelid AND a.indkey::text <> b.indkey::text AND b.indkey::text LIKE a.indkey::text || ' %' WHERE a.indrelid = 'lab.orders'::regclass;

-- Bài 4.2
-- Đo ảnh hưởng của index lên INSERT: chèn 50000 dòng vào bản sao có nhiều index và không index.
CREATE TABLE lab.o_a AS SELECT * FROM public.orders WHERE false;
CREATE TABLE lab.o_b AS SELECT * FROM public.orders WHERE false;
CREATE INDEX ON lab.o_b (o_orderkey); CREATE INDEX ON lab.o_b (o_custkey); CREATE INDEX ON lab.o_b (o_orderdate); CREATE INDEX ON lab.o_b (o_totalprice);
EXPLAIN ANALYZE INSERT INTO lab.o_a SELECT * FROM public.orders LIMIT 50000;
EXPLAIN ANALYZE INSERT INTO lab.o_b SELECT * FROM public.orders LIMIT 50000;

-- Bài 4.3
-- Viết báo cáo top 10 khách theo doanh thu 1996, tạo index để EXPLAIN ANALYZE dùng Index Only Scan.
CREATE INDEX idx_o_date_cover ON lab.orders (o_orderdate) INCLUDE (o_custkey, o_totalprice);
VACUUM (ANALYZE) lab.orders;
EXPLAIN ANALYZE SELECT o_custkey, sum(o_totalprice) t FROM lab.orders WHERE o_orderdate >= DATE '1996-01-01' AND o_orderdate < DATE '1997-01-01' GROUP BY 1 ORDER BY t DESC LIMIT 10;

-- Bài 4.4
-- Keyset phân trang theo (o_totalprice DESC, o_orderkey DESC): viết trang kế và index.
CREATE INDEX idx_o_price_key ON lab.orders (o_totalprice DESC, o_orderkey DESC);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE (o_totalprice, o_orderkey) < (200000, 1000000) ORDER BY o_totalprice DESC, o_orderkey DESC LIMIT 20;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: LIKE '%abc' có dùng được B-tree không?
EXPLAIN SELECT * FROM lab.customer WHERE c_name LIKE '%0010';
-- Giải thích: Không: cần trigram.

-- Bài 5.2
-- Dự đoán: index trên cột 3 giá trị có giúp WHERE o_orderstatus = 'F' không?
CREATE INDEX idx_o_status ON lab.orders (o_orderstatus);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'F';
-- Giải thích: Thường vẫn Seq Scan vì selectivity kém.

-- Bài 5.3
-- Dự đoán: OFFSET sâu và keyset sâu chênh lệch bao nhiêu lần thời gian?
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderkey LIMIT 20 OFFSET 300000;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderkey > 1200000 ORDER BY o_orderkey LIMIT 20;

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE INDEX idx ON lab.orders(o_custkey DESC NULLS BEFORE).
CREATE INDEX idx_o_cust_desc ON lab.orders (o_custkey DESC NULLS LAST);
-- Giải thích: Cú pháp đúng: NULLS FIRST hoặc NULLS LAST.

-- Bài 6.2
-- Sửa: DROP INDEX lab.idx_khong_ton_tai gây lỗi, viết lại an toàn.
DROP INDEX IF EXISTS lab.idx_khong_ton_tai;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Mini review: liệt kê 5 quy tắc index bạn rút ra tuần 2 thành các truy vấn chứng minh (viết mỗi quy tắc kèm một EXPLAIN).
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey::text = '100';
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate = DATE '1995-06-01';
EXPLAIN SELECT * FROM lab.orders ORDER BY o_totalprice DESC LIMIT 20;
EXPLAIN SELECT * FROM lab.customer WHERE c_name LIKE '%0010';
-- Giải thích: Gợi ý 5 quy tắc: sargable, leftmost prefix, ESR, selectivity, chi phí ghi.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Không: cần trigram.
--   • Thường vẫn Seq Scan vì selectivity kém.
--   • Cú pháp đúng: NULLS FIRST hoặc NULLS LAST.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
