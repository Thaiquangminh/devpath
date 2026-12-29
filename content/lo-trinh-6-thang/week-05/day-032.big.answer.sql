-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 032 — TỐI ƯU TRUY VẤN: VIẾT LẠI, GIẢM CỘT, KIỂM TRA INDEX, ĐO TRƯỚC/SAU
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đo lại cùng kịch bản trước/sau.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Mỗi bài: chạy bản "chậm" và bản "tối ưu", ghi Execution Time và Buffers của cả hai. Làm trên bản sao lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer, lab.lineitem, lab.part;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
CREATE TABLE lab.lineitem AS SELECT * FROM public.lineitem;
CREATE TABLE lab.part AS SELECT * FROM public.part;
ANALYZE lab.orders; ANALYZE lab.customer; ANALYZE lab.lineitem; ANALYZE lab.part;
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
-- Quy trình tối ưu 5 bước: viết thành một truy vấn VALUES (đo, đọc plan, đoán nguyên nhân, sửa một thứ, đo lại).
SELECT * FROM (VALUES (1,'Đo baseline (EXPLAIN ANALYZE, BUFFERS)'),(2,'Đọc plan: nút tốn nhất, rows ước lượng vs thực'),(3,'Đoán nguyên nhân (index, viết lại, thống kê)'),(4,'Sửa MỘT thứ'),(5,'Đo lại và ghi lại')) t(buoc, viec);

-- Ví dụ 2:
-- Baseline: truy vấn top 10 khách theo tổng tiền năm 1996. Ghi Execution Time.
EXPLAIN (ANALYZE, BUFFERS) SELECT c.c_name, sum(o.o_totalprice) t FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01' GROUP BY c.c_name ORDER BY t DESC LIMIT 10;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- SELECT * so với chọn cột: so sánh lượng dữ liệu đọc (Buffers) khi lấy 50000 đơn.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab.orders WHERE o_orderkey < 200000;
EXPLAIN (ANALYZE, BUFFERS) SELECT o_orderkey, o_totalprice FROM lab.orders WHERE o_orderkey < 200000;

-- Bài 2.2
-- Thêm index cho điều kiện lọc ngày của baseline và đo lại.
CREATE INDEX idx_o_date_inc ON lab.orders (o_orderdate) INCLUDE (o_custkey, o_totalprice);
VACUUM (ANALYZE) lab.orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT c.c_name, sum(o.o_totalprice) t FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01' GROUP BY c.c_name ORDER BY t DESC LIMIT 10;

-- Bài 2.3
-- Hàm bọc cột: viết lại WHERE date_trunc('month', o_orderdate) = '1996-03-01' thành dạng khoảng và so sánh plan.
EXPLAIN ANALYZE SELECT count(*) FROM lab.orders WHERE date_trunc('month', o_orderdate) = DATE '1996-03-01';
EXPLAIN ANALYZE SELECT count(*) FROM lab.orders WHERE o_orderdate >= DATE '1996-03-01' AND o_orderdate < DATE '1996-04-01';

-- Bài 2.4
-- DISTINCT thừa: tìm khách có đơn bằng JOIN + DISTINCT so với EXISTS.
EXPLAIN ANALYZE SELECT DISTINCT c.c_custkey FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey;
EXPLAIN ANALYZE SELECT c.c_custkey FROM lab.customer c WHERE EXISTS (SELECT 1 FROM lab.orders o WHERE o.o_custkey = c.c_custkey);
-- Giải thích: EXISTS dừng ở dòng khớp đầu tiên; tránh khử trùng lặp.

-- Bài 2.5
-- OR trên hai cột khác nhau: viết lại bằng UNION ALL (nhớ loại trùng).
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 100 OR o_orderkey = 5;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 100 UNION SELECT * FROM lab.orders WHERE o_orderkey = 5;

-- Bài 2.6
-- count(*) toàn bảng: so sánh với ước lượng nhanh từ pg_class.reltuples. Khi nào chấp nhận ước lượng?
SELECT (SELECT count(*) FROM lab.orders) AS chinh_xac, (SELECT reltuples::bigint FROM pg_class WHERE oid = 'lab.orders'::regclass) AS uoc_luong;
-- Giải thích: Màn hình "khoảng N kết quả" không cần số chính xác.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Subquery tương quan trong SELECT: tổng tiền mỗi khách. Viết lại bằng JOIN + GROUP BY và so sánh.
EXPLAIN ANALYZE SELECT c.c_custkey, (SELECT sum(o_totalprice) FROM lab.orders o WHERE o.o_custkey = c.c_custkey) FROM lab.customer c WHERE c.c_custkey <= 5000;
EXPLAIN ANALYZE SELECT c.c_custkey, sum(o.o_totalprice) FROM lab.customer c LEFT JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey <= 5000 GROUP BY c.c_custkey;

-- Bài 3.2
-- Top N mỗi nhóm: 3 đơn lớn nhất mỗi khách (khách <= 100) bằng window và bằng LATERAL.
EXPLAIN ANALYZE SELECT * FROM (SELECT o_custkey, o_orderkey, o_totalprice, row_number() OVER (PARTITION BY o_custkey ORDER BY o_totalprice DESC) rn FROM lab.orders WHERE o_custkey <= 100) t WHERE rn <= 3;
CREATE INDEX idx_o_cust_price ON lab.orders (o_custkey, o_totalprice DESC);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT c.c_custkey, o.* FROM lab.customer c CROSS JOIN LATERAL (SELECT o_orderkey, o_totalprice FROM lab.orders o WHERE o.o_custkey = c.c_custkey ORDER BY o_totalprice DESC LIMIT 3) o WHERE c.c_custkey <= 100;

-- Bài 3.3
-- Join nhiều bảng: thứ tự join có quan trọng không? Thử join_collapse_limit = 1 với thứ tự viết khác nhau.
SET join_collapse_limit = 1;
EXPLAIN ANALYZE SELECT count(*) FROM lab.lineitem l JOIN lab.orders o ON o.o_orderkey = l.l_orderkey JOIN lab.customer c ON c.c_custkey = o.o_custkey WHERE c.c_custkey = 100;
RESET join_collapse_limit;
-- Giải thích: Planner thường tự sắp xếp lại; chỉ ép thứ tự khi thật sự cần.

-- Bài 3.4
-- Sort lớn: thêm LIMIT hoặc index khớp ORDER BY. Đo trước/sau cho ORDER BY o_totalprice DESC LIMIT 20.
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_totalprice DESC LIMIT 20;
CREATE INDEX idx_o_price ON lab.orders (o_totalprice DESC);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_totalprice DESC LIMIT 20;

-- Bài 3.5
-- Thống kê lệch: ANALYZE rồi so sánh rows ước lượng của WHERE o_orderstatus = 'P'.
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderstatus = 'P';
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderstatus = 'P';

-- Bài 3.6
-- Cập nhật hàng loạt: chia lô 10000 dòng thay vì một UPDATE khổng lồ (viết mẫu lô).
WITH lo AS (SELECT o_orderkey FROM lab.orders WHERE o_comment NOT LIKE '[x]%' ORDER BY o_orderkey LIMIT 10000 FOR UPDATE SKIP LOCKED)
UPDATE lab.orders o SET o_comment = '[x]' || o_comment FROM lo WHERE o.o_orderkey = lo.o_orderkey;
-- Giải thích: Chạy lặp tới khi 0 dòng; giữ transaction ngắn, giảm khóa và WAL dồn cục.

-- Bài 3.7
-- Xóa hàng loạt tương tự: xóa theo lô các đơn cũ hơn 1992-03-01 (xem số dòng ảnh hưởng).
WITH lo AS (SELECT o_orderkey FROM lab.orders WHERE o_orderdate < DATE '1992-03-01' LIMIT 5000) DELETE FROM lab.orders o USING lo WHERE o.o_orderkey = lo.o_orderkey;

-- Bài 3.8
-- Dùng EXISTS/anti-join thay NOT IN cho khách chưa mua hàng và đo.
EXPLAIN ANALYZE SELECT count(*) FROM lab.customer c WHERE NOT EXISTS (SELECT 1 FROM lab.orders o WHERE o.o_custkey = c.c_custkey);

-- Bài 3.9
-- Giảm kích thước dòng: tính trung bình byte của o_comment và đề xuất tách cột lớn.
SELECT avg(length(o_comment)) AS comment_byte, avg(pg_column_size(o.*)) AS dong_byte FROM lab.orders o;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Phát hiện câu truy vấn đáng tối ưu nhất: nếu có pg_stat_statements, sắp xếp theo total_exec_time; nếu không, nêu cách bật.
SELECT name, default_version FROM pg_available_extensions WHERE name = 'pg_stat_statements';
-- Giải thích: Bật shared_preload_libraries = pg_stat_statements rồi CREATE EXTENSION; trên RDS dùng parameter group.

-- Bài 4.2
-- Materialized view cho báo cáo nặng: doanh thu theo tháng, REFRESH CONCURRENTLY cần index unique.
CREATE MATERIALIZED VIEW lab.mv_dt_thang AS SELECT date_trunc('month', o_orderdate) AS thang, sum(o_totalprice) AS dt FROM lab.orders GROUP BY 1;
CREATE UNIQUE INDEX ON lab.mv_dt_thang (thang);
REFRESH MATERIALIZED VIEW CONCURRENTLY lab.mv_dt_thang;
SELECT * FROM lab.mv_dt_thang ORDER BY 1 LIMIT 5;
-- Giải thích: Đánh đổi: dữ liệu chậm hơn nhưng đọc cực nhanh.

-- Bài 4.3
-- Bảng tổng hợp tăng dần (summary table) cập nhật bằng UPSERT thay vì tính lại: mô tả bằng ví dụ.
CREATE TABLE lab.dt_ngay (ngay date PRIMARY KEY, dt numeric NOT NULL);
INSERT INTO lab.dt_ngay SELECT o_orderdate, sum(o_totalprice) FROM lab.orders GROUP BY 1;
INSERT INTO lab.dt_ngay VALUES (DATE '1995-01-01', 100) ON CONFLICT (ngay) DO UPDATE SET dt = lab.dt_ngay.dt + EXCLUDED.dt;

-- Bài 4.4
-- Pagination keyset thay OFFSET đã học: đo OFFSET 300000 so với keyset (nhắc lại và so sánh số).
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderkey LIMIT 20 OFFSET 300000;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderkey > 1200000 ORDER BY o_orderkey LIMIT 20;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: thêm index luôn làm truy vấn nhanh hơn? Thử index trên cột ít chọn lọc và đo.
CREATE INDEX idx_o_prio ON lab.orders (o_orderpriority);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderpriority = '1-URGENT';
-- Giải thích: Thường vẫn Seq Scan; index chỉ tốn chỗ.

-- Bài 5.2
-- Dự đoán: tối ưu sớm. Truy vấn chạy 2 ms và gọi 10 lần/ngày có đáng tối ưu không? Tính tổng thời gian.
SELECT 2 * 10 AS ms_moi_ngay;
-- Giải thích: Ưu tiên theo tổng thời gian = tần suất x thời gian mỗi lần.

-- Bài 5.3
-- Dự đoán: kết quả khác nhau giữa lần chạy đầu và các lần sau (cache nóng/lạnh). Chạy cùng truy vấn 3 lần và so Buffers.
EXPLAIN (ANALYZE, BUFFERS) SELECT sum(o_totalprice) FROM lab.orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT sum(o_totalprice) FROM lab.orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT sum(o_totalprice) FROM lab.orders;
-- Giải thích: Luôn đo nhiều lần, so cả lần lạnh và nóng.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SELECT o_custkey, o_orderkey, count(*) FROM lab.orders GROUP BY o_custkey (thiếu cột trong GROUP BY).
SELECT o_custkey, count(*) FROM lab.orders GROUP BY o_custkey LIMIT 10;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo tối ưu: chọn 3 truy vấn chậm nhất của bạn, mỗi truy vấn ghi: thời gian trước, nguyên nhân, thay đổi, thời gian sau. Dựng bảng kết quả bằng VALUES (điền số đo thật của bạn).
SELECT * FROM (VALUES ('Top khách 1996', NULL::numeric, NULL::numeric, 'index INCLUDE'), ('Top 3 đơn mỗi khách', NULL, NULL, 'LATERAL + index ghép'), ('Khách chưa mua', NULL, NULL, 'NOT EXISTS')) t(truy_van, truoc_ms, sau_ms, thay_doi);
-- Giải thích: Điền số liệu đo thật vào cột truoc_ms, sau_ms.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Tối ưu truy vấn: viết lại, giảm cột, kiểm tra index, đo trước/sau" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Đo lại cùng kịch bản trước/sau.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • EXISTS dừng ở dòng khớp đầu tiên; tránh khử trùng lặp.
--   • Màn hình "khoảng N kết quả" không cần số chính xác.
--   • Planner thường tự sắp xếp lại; chỉ ép thứ tự khi thật sự cần.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
