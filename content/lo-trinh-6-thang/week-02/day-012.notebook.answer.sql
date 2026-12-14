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
-- ĐÁP ÁN: (a) Hash Join; node Hash dựng từ customer (bảng nhỏ hơn, 150.000 dòng), orders (1,5 triệu dòng) được Seq Scan
--   và dò từng dòng vào bảng băm. Phía trên có HashAggregate (hoặc Sort + GroupAggregate) để GROUP BY c_nationkey.
--   (b) Batches: 1 (vừa RAM), Buckets vài trăm nghìn, Memory Usage khoảng vài MB đến ~10 MB.
--   (c) Hash Join không cần index: mỗi bảng chỉ đọc đúng một lần (150.000 + 1.500.000 dòng) nên chi phí tuyến tính.
--   Đó là thuật toán đúng khi nối nhiều dòng với nhiều dòng.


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
-- ĐÁP ÁN: chưa có index trên o_custkey: Hash Join (hash 10 khách) + Seq Scan on orders → đọc CẢ BẢNG ~25.000 trang,
--   khoảng 100–180 ms, Buffers ≈ 28.000.
--   Có index: Nested Loop, vòng ngoài Index Scan trên customer (rows=10), vòng trong Index Scan hoặc Bitmap Heap Scan
--   trên orders using idx_lab12_orders_custkey (loops=10). Buffers còn khoảng 130 trang, thời gian khoảng 0,15–0,35 ms
--   → nhanh hơn ~500–1000 lần. Bài học: khóa ngoại KHÔNG tự có index; thiếu nó thì "nối ít khách" vẫn đọc cả bảng lớn.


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
-- ĐÁP ÁN (sandbox, máy bạn có thể lệch nhẹ nhưng THỨ TỰ nhanh/chậm giữ nguyên):
--   Mặc định: Hash Join (băm 20.000 khách, Seq Scan orders) ≈ 280 ms, Buffers ≈ 28.000.
--   Tắt Hash Join: planner chuyển sang Nested Loop, vòng trong loops=20000 (mỗi khách một lần tra index o_custkey) ≈ 330–390 ms,
--   chậm hơn khoảng 1,2–1,4 lần, và Buffers vọt lên ≈ 260.000 (gấp ~9 lần) vì mỗi lần tra phải đọc lại trang index và trang bảng.
--   Tắt cả Hash lẫn Merge: vẫn Nested Loop, cùng bậc thời gian.
--   Ý nghĩa: với 20.000 khách thì tra index 20.000 lần (đọc ngẫu nhiên) đắt hơn đọc tuần tự hai bảng rồi băm một lần. Ở 12.2
--   (10 khách) thì ngược lại. Điểm giao nhau phụ thuộc máy; cứ để planner chọn, miễn thống kê chính xác.
--   Nested Loop chỉ thắng khi vòng ngoài RẤT ít dòng (như 10 khách ở 12.2). Điểm giao nhau phụ thuộc máy, cứ để planner chọn.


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
-- ĐÁP ÁN: planner chọn MERGE JOIN ngay từ mặc định (và khi tắt Hash Join vẫn là Merge Join): hai node con đều là Index Only Scan
--   trên khóa chính (pk_orders và pk_order_notes), KHÔNG có Sort vì index đã cho dòng theo thứ tự order_id. Hai "ngón tay" chạy song
--   song một lượt qua hai index nên mỗi bên đọc một lần. Thời gian ≈ 460–470 ms. Khi ép tắt Merge Join (Hash Join thay thế) thời gian
--   ≈ 790 ms, chậm hơn ~1,7 lần, và Hash có Batches: 16 kèm temp read/written vì phải băm 1,5 triệu dòng (không vừa work_mem 4 MB). (c) Cột không có index thì dòng không có thứ tự sẵn: phải Sort cả hai bên (1,5 triệu
--   dòng, tốn RAM/đĩa) rồi mới merge → thường đắt hơn Hash Join, nên planner ít chọn. Merge Join thắng khi đã có thứ tự sẵn hoặc truy vấn
--   cần ORDER BY theo cột join (Sort được dùng chung).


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
-- ĐÁP ÁN: lần 1: Hash có Batches: 1 (khoảng 8 MB), không có temp. Lần 2: Batches lớn (ví dụ 128; dòng "originally 64" cho biết
--   planner phải chia thêm giữa chừng), Memory Usage chỉ vài trăm kB, và Buffers có "temp read=... written=..." (vài nghìn trang).
--   Thời gian lần 2 chậm hơn lần 1 khoảng 20–30% (ví dụ 398 ms so với 492 ms); với bảng băm lớn hơn thì chênh nhiều hơn. Planner chia bảng băm thành nhiều lô; lô nào chưa
--   dùng thì ghi tạm ra đĩa rồi đọc lại. Lưu ý: với work_mem nhỏ planner có thể đổi cả kế hoạch (ví dụ dùng Index Only Scan thay Seq Scan). Khi thấy Batches > 1
--   ở production: xem lại ước lượng số dòng, hoặc tăng work_mem CỤC BỘ cho truy vấn đó.


-- ---------------------------------------------------------------------
-- 12.6  Tự kiểm tra
-- ---------------------------------------------------------------------
-- Q1. Nested Loop đáng sợ nhất khi nào? (hai điều kiện cùng xảy ra)
-- Q2. Hash Join không dùng được cho điều kiện join nào? Vì sao?
-- Q3. Bảng nào được chọn làm build side (node Hash) và vì sao quan trọng?
-- Q4. Vì sao FOREIGN KEY không đảm bảo join nhanh, và bạn cần làm gì thêm?
-- Q5. Điền bảng:  Thuật toán | Khi nào planner chọn | Cần index? | Điểm yếu
-- Q1. Vòng ngoài trả NHIỀU dòng VÀ vòng trong KHÔNG có index (mỗi lần lặp đọc cả bảng): tổng công việc = số dòng ngoài x kích
--     thước bảng trong. Cũng tệ khi planner đoán sai vòng ngoài chỉ vài dòng (11.5).
-- Q2. Không dùng được cho điều kiện không phải bằng (<, >, BETWEEN, LIKE). Bảng băm chỉ tra được giá trị chính xác, không tra
--     được khoảng. Những trường hợp đó phải Nested Loop hoặc Merge Join (Merge cũng chỉ hợp với phép so sánh có thứ tự).
-- Q3. Bảng nhỏ hơn (sau khi lọc) được băm vào RAM. Chọn sai (bảng lớn làm build) thì bảng băm to, tràn work_mem, Batches > 1.
--     Ước lượng số dòng sai (Ngày 011) có thể khiến planner băm nhầm bảng lớn.
-- Q4. FOREIGN KEY chỉ đảm bảo tính đúng đắn dữ liệu (không cho giá trị mồ côi), không tự tạo index cho cột con. Bạn cần tự
--     CREATE INDEX trên cột con (như o_custkey) nếu hay join hoặc lọc theo nó. Cũng giúp khi xóa/sửa cha: PostgreSQL phải
--     kiểm tra bảng con còn tham chiếu không, thiếu index thì mỗi lần xóa cha quét cả bảng con.
-- Q5.  Nested Loop | vòng ngoài ít dòng, vòng trong có index | cần index cột join bảng trong | chậm khi nhiều dòng ngoài hoặc thiếu index
--      Hash Join   | nối nhiều dòng với nhiều dòng, điều kiện =  | không cần                    | tốn RAM (work_mem), tràn thì Batches > 1; chỉ phép =
--      Merge Join  | hai bên đã có thứ tự sẵn hoặc cần ORDER BY | index cột join giúp bỏ Sort   | nếu phải Sort thì đắt; thường chỉ hợp tập rất lớn


-- ---------------------------------------------------------------------
-- ĐẦU RA NGÀY 012: "bảng chọn thuật toán join" của riêng bạn (3 dòng) + 1 ví dụ bạn VỪA ĐO cho mỗi dòng.
-- ---------------------------------------------------------------------
-- Nested Loop:  ...
-- Hash Join:    ...
-- Merge Join:   ...
-- ĐÁP ÁN MẪU:
--   Nested Loop: ít dòng ngoài + có index trong. Ví dụ 12.2 sau khi tạo index: 10 khách, loops=10, nhanh hơn ~500 lần.
--   Hash Join:   nhiều dòng với nhiều dòng, không cần index. Ví dụ 12.1: đọc mỗi bảng một lần, Batches: 1.
--   Merge Join:  hai bên có thứ tự sẵn. Ví dụ 12.4 khi tắt Hash Join: hai Index Scan trên khóa chính, không Sort.
