-- =====================================================================
-- LAB NGÀY 011 + 012 + 013 — ĐỌC PLAN, THUẬT TOÁN JOIN, TỐI ƯU TRUY VẤN THỰC TẾ (TUẦN 2–3)
--
-- Ngày 011  Đọc EXPLAIN ANALYZE sâu   Học: loops, ước lượng so với thực tế, sort/hash tràn ra đĩa, EXPLAIN
--                                      ANALYZE với INSERT/UPDATE, thống kê cột tương quan.
--                                      Đầu ra: quy trình 5 bước đọc một plan lạ.
-- Ngày 012  Thuật toán JOIN            Học: Nested Loop, Hash Join, Merge Join; vì sao khóa ngoại cần index.
--                                      Đầu ra: bảng "khi nào planner chọn thuật toán nào".
-- Ngày 013  Tối ưu truy vấn thực tế    Học: phân trang OFFSET và keyset, EXISTS/IN/NOT IN, N+1, covering index,
--                                      "phòng khám truy vấn chậm".
--                                      Đầu ra: checklist chẩn đoán truy vấn chậm.
--
-- Chạy trên PostgreSQL, database "tpch" (cần bảng orders 1.500.000 dòng và bảng customer).
-- KHÔNG chạy trên DuckDB.
-- Đáp án: nút “Đáp án” của bài lab này (làm xong rồi mới mở).
--
-- CÁCH LÀM (giống Ngày 008–010)
--   1. Mở SQL Editor gắn vào PostgreSQL, database tpch. Chạy từng câu bằng Ctrl+Enter.
--      Khối DO $$ ... $$ và các cụm BEGIN ... ROLLBACK: bôi đen cả khối rồi chạy, hoặc dùng Alt+X (chạy cả script).
--   2. Bảng phụ nằm trong schema lab11 (Ngày 011), lab12 (Ngày 012), lab13 (Ngày 013). Index của lab tên idx_lab11_...,
--      idx_lab12_..., idx_lab13_... Phần 0 của mỗi ngày dọn sạch nên chạy lại bao nhiêu lần cũng được.
--   3. Mỗi câu EXPLAIN: chạy 2 LẦN, lấy lần 2 (lần 1 đọc từ đĩa, lần 2 đã nằm trong RAM).
--   4. Chỗ ghi  -- DỰ ĐOÁN → viết dự đoán TRƯỚC khi chạy.  Chỗ ghi  -- TODO → tự viết.
--   5. Số ms phụ thuộc máy bạn; thứ cần học là HÌNH DẠNG plan (tên node) và so sánh trước/sau.
--
-- Thời lượng gợi ý: Ngày 011 ~2h | Ngày 012 ~2h | Ngày 013 ~2,5h
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — DỌN VÀ THIẾT LẬP (chạy 1 lần ở đầu mỗi buổi làm)
-- =====================================================================
-- Xóa mọi index "tự thêm" (tên bắt đầu bằng idx_) trên orders và customer, giữ nguyên khóa chính.
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT schemaname, indexname FROM pg_indexes
           WHERE schemaname = 'public' AND tablename IN ('orders', 'customer') AND indexname LIKE 'idx\_%'
  LOOP
    EXECUTE format('DROP INDEX %I.%I', r.schemaname, r.indexname);
  END LOOP;
END $$;

DROP SCHEMA IF EXISTS lab11 CASCADE;
DROP SCHEMA IF EXISTS lab12 CASCADE;
DROP SCHEMA IF EXISTS lab13 CASCADE;
CREATE SCHEMA lab11;
CREATE SCHEMA lab12;
CREATE SCHEMA lab13;

SET max_parallel_workers_per_gather = 0;   -- tắt chạy song song để plan dễ đọc (11.6 sẽ bật lại để xem)
SET jit = off;

SELECT count(*) AS orders_rows   FROM public.orders;     -- phải ra 1500000
SELECT count(*) AS customer_rows FROM public.customer;   -- TPC-H thật: 150000
SELECT indexname FROM pg_indexes WHERE tablename IN ('orders', 'customer') ORDER BY 1;   -- chỉ còn pk_orders, pk_customer
ANALYZE public.orders;
ANALYZE public.customer;


-- =====================================================================
-- NGÀY 011 — ĐỌC EXPLAIN ANALYZE SÂU
-- =====================================================================
-- ---------------------------------------------------------------------


-- ---------------------------------------------------------------------
-- 11.1  Ước lượng so với thực tế (khi thống kê tốt)
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM public.orders WHERE o_orderdate >= '1995-03-01' AND o_orderdate < '1995-04-01';
-- Trả lời: rows= ước lượng là bao nhiêu, rows= thật là bao nhiêu, lệch bao nhiêu phần trăm?
--          "Rows Removed by Filter" cho biết điều gì? Node này tốn bao nhiêu trang (Buffers)?


-- ---------------------------------------------------------------------
-- 11.2  Đọc loops
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab11_orders_custkey ON public.orders (o_custkey);
ANALYZE public.orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT c.c_name, o.o_orderkey, o.o_totalprice
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
WHERE c.c_custkey BETWEEN 100 AND 109;
-- Trả lời: (a) node nào có loops lớn hơn 1? loops bằng bao nhiêu và vì sao bằng số đó?
--          (b) ở node đó, rows= trong actual là trung bình mỗi lần. Tổng số dòng thật nó trả ra là bao nhiêu?
--          (c) Buffers của node đó cho biết chi phí cộng dồn qua mọi lần lặp hay chỉ một lần?


-- ---------------------------------------------------------------------
-- 11.3  Sort tràn ra đĩa và work_mem
-- ---------------------------------------------------------------------
SHOW work_mem;     -- mặc định 4MB

SET work_mem = '64kB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_orderkey, o_totalprice FROM public.orders ORDER BY o_totalprice DESC;
-- Trả lời: Sort Method là gì? Disk: bao nhiêu kB? Dòng Buffers có temp read/written không?

SET work_mem = '256MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_orderkey, o_totalprice FROM public.orders ORDER BY o_totalprice DESC;
-- Trả lời: Sort Method bây giờ là gì? Thời gian của node Sort giảm bao nhiêu?

SET work_mem = '64kB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_orderkey, o_totalprice FROM public.orders ORDER BY o_totalprice DESC LIMIT 10;
-- Trả lời: với LIMIT 10 thì Sort Method là gì, dùng bao nhiêu bộ nhớ, vì sao dù work_mem chỉ 64kB vẫn không tràn?
RESET work_mem;


-- ---------------------------------------------------------------------
-- 11.4  EXPLAIN ANALYZE với câu lệnh ghi dữ liệu
-- ---------------------------------------------------------------------
CREATE TABLE lab11.orders_copy AS SELECT * FROM public.orders WHERE o_orderkey <= 200000;
ANALYZE lab11.orders_copy;
SELECT count(*) AS truoc FROM lab11.orders_copy WHERE o_orderstatus = 'X';     -- 0

-- Chạy CẢ KHỐI 5 câu dưới đây cùng một lần (Alt+X):
BEGIN;
EXPLAIN (ANALYZE, BUFFERS) UPDATE lab11.orders_copy SET o_orderstatus = 'X' WHERE o_custkey < 1000;
SELECT count(*) AS trong_giao_dich FROM lab11.orders_copy WHERE o_orderstatus = 'X';
ROLLBACK;
SELECT count(*) AS sau_rollback FROM lab11.orders_copy WHERE o_orderstatus = 'X';
-- Trả lời: (a) trong_giao_dich và sau_rollback bằng bao nhiêu? (b) nếu quên BEGIN/ROLLBACK thì chuyện gì xảy ra?
--          (c) plan của UPDATE có node gốc tên gì (không phải Seq Scan)?


-- ---------------------------------------------------------------------
-- 11.5  Planner đoán sai vì hai cột tương quan, và cách sửa
-- ---------------------------------------------------------------------
-- Địa chỉ giả: mã bưu chính (zip) luôn quyết định thành phố (city): hai cột này TƯƠNG QUAN HOÀN TOÀN.
CREATE TABLE lab11.addr AS
SELECT i AS id, (i % 100) AS city, (i % 100) AS zip, md5(i::text) AS note
FROM generate_series(1, 1000000) AS i;
ANALYZE lab11.addr;

EXPLAIN (ANALYZE)
SELECT * FROM lab11.addr WHERE city = 7 AND zip = 7;
-- Trả lời: rows= ước lượng bao nhiêu, thật bao nhiêu, lệch bao nhiêu lần? Vì sao planner đoán như vậy?
--          (gợi ý: mỗi giá trị city chiếm 1%, mỗi giá trị zip chiếm 1%; planner nhân hai xác suất lại với nhau.)

-- Cách sửa: báo cho PostgreSQL biết hai cột phụ thuộc nhau.
-- TODO: tạo thống kê mở rộng kiểu dependencies cho (city, zip) trên lab11.addr, rồi ANALYZE, rồi chạy lại EXPLAIN ở trên.
-- Trả lời: ước lượng bây giờ là bao nhiêu? Khi nào kiểu lệch này gây hại thật (gợi ý: chọn thuật toán join sai)?


-- ---------------------------------------------------------------------
-- 11.6  Chạy song song (Gather)
-- ---------------------------------------------------------------------
RESET max_parallel_workers_per_gather;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*), sum(o_totalprice) FROM public.orders WHERE o_totalprice > 400000;
SET max_parallel_workers_per_gather = 0;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*), sum(o_totalprice) FROM public.orders WHERE o_totalprice > 400000;
-- Trả lời: lần 1 có node Gather không, Workers Launched bằng mấy? Lần 2 khác gì? Thời gian khác nhau thế nào?


-- ---------------------------------------------------------------------
-- 11.7  Thử thách: đọc một plan lạ (plan dưới đây là VÍ DỤ do người ra bài viết, không chạy được)
-- ---------------------------------------------------------------------
--   Nested Loop  (cost=0.00..250000.00 rows=1000 width=40) (actual time=0.05..110500.12 rows=15000 loops=1)
--     ->  Seq Scan on customer c  (cost=0.00..4000.00 rows=1000 width=30) (actual time=0.02..20.10 rows=1000 loops=1)
--           Filter: (c_acctbal > 9900)
--           Rows Removed by Filter: 149000
--     ->  Seq Scan on orders o  (cost=0.00..37000.00 rows=15 width=100) (actual time=3.5..110.2 rows=15 loops=1000)
--           Filter: (o_custkey = c.c_custkey)
--           Rows Removed by Filter: 1499985
-- Trả lời: (a) node nào tốn thời gian nhất, tính ra bao nhiêu giây? (b) Vì sao? (c) Sửa bằng cách nào?
--          (d) Sau khi sửa, kỳ vọng thấy node nào thay cho Seq Scan on orders?


-- ---------------------------------------------------------------------
-- ĐẦU RA NGÀY 011: viết "quy trình 5 bước đọc plan lạ" bằng lời của bạn (5–7 dòng), mỗi bước kèm 1 ví dụ bạn VỪA ĐO.
-- ---------------------------------------------------------------------
-- Bước 1 (đọc từ đâu):         ...
-- Bước 2 (nhân loops):          ...
-- Bước 3 (so ước lượng/thật):   ...
-- Bước 4 (dấu hiệu lãng phí):   ...
-- Bước 5 (chọn cách sửa):       ...
