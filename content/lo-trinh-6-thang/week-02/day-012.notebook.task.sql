-- =====================================================================
-- NGÀY 012 — THUẬT TOÁN JOIN
-- =====================================================================
-- ---------------------------------------------------------------------

-- 12.0 Chuẩn bị (Phần 0 đã xóa index cũ; nếu bạn chạy riêng ngày này thì chạy lại Phần 0 trước)
SET max_parallel_workers_per_gather = 0;
SET jit = off;
DROP INDEX IF EXISTS public.idx_lab11_orders_custkey;
ANALYZE public.orders;


-- ---------------------------------------------------------------------
-- 12.1  Hash Join: nối hai bảng lớn
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.c_nationkey, count(*) AS so_don
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
GROUP BY c.c_nationkey;
-- DỰ ĐOÁN trước khi chạy: thuật toán join nào? bảng nào nằm trong node Hash (build) và bảng nào được quét để dò (probe)?
-- Trả lời: (a) tên node join và node ở dưới Hash. (b) Hash cho biết Buckets / Batches / Memory Usage bao nhiêu?
--          (c) vì sao không có index mà truy vấn vẫn chạy được trong thời gian chấp nhận?


-- ---------------------------------------------------------------------
-- 12.2  Khóa ngoại chưa có index: nối ít khách nhưng vẫn đọc cả orders
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.c_name, o.o_orderkey, o.o_totalprice
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
WHERE c.c_custkey BETWEEN 100 AND 109;
-- DỰ ĐOÁN: chỉ có 10 khách. Thuật toán join và cách đọc orders là gì? Có đọc cả bảng orders không?
-- Trả lời: ghi thuật toán, node đọc orders, Buffers, Execution Time.

CREATE INDEX idx_lab12_orders_custkey ON public.orders (o_custkey);
ANALYZE public.orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT c.c_name, o.o_orderkey, o.o_totalprice
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
WHERE c.c_custkey BETWEEN 100 AND 109;
-- Trả lời: thuật toán đổi thành gì, loops bằng bao nhiêu, Buffers và thời gian đổi thế nào? Ghi cả hai vào bảng so sánh:
--   chưa có index: thuật toán ..., Buffers ..., ... ms   |   có index: thuật toán ..., Buffers ..., ... ms


-- ---------------------------------------------------------------------
-- 12.3  Cùng một truy vấn, ép từng thuật toán để so sánh (chỉ để học, không dùng trong code thật)
-- ---------------------------------------------------------------------
-- Truy vấn T: nối 20.000 khách đầu tiên (khoảng 13% khách) với đơn hàng của họ.
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*), sum(o.o_totalprice)
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
WHERE c.c_custkey <= 20000;
-- Trả lời: planner chọn thuật toán gì mặc định? Thời gian?

SET enable_hashjoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*), sum(o.o_totalprice)
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
WHERE c.c_custkey <= 20000;
-- Trả lời: giờ thuật toán gì? so với mặc định nhanh hay chậm hơn bao nhiêu?
RESET enable_hashjoin;

SET enable_hashjoin = off;
SET enable_mergejoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*), sum(o.o_totalprice)
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
WHERE c.c_custkey <= 20000;
-- Trả lời: chỉ còn Nested Loop. Chậm hơn bao nhiêu lần? Vòng trong có loops bằng bao nhiêu?
RESET enable_hashjoin;
RESET enable_mergejoin;


-- ---------------------------------------------------------------------
-- 12.4  Merge Join: hai bên đã có thứ tự sẵn
-- ---------------------------------------------------------------------
-- Bảng ghi chú đơn hàng: 1 dòng cho mỗi đơn, khóa chính theo mã đơn (đã có thứ tự).
CREATE TABLE lab12.order_notes AS
SELECT o_orderkey AS order_id, o_orderpriority AS uu_tien, md5(o_orderkey::text) AS ghi_chu FROM public.orders;
ALTER TABLE lab12.order_notes ADD CONSTRAINT pk_order_notes PRIMARY KEY (order_id);
VACUUM (ANALYZE) lab12.order_notes;     -- VACUUM để Index Only Scan không phải vào bảng (Heap Fetches = 0)

EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.orders o JOIN lab12.order_notes n ON n.order_id = o.o_orderkey;
-- DỰ ĐOÁN: hai bên đều 1,5 triệu dòng, cả hai có index trên cột join (khóa chính). Thuật toán nào? Có node Sort không?
-- Trả lời: ghi thuật toán mặc định và thời gian.

SET enable_hashjoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.orders o JOIN lab12.order_notes n ON n.order_id = o.o_orderkey;
RESET enable_hashjoin;

SET enable_mergejoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.orders o JOIN lab12.order_notes n ON n.order_id = o.o_orderkey;
RESET enable_mergejoin;
-- Trả lời: (a) có Merge Join không, hai node con là gì, có Sort không? (b) thời gian so với Hash Join (lần ép tắt Merge), Hash Join có Batches > 1 không?
--          (c) nếu nối theo cột KHÔNG có index (ví dụ n.uu_tien = o.o_orderpriority, chỉ 5 giá trị) thì vì sao Merge Join cần Sort?


-- ---------------------------------------------------------------------
-- 12.5  Hash Join tràn ra đĩa (Batches > 1)
-- ---------------------------------------------------------------------
-- Lần 1: work_mem mặc định
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.c_nationkey, count(*) AS so_don
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
GROUP BY c.c_nationkey;

-- Lần 2: work_mem rất nhỏ
SET work_mem = '64kB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.c_nationkey, count(*) AS so_don
FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey
GROUP BY c.c_nationkey;
RESET work_mem;
-- Trả lời: dòng Hash cho biết Batches bằng bao nhiêu ở mỗi lần? Buffers có temp read/written không? Thời gian lần 2 so với lần 1?


-- ---------------------------------------------------------------------
-- 12.6  Tự kiểm tra
-- ---------------------------------------------------------------------
-- Q1. Nested Loop đáng sợ nhất khi nào? (hai điều kiện cùng xảy ra)
-- Q2. Hash Join không dùng được cho điều kiện join nào? Vì sao?
-- Q3. Bảng nào được chọn làm build side (node Hash) và vì sao quan trọng?
-- Q4. Vì sao FOREIGN KEY không đảm bảo join nhanh, và bạn cần làm gì thêm?
-- Q5. Điền bảng:  Thuật toán | Khi nào planner chọn | Cần index? | Điểm yếu


-- ---------------------------------------------------------------------
-- ĐẦU RA NGÀY 012: "bảng chọn thuật toán join" của riêng bạn (3 dòng) + 1 ví dụ bạn VỪA ĐO cho mỗi dòng.
-- ---------------------------------------------------------------------
-- Nested Loop:  ...
-- Hash Join:    ...
-- Merge Join:   ...
