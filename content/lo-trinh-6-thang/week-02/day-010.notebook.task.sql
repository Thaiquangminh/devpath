-- =====================================================================
-- NGÀY 010 — SELECTIVITY VÀ CÁC KIỂU SCAN
-- =====================================================================
-- Selectivity (độ chọn lọc) = tỉ lệ số dòng khớp điều kiện / tổng số dòng. Khớp rất ít dòng = chọn
-- lọc cao (tốt cho index). Khớp phần lớn bảng = chọn lọc thấp (index gần như vô dụng).
--
-- Các kiểu đọc bảng của PostgreSQL:
--   Seq Scan           đọc tuần tự mọi trang. Rẻ nhất khi cần đọc phần lớn bảng.
--   Index Scan         đi theo index, với MỖI mục nhảy vào bảng lấy dòng. Nhảy lung tung = đọc ngẫu nhiên
--                      (chậm hơn đọc tuần tự). Hợp khi trả về rất ít dòng.
--   Bitmap Index Scan  + Bitmap Heap Scan: quét index trước để gom "trang nào cần đọc", sắp xếp theo thứ tự
--                      trang, rồi đọc bảng 1 lượt. Hợp khi số dòng ở mức trung bình.
--   Index Only Scan    index đã chứa đủ cột cần thì khỏi vào bảng (cần bảng được VACUUM).
-- Dọn Ngày 009, chỉ giữ index trên o_orderdate cho Phần 10.1:
DROP INDEX IF EXISTS public.idx_lab8_orders_custkey, public.idx_lab8_orders_clerk,
      public.idx_lab8_orders_lower_clerk, public.idx_lab8_orders_date, public.idx_lab8_orders_cust_date,
      public.idx_lab8_orders_date_cust, public.idx_lab8_orders_status, public.idx_lab8_orders_cust_price,
      public.idx_lab8_orders_clerk_pattern, public.idx_lab8_orders_clerk_date, public.idx_lab8_orders_date_clerk;
DROP INDEX IF EXISTS lab8.idx_lab8_posts_status, lab8.idx_lab8_posts_user_time;
CREATE INDEX idx_lab8_orders_date ON public.orders (o_orderdate);
ANALYZE public.orders;

-- ---------------------------------------------------------------------
-- 10.1  Thang selectivity: mức lọc tăng dần trên cột đã có index
-- ---------------------------------------------------------------------
-- 6 truy vấn. L0 tìm theo khóa chính (index pk_orders); L1–L5 lọc trên o_orderdate (đã có index).
-- Số dòng dự kiến: L0 1 | L1 ~600 | L2 ~19.000 | L3 ~220.000 | L4 ~1.000.000 | L5 1.500.000.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderkey = 3300;                                                    -- L0: 1 dòng
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate = DATE '1995-03-15';                                     -- L1: 1 ngày
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01'; -- L2: 1 tháng
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01'; -- L3: 1 năm
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01' AND o_orderdate < DATE '1996-07-01'; -- L4: 4,5 năm
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01';                                   -- L5: toàn bộ
-- DỰ ĐOÁN trước khi chạy, điền bảng (% bảng = số dòng / 1.500.000):
--   Câu | % bảng | node bạn đoán
--   L0  |        |
--   L1  |        |
--   L2  |        |
--   L3  |        |
--   L4  |        |
--   L5  |        |
-- Sau khi chạy: điền node THẬT, rows (actual), Execution Time vào plan_log (6 dòng, ngay = 10).
-- Trả lời: từ mức nào planner bỏ index? Vì sao Index Scan "từng dòng" không còn hợp khi lấy hàng chục nghìn dòng
--          (gợi ý: các dòng khớp nằm rải khắp bảng, mỗi dòng có thể nằm ở một trang khác nhau trên đĩa)?
--          Bitmap Heap Scan khắc phục điểm yếu đó như thế nào?

-- ---------------------------------------------------------------------
-- 10.2  Planner có "ngu" không? Ép nó dùng index rồi so sánh
-- ---------------------------------------------------------------------
SET enable_seqscan = off;    -- chỉ để THÍ NGHIỆM; không bao giờ để vậy trong ứng dụng thật
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01' AND o_orderdate < DATE '1996-07-01';  -- L4
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_orderdate >= DATE '1992-01-01';                                    -- L5
RESET enable_seqscan;
-- Trả lời: so với kết quả 10.1 cho L4 và L5: ép dùng index nhanh hơn hay chậm hơn? Kết luận về quyết định của planner?
--          (Nếu hai con số sát nhau, đó chính là vùng "hòa vốn": planner chọn Seq Scan vì ước lượng nó rẻ hơn một chút.)

-- ---------------------------------------------------------------------
-- 10.3  Bảng NHỎ: có index vẫn quét tuần tự
-- ---------------------------------------------------------------------
CREATE TABLE lab8.orders_small AS SELECT * FROM public.orders WHERE o_orderkey <= 400;   -- ~100 dòng
ALTER TABLE lab8.orders_small ADD PRIMARY KEY (o_orderkey);
CREATE INDEX ON lab8.orders_small (o_orderdate);
ANALYZE lab8.orders_small;
SELECT COUNT(*) AS so_dong, pg_relation_size('lab8.orders_small') / 8192 AS so_trang FROM lab8.orders_small;

EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.orders_small WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.orders_small WHERE o_orderkey = 33;    -- tìm theo KHÓA CHÍNH
-- DỰ ĐOÁN: bảng này chỉ chiếm vài trang. Câu 2 tìm theo khóa chính — có dùng index không?
-- Trả lời: vì sao với bảng chỉ 1–2 trang, đọc hết bảng rẻ hơn đi qua index rồi quay lại bảng? ...
-- So sánh: câu L0 ở 10.1 cũng tìm theo khóa chính nhưng trên bảng 1,5 triệu dòng — plan khác nhau thế nào? Vì sao?

-- ---------------------------------------------------------------------
-- 10.4  Cùng một cột, cùng một index, GIÁ TRỊ KHÁC NHAU → plan KHÁC NHAU
-- ---------------------------------------------------------------------
-- Dùng bảng lab8.posts (status lệch: 90% published, 7% draft, 2,9% hidden, 0,1% deleted).
CREATE INDEX idx_lab8_posts_status ON lab8.posts (status);
ANALYZE lab8.posts;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'published';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'draft';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'deleted';
-- DỰ ĐOÁN: 4 câu này dùng những node nào? Điền: published=...  draft=...  hidden=...  deleted=...
-- Trả lời: cùng một index, vì sao plan thay đổi theo giá trị? Planner biết giá trị nào phổ biến bằng cách nào (xem 10.5)?
-- Hệ quả thiết kế: index thường trên cột chỉ có vài giá trị (trạng thái, true/false) có đáng tạo không?
--                  Khi nào nó có ích (gợi ý: khi bạn thường tìm đúng giá trị HIẾM, như 'deleted')?

-- ---------------------------------------------------------------------
-- 10.5  Planner biết gì? Xem THỐNG KÊ mà nó dùng để ước lượng
-- ---------------------------------------------------------------------
SELECT tablename, attname, n_distinct, most_common_vals, most_common_freqs, correlation
FROM pg_stats
WHERE (schemaname = 'lab8'   AND tablename = 'posts'  AND attname IN ('status', 'user_id', 'created_at'))
   OR (schemaname = 'public' AND tablename = 'orders' AND attname IN ('o_custkey', 'o_orderdate', 'o_orderkey'));
-- Trả lời:
--   • most_common_freqs của 4 trạng thái trong posts khớp với tỉ lệ thật không?
--   • Cột nào có n_distinct rất lớn (gần số dòng)? Cột nào rất nhỏ? Điều đó nói gì về selectivity của "= giá trị"?
--   • correlation (-1..1) là mức tương quan giữa thứ tự trong index và thứ tự vật lý trong bảng.
--     Gần ±1 thì Index Scan đọc trang theo thứ tự (rẻ); gần 0 thì nhảy lung tung (đắt). Cột nào gần ±1?
-- Xem ước lượng của planner (không ANALYZE): "rows=" có gần số dòng thật ở 10.4 không?
EXPLAIN SELECT * FROM lab8.posts WHERE status = 'hidden';
EXPLAIN SELECT * FROM lab8.posts WHERE status = 'deleted';

-- ---------------------------------------------------------------------
-- 10.6  Index Only Scan và VACUUM
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_posts_user_time ON lab8.posts (user_id, created_at);
VACUUM (ANALYZE) lab8.posts;
-- Câu này chỉ cần 2 cột đã có trong index → không cần chạm bảng:
EXPLAIN (ANALYZE, BUFFERS) SELECT user_id, created_at FROM lab8.posts WHERE user_id BETWEEN 100 AND 200;
-- Xem dòng "Heap Fetches:" (phải bằng 0). Giờ SỬA một ít dòng rồi đo lại ngay:
UPDATE lab8.posts SET caption = caption WHERE user_id BETWEEN 100 AND 150;
EXPLAIN (ANALYZE, BUFFERS) SELECT user_id, created_at FROM lab8.posts WHERE user_id BETWEEN 100 AND 200;
-- Cho PostgreSQL ghi nhận lại trang nào "sạch" (visibility map) rồi đo lần nữa:
VACUUM lab8.posts;
EXPLAIN (ANALYZE, BUFFERS) SELECT user_id, created_at FROM lab8.posts WHERE user_id BETWEEN 100 AND 200;
-- Trả lời: "Heap Fetches" ở 3 lần đo là bao nhiêu? Vì sao UPDATE làm Index Only Scan phải quay lại bảng,
--          và VACUUM làm gì để nó hết phải quay lại? Ý nghĩa với bảng được ghi liên tục?

-- ---------------------------------------------------------------------
-- 10.7  Thêm các lý do "có index mà không dùng" (bài khám phá, ghi kết quả)
-- ---------------------------------------------------------------------
-- (a) Tìm theo tiền tố chuỗi. Với index thường:
CREATE INDEX idx_lab8_orders_clerk ON public.orders (o_clerk);
SELECT datcollate FROM pg_database WHERE datname = current_database();    -- collation của database bạn
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_clerk LIKE 'Clerk#00000095%';
-- Rồi tạo index chuyên cho LIKE tiền tố và đo lại:
CREATE INDEX idx_lab8_orders_clerk_pattern ON public.orders (o_clerk text_pattern_ops);
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_clerk LIKE 'Clerk#00000095%';
-- Và với dấu % ở ĐẦU:
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_clerk LIKE '%000951';
-- Trả lời: (1) Index thường có dùng được cho LIKE 'abc%' trên máy bạn không? (Phụ thuộc collation: Windows thường là
--              English_United States.1252, không phải "C" — khi đó index thường KHÔNG dùng được, cần text_pattern_ops.)
--          (2) Vì sao dấu % ở ĐẦU chuỗi làm B-tree vô dụng? Hình dung mục lục sắp xếp A–Z: tìm "những từ
--              KẾT THÚC bằng 'ing'" thì có tra mục lục được không?
-- (b) Biểu thức trên cột:
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_orderdate + 0 = DATE '1995-03-15';
EXPLAIN (ANALYZE) SELECT * FROM public.orders WHERE o_orderdate = DATE '1995-03-15';
-- Trả lời: vì sao o_orderdate + 0 làm mất index? Viết lại biểu thức đúng như thế nào để cột đứng 1 mình một vế?

-- ---------------------------------------------------------------------
-- 10.8  ĐẦU RA NGÀY 010: giải thích bằng lời vì sao có index nhưng planner vẫn có thể không dùng
--       (viết 8–12 dòng; mỗi lý do kèm 1 ví dụ bạn VỪA ĐO ở trên)
-- ---------------------------------------------------------------------
-- Lý do 1 (selectivity thấp):  ...
-- Lý do 2 (bảng nhỏ):          ...
-- Lý do 3 (hàm/biểu thức bọc cột): ...
-- Lý do 4 (LIKE bắt đầu bằng %, hoặc collation): ...
-- Lý do 5 (ước lượng sai: thống kê cũ, hoặc dữ liệu lệch): ...
-- Lý do 6 (thứ tự cột trong composite index): ...
-- Cách chẩn đoán khi gặp "index có mà không chạy": ... (3 bước, bắt đầu từ EXPLAIN (ANALYZE, BUFFERS))


-- =====================================================================
-- DỌN DẸP (chạy khi học xong; KHÔNG chạy nếu còn muốn xem lại)
-- =====================================================================
-- DROP INDEX IF EXISTS public.idx_lab8_orders_date, public.idx_lab8_orders_clerk, public.idx_lab8_orders_clerk_pattern;
-- RESET search_path;  DROP SCHEMA lab8 CASCADE;
-- (8 bảng TPC-H ở schema public vẫn nguyên vẹn; chỉ mất index của lab.)
