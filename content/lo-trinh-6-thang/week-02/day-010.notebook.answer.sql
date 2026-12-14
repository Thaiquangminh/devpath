-- =====================================================================
-- NGÀY 010 — SELECTIVITY VÀ CÁC KIỂU SCAN
-- =====================================================================
DROP INDEX IF EXISTS public.idx_lab8_orders_custkey, public.idx_lab8_orders_clerk,
      public.idx_lab8_orders_lower_clerk, public.idx_lab8_orders_date, public.idx_lab8_orders_cust_date,
      public.idx_lab8_orders_date_cust, public.idx_lab8_orders_status, public.idx_lab8_orders_cust_price,
      public.idx_lab8_orders_clerk_pattern, public.idx_lab8_orders_clerk_date, public.idx_lab8_orders_date_clerk;
DROP INDEX IF EXISTS lab8.idx_lab8_posts_status, lab8.idx_lab8_posts_user_time;
CREATE INDEX idx_lab8_orders_date ON public.orders (o_orderdate);
ANALYZE public.orders;

-- ---------------------------------------------------------------------
-- 10.1  Thang selectivity
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderkey = 3300;                                                    -- L0
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate = DATE '1995-03-15';                                     -- L1
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01'; -- L2
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01'; -- L3
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01' AND o_orderdate < DATE '1996-07-01'; -- L4
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01';                                   -- L5
-- ĐÁP ÁN (số liệu mẫu):
--   Câu | số dòng   | % bảng  | node                                   | thời gian
--   L0  |         1 | 0,00007 | Index Scan using pk_orders             | ≈ 0,04 ms
--   L1  |       ~630 | 0,04%   | Bitmap Index Scan + Bitmap Heap Scan   | ≈ 3–4 ms
--   L2  |    ~19.000 | 1,3%    | Bitmap Index Scan + Bitmap Heap Scan   | ≈ 55 ms
--   L3  |   ~227.000 | 15%     | Bitmap Heap Scan (sát hòa vốn với Seq) | ≈ 140–260 ms   ← CÓ THỂ ra Seq Scan trên máy bạn
--   L4  | ~1.020.000 | 68%     | Seq Scan                               | ≈ 210 ms
--   L5  |  1.500.000 | 100%    | Seq Scan                               | ≈ 200 ms
--   Planner chuyển từ index sang đọc cả bảng quanh mức 15–60% số dòng. Ranh giới chính xác phụ thuộc máy và dữ liệu.
--   Vì sao Index Scan "từng dòng" không còn hợp: dữ liệu orders KHÔNG sắp xếp theo ngày (correlation ≈ 0, xem 10.5), nên
--   19.000 dòng của 1 tháng nằm rải khắp ~10.000 trong ~28.000 trang. Index Scan thuần túy nhảy tới từng dòng, có thể
--   đọc lại cùng một trang nhiều lần theo thứ tự ngẫu nhiên → đắt. Bitmap Heap Scan gom hết vị trí từ index trước, SẮP XẾP
--   theo số trang rồi đọc mỗi trang đúng 1 lần theo thứ tự → rẻ hơn nhiều ở mức vài nghìn–vài trăm nghìn dòng.
--   Khi phải đọc gần hết bảng, đọc tuần tự (Seq Scan) vừa rẻ hơn vừa không tốn chi phí duyệt index.
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms) VALUES
 (10, 'L0 khóa chính 1 dòng',  'Index Scan',        1,       0.04),
 (10, 'L1 1 ngày',             'Bitmap Heap Scan',  634,     4.3),
 (10, 'L2 1 tháng',            'Bitmap Heap Scan',  19145,   55),
 (10, 'L3 1 năm',              'Bitmap Heap Scan',  226986,  158),
 (10, 'L4 4,5 năm',            'Seq Scan',          1023332, 212),
 (10, 'L5 toàn bộ',            'Seq Scan',          1500000, 207);

-- ---------------------------------------------------------------------
-- 10.2  Ép dùng index
-- ---------------------------------------------------------------------
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01' AND o_orderdate < DATE '1996-07-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01';
RESET enable_seqscan;
-- ĐÁP ÁN: L4 ép index ≈ 260–290 ms (so với Seq Scan ≈ 210–240 ms); L5 ép index ≈ 300–360 ms (so với ≈ 200 ms).
--   Ép index CHẬM HƠN (khoảng 20–70%): Bitmap Index Scan phải duyệt ~1 triệu mục index rồi mới đọc bảng, cộng chi phí bitmap, trong khi
--   Seq Scan chỉ đọc thẳng. Planner quyết định đúng. Chênh lệch ở L4 nhỏ vì đó là vùng hòa vốn.
--   Kết luận: "enable_seqscan = off" chỉ là công cụ chẩn đoán ("nếu ép dùng index thì nhanh hơn không?"), không phải cách sửa.
--   Nếu ép mà NHANH hơn rõ rệt, nghĩa là planner ước lượng sai → kiểm tra thống kê (ANALYZE) hoặc cấu hình chi phí.

-- ---------------------------------------------------------------------
-- 10.3  Bảng nhỏ
-- ---------------------------------------------------------------------
CREATE TABLE lab8.orders_small AS SELECT * FROM public.orders WHERE o_orderkey <= 400;
ALTER TABLE lab8.orders_small ADD PRIMARY KEY (o_orderkey);
CREATE INDEX ON lab8.orders_small (o_orderdate);
ANALYZE lab8.orders_small;
SELECT COUNT(*) AS so_dong, pg_relation_size('lab8.orders_small') / 8192 AS so_trang FROM lab8.orders_small;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.orders_small WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.orders_small WHERE o_orderkey = 33;
-- ĐÁP ÁN: bảng ~100 dòng, chỉ 2 trang (16 KB). CẢ HAI câu đều là Seq Scan, kể cả câu 2 tìm theo khóa chính,
--   Execution Time ≈ 0,01–0,03 ms.
--   Vì sao: đọc hết 2 trang chỉ tốn 2 lần đọc. Đi qua index thì phải đọc ít nhất 1 trang index (gốc của cây) rồi 1 trang bảng
--   — không rẻ hơn, lại thêm chi phí duyệt cây. Với bảng bé xíu, planner đúng khi bỏ index.
--   So với L0 ở 10.1 (cũng tìm theo khóa chính, nhưng bảng 1,5 triệu dòng): ở đó Index Scan using pk_orders, vì đọc cả
--   28.000 trang để tìm 1 dòng thì quá phí.
--   Hệ quả thực tế: bảng danh mục nhỏ (loại sản phẩm, quốc gia...) có index cũng không sao, nhưng planner sẽ không dùng
--   — đừng "sửa" bằng cách ép dùng index. Và test index trên bảng nhỏ KHÔNG cho thấy hành vi thật trên bảng lớn.

-- ---------------------------------------------------------------------
-- 10.4  Cùng index, giá trị khác → plan khác
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_posts_status ON lab8.posts (status);
ANALYZE lab8.posts;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'published';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'draft';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'deleted';
-- ĐÁP ÁN (index idx_lab8_posts_status luôn ở đó, nhưng):
--   published (90%, ~450.000 dòng)  → Seq Scan        ≈ 110 ms
--   draft     (7%,  ~35.000 dòng)   → Bitmap Heap Scan ≈ 35 ms
--   hidden    (2,9%, ~14.600 dòng)  → Bitmap Heap Scan ≈ 11 ms
--   deleted   (0,1%, ~470 dòng)     → Index Scan       ≈ 0,5 ms
--   Vì sao: planner biết tỉ lệ từng giá trị (từ ANALYZE, xem 10.5) nên ước lượng được số dòng và chọn cách rẻ nhất cho
--   TỪNG giá trị. Cùng một câu SQL, đổi tham số là plan đổi. Điều này giải thích vì sao một truy vấn "bỗng chậm"
--   khi người dùng truyền giá trị phổ biến.
--   Hệ quả thiết kế: index thường trên cột ít giá trị chỉ có ích khi bạn hay tìm đúng giá trị HIẾM ('deleted', 'failed',
--   'pending'). Muốn gọn hơn: partial index  CREATE INDEX ... ON posts (created_at) WHERE status = 'deleted'.
--   Index trên cột boolean/trạng thái 50–50 gần như vô ích và vẫn tốn chi phí ghi.

-- ---------------------------------------------------------------------
-- 10.5  Thống kê của planner
-- ---------------------------------------------------------------------
SELECT tablename, attname, n_distinct, most_common_vals, most_common_freqs, correlation
FROM pg_stats
WHERE (schemaname = 'lab8'   AND tablename = 'posts'  AND attname IN ('status', 'user_id', 'created_at'))
   OR (schemaname = 'public' AND tablename = 'orders' AND attname IN ('o_custkey', 'o_orderdate', 'o_orderkey'));
EXPLAIN SELECT * FROM lab8.posts WHERE status = 'hidden';
EXPLAIN SELECT * FROM lab8.posts WHERE status = 'deleted';
-- ĐÁP ÁN:
--   • status: most_common_vals = {published, draft, hidden, deleted}, most_common_freqs ≈ {0.90, 0.07, 0.029, 0.001}.
--     Khớp với tỉ lệ thật (sai số nhỏ vì PostgreSQL chỉ lấy MẪU ~30.000 dòng khi ANALYZE, không đếm hết).
--   • n_distinct: o_orderkey = -1 (nghĩa là "mọi giá trị đều khác nhau", số âm = tỉ lệ so với số dòng); o_custkey ≈ 90.000–100.000
--     (PostgreSQL chỉ ƯỚC LƯỢNG từ mẫu nên không đúng từng con số); o_orderdate ≈ 2.400; status = 4. Số khác nhau càng lớn thì "= một giá trị" càng chọn lọc.
--   • correlation: o_orderkey ≈ 1 (hoặc rất gần 1: bảng được nạp theo thứ tự khóa) → Index Scan trên cột này đọc trang theo
--     thứ tự, rẻ. o_orderdate, o_custkey ≈ 0 (±0,01: rải ngẫu nhiên; số trên máy bạn có thể khác chút nhưng vẫn gần 0) → mỗi mục index nhảy một trang khác nhau, đắt —
--     đó là lý do Bitmap Heap Scan thắng Index Scan ở 10.1.
--   • EXPLAIN (không ANALYZE) cho rows= ước lượng: hidden ≈ 14.000–15.000, deleted ≈ 500–650 — khá sát thật (khoảng 14.500 và 500 dòng).
--     Ước lượng sát thì plan thường đúng; ước lượng lệch nhiều mới đáng lo (xem Ngày 011).

-- ---------------------------------------------------------------------
-- 10.6  Index Only Scan và VACUUM
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_posts_user_time ON lab8.posts (user_id, created_at);
VACUUM (ANALYZE) lab8.posts;
EXPLAIN (ANALYZE, BUFFERS) SELECT user_id, created_at FROM lab8.posts WHERE user_id BETWEEN 100 AND 200;
UPDATE lab8.posts SET caption = caption WHERE user_id BETWEEN 100 AND 150;
EXPLAIN (ANALYZE, BUFFERS) SELECT user_id, created_at FROM lab8.posts WHERE user_id BETWEEN 100 AND 200;
VACUUM lab8.posts;
EXPLAIN (ANALYZE, BUFFERS) SELECT user_id, created_at FROM lab8.posts WHERE user_id BETWEEN 100 AND 200;
-- ĐÁP ÁN: cả 3 lần đều là "Index Only Scan using idx_lab8_posts_user_time". Khác nhau ở "Heap Fetches":
--   lần 1 (sau VACUUM):          Heap Fetches = 0      ≈ 0,3 ms
--   lần 2 (sau UPDATE):          Heap Fetches ≈ 2.600  ≈ 5 ms   (chậm hơn ~15 lần)
--   lần 3 (sau VACUUM lại):      Heap Fetches = 0      ≈ 0,3 ms
--   Vì sao: Index Only Scan chỉ khỏi vào bảng nếu PostgreSQL biết trang đó "all-visible" (mọi dòng trong trang ai cũng thấy)
--   — thông tin này nằm ở visibility map. UPDATE tạo phiên bản dòng mới nên xóa dấu "all-visible" của các trang đó; index
--   không biết dòng nào còn hiệu lực, phải quay lại bảng kiểm tra (Heap Fetches). VACUUM dọn và bật lại dấu đó.
--   Ý nghĩa: bảng bị ghi liên tục thì Index Only Scan hiệu quả phụ thuộc autovacuum chạy đều. Đây cũng là lý do
--   không nên tắt autovacuum.
--   (Máy bạn sau khi nạp dữ liệu từ DuckDB có thể đã được autovacuum xử lý nên bảng orders cũng cho Heap Fetches = 0 ngay từ đầu.)

-- ---------------------------------------------------------------------
-- 10.7  Thêm lý do "có index mà không dùng"
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_orders_clerk ON public.orders (o_clerk);
SELECT datcollate FROM pg_database WHERE datname = current_database();
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_clerk LIKE 'Clerk#00000095%';
CREATE INDEX idx_lab8_orders_clerk_pattern ON public.orders (o_clerk text_pattern_ops);
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_clerk LIKE 'Clerk#00000095%';
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_clerk LIKE '%000951';
-- ĐÁP ÁN (a):
--   • Index thường chỉ dùng được cho LIKE 'abc%' khi collation của cột là đúng "C" (hoặc "POSIX"). Với MỌI collation khác —
--     kể cả "C.UTF-8" (Linux/Docker), "en_US.UTF-8", hay "English_United States.1252" (Windows thường gặp) — index thường
--     KHÔNG dùng được: câu đầu ra Seq Scan (≈ 200–250 ms) dù index đã tồn tại. Đã kiểm tra: trên máy mình (collation C.UTF-8)
--     index thường vẫn bị bỏ qua.
--   • Sau khi tạo index text_pattern_ops (hoặc varchar_pattern_ops), câu thứ hai ra Bitmap Index Scan, ≈ 35–60 ms
--     (~15.000 dòng khớp 10 nhân viên 'Clerk#00000095x').
--     Vì sao: với collation "người", thứ tự sắp xếp chuỗi theo quy tắc ngôn ngữ (bỏ qua hoa/thường, dấu...) nên các chuỗi
--     cùng tiền tố không nằm sát nhau trong index; text_pattern_ops sắp xếp theo từng ký tự thô.
--   • Câu thứ ba (LIKE '%000951', % ở ĐẦU) luôn Seq Scan, dù có loại index nào: index sắp xếp theo ĐẦU chuỗi, tìm "chuỗi
--     kết thúc bằng 000951" thì không biết bắt đầu từ đâu — như tra mục lục A–Z để tìm các từ kết thúc bằng 'ing'.
--     Cần giải pháp khác (trigram index với pg_trgm, hoặc full-text search) — để dành cho khi cần.
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_orderdate + 0 = DATE '1995-03-15';
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_orderdate = DATE '1995-03-15';
-- ĐÁP ÁN (b): o_orderdate + 0 → Seq Scan ≈ 160 ms; o_orderdate = ... → Bitmap Index Scan ≈ 2,5 ms (~60 lần nhanh hơn).
--   Cột bị bọc trong biểu thức (+ 0) nên giá trị so sánh không còn là giá trị đang lưu trong index.
--   Viết lại: chuyển phép tính sang phía hằng số, để cột đứng một mình:  o_orderdate = DATE '1995-03-15'.
--   Ví dụ khác: WHERE o_orderdate + 7 = X  →  WHERE o_orderdate = X - 7;
--               WHERE EXTRACT(YEAR FROM o_orderdate) = 1995  →  WHERE o_orderdate >= '1995-01-01' AND o_orderdate < '1996-01-01'.

-- ---------------------------------------------------------------------
-- 10.8  ĐẦU RA NGÀY 010 (mẫu bài giải thích)
-- ---------------------------------------------------------------------
-- Có index chưa chắc được dùng, vì PostgreSQL chọn cách đọc rẻ nhất theo ước lượng chi phí, không phải "có index là dùng".
-- Lý do 1 (selectivity thấp): lọc 4,5 năm (68% bảng, L4 ở 10.1) hoặc status = 'published' (90%, 10.4) thì đọc tuần tự
--   cả bảng rẻ hơn nhảy qua index; Seq Scan chạy ≈ 210–240 ms còn ép index thì ≈ 260–290 ms (10.2).
-- Lý do 2 (bảng nhỏ): bảng 100 dòng / 2 trang (10.3) luôn Seq Scan, kể cả tìm theo khóa chính, vì đọc 2 trang rẻ hơn
--   đi qua index.
-- Lý do 3 (hàm / biểu thức bọc cột): lower(o_clerk) = ... (8.4) và o_orderdate + 0 = ... (10.7b) đều Seq Scan, chậm gấp
--   60–100 lần so với khi cột đứng một mình; cách sửa là viết lại điều kiện hoặc tạo expression index.
-- Lý do 4 (LIKE bắt đầu bằng %, hoặc collation): LIKE '%000951' luôn Seq Scan; LIKE 'abc%' trên collation không phải "C"
--   cần text_pattern_ops (10.7a).
-- Lý do 5 (ước lượng sai): planner dựa vào thống kê (pg_stats, 10.5). Nếu thống kê cũ (nạp/sửa nhiều dữ liệu mà chưa ANALYZE)
--   hoặc dữ liệu lệch quá mạnh, nó đoán sai số dòng và chọn plan dở. Cách sửa: ANALYZE; so rows= ước lượng với rows= thật.
-- Lý do 6 (thứ tự cột trong index nhiều cột): index (o_orderdate, o_custkey) không giúp truy vấn chỉ lọc o_custkey (QB: 26 ms
--   so với 0,06 ms khi đúng thứ tự, 9.3).
-- Cách chẩn đoán "index có mà không chạy": (1) EXPLAIN (ANALYZE, BUFFERS) xem node thật và so rows= ước lượng với thật;
--   (2) kiểm tra điều kiện có "sargable" không (cột đứng một mình, đúng kiểu dữ liệu, đúng thứ tự cột của index) và
--   đã ANALYZE chưa; (3) thử SET enable_seqscan = off để xem ép dùng index có NHANH hơn không — nếu nhanh hơn rõ rệt thì
--   ước lượng chi phí có vấn đề, nếu chậm hơn thì planner đã đúng và thứ cần sửa là truy vấn hoặc thiết kế index.


-- =====================================================================
-- DỌN DẸP (chạy khi học xong)
-- =====================================================================
-- DROP INDEX IF EXISTS public.idx_lab8_orders_date, public.idx_lab8_orders_clerk, public.idx_lab8_orders_clerk_pattern;
-- RESET search_path;  DROP SCHEMA lab8 CASCADE;
