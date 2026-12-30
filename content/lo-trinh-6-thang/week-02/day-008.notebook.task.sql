-- =====================================================================
-- LAB NGÀY 008 + 009 + 010 — INDEX VÀ CÁCH POSTGRESQL CHỌN CÁCH ĐỌC DỮ LIỆU (TUẦN 2)
--
-- Ngày 008  B-tree index          Học: tạo index cho cột hay lọc; so sánh trước/sau bằng EXPLAIN ANALYZE.
--                                 Đầu ra: lưu plan và thời gian chạy.
-- Ngày 009  Composite index       Học: index nhiều cột; đổi thứ tự cột, xem truy vấn nào hưởng lợi.
--                                 Đầu ra: quy tắc chọn thứ tự cột dựa trên điều kiện truy vấn.
-- Ngày 010  Selectivity và scan   Học: seq scan, index scan, bitmap scan; thử bảng nhỏ và lớn.
--                                 Đầu ra: giải thích vì sao có index mà planner vẫn có thể không dùng.
--
-- Chạy trên PostgreSQL, database "tpch" (8 bảng TPC-H đã nạp xong, orders = 1.500.000 dòng).
-- KHÔNG chạy trên DuckDB: bài này nói về cách PostgreSQL thực thi truy vấn.
-- Đáp án: nút “Đáp án” của bài lab này (làm xong rồi mới mở).
--
-- CÁCH LÀM
--   1. Mở 1 SQL Editor gắn vào kết nối PostgreSQL, database tpch. Chạy từng câu bằng Ctrl+Enter.
--   2. Mọi bảng phụ của lab nằm trong schema "lab8". Index của lab đều tên idx_lab8_...
--      Phần 0 sẽ xóa sạch index cũ của lab nên chạy lại bao nhiêu lần cũng được.
--   3. Mỗi câu EXPLAIN: chạy 2 LẦN, lấy lần 2 (lần 1 phải đọc từ ổ đĩa, lần 2 đã nằm trong RAM).
--      Bấm nút "Text" ở góc trái dưới của bảng kết quả để copy plan cho dễ.
--   4. Chỗ ghi  -- DỰ ĐOÁN → viết dự đoán TRƯỚC khi chạy (đoán sai là chỗ học được nhiều nhất).
--      Chỗ ghi  -- TODO     → tự viết.
--   5. Con số ms phụ thuộc máy bạn; thứ cần học là HÌNH DẠNG plan (tên node) và so sánh trước/sau.
--
-- Thời lượng gợi ý: Ngày 008 ~2h | Ngày 009 ~2h | Ngày 010 ~2h
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — DỰNG MÔI TRƯỜNG (5 phút)
-- =====================================================================
-- Xóa mọi index của lab (nếu chạy lại) — các lệnh này không lỗi nếu index chưa có.
DROP INDEX IF EXISTS public.idx_lab8_orders_custkey;
DROP INDEX IF EXISTS public.idx_lab8_orders_clerk;
DROP INDEX IF EXISTS public.idx_lab8_orders_lower_clerk;
DROP INDEX IF EXISTS public.idx_lab8_orders_date;
DROP INDEX IF EXISTS public.idx_lab8_orders_cust_date;
DROP INDEX IF EXISTS public.idx_lab8_orders_date_cust;
DROP INDEX IF EXISTS public.idx_lab8_orders_status;
DROP INDEX IF EXISTS public.idx_lab8_orders_cust_price;
DROP INDEX IF EXISTS public.idx_lab8_orders_clerk_pattern;

DROP SCHEMA IF EXISTS lab8 CASCADE;
CREATE SCHEMA lab8;
SET search_path = lab8, public;      -- bảng không ghi schema sẽ tìm trong lab8 rồi tới public
-- (Mở tab SQL mới trong DBeaver thì phải chạy lại 3 dòng SET ở phần này.)

-- Tắt quét song song để plan gọn, dễ đọc (PostgreSQL thật đôi khi dùng Gather + Parallel Seq Scan).
SET max_parallel_workers_per_gather = 0;
SET jit = off;

-- Kiểm tra dữ liệu: orders phải có 1.500.000 dòng, và CHỈ có index khóa chính.
SELECT COUNT(*) AS so_dong FROM public.orders;
-- Đặt đúng tên khóa chính mà lab dùng (pk_orders, pk_customer). Chạy lại nhiều lần cũng không sao.
DO $$
DECLARE r record; ten_cu text;
BEGIN
  FOR r IN SELECT * FROM (VALUES ('public.orders', 'pk_orders', 'o_orderkey'),
                                 ('public.customer', 'pk_customer', 'c_custkey')) AS v(bang, ten, cot)
  LOOP
    SELECT conname INTO ten_cu FROM pg_constraint WHERE conrelid = r.bang::regclass AND contype = 'p';
    IF ten_cu IS NULL THEN
      EXECUTE format('ALTER TABLE %s ADD CONSTRAINT %I PRIMARY KEY (%I)', r.bang, r.ten, r.cot);
    ELSIF ten_cu <> r.ten THEN
      EXECUTE format('ALTER TABLE %s RENAME CONSTRAINT %I TO %I', r.bang, ten_cu, r.ten);
    END IF;
  END LOOP;
END $$;
SELECT indexname, indexdef FROM pg_indexes WHERE schemaname = 'public' AND tablename = 'orders';
-- Kỳ vọng: 1 dòng duy nhất là pk_orders (index của PRIMARY KEY).

-- Cập nhật thống kê (planner dựa vào đây để ước lượng số dòng):
ANALYZE public.orders;

-- Bảng ghi lại kết quả đo (đầu ra của Ngày 008–010). Bạn tự INSERT vào sau mỗi lần đo.
CREATE TABLE lab8.plan_log (
    id         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ngay       SMALLINT NOT NULL,
    cau_hoi    TEXT     NOT NULL,        -- vd 'Truy vấn A, chưa có index'
    node_chinh TEXT,                     -- vd 'Seq Scan', 'Index Scan', 'Bitmap Heap Scan'
    so_dong    BIGINT,                   -- số dòng THẬT trả về (actual rows)
    ms         NUMERIC(10,3),            -- Execution Time
    ghi_chu    TEXT
);
-- Mẫu: INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms) VALUES (8, 'A trước index', 'Seq Scan', 13, 85.2);

-- Bảng bài viết giả lập cho CatHub: 500.000 bài của 20.000 người dùng trong 2 năm (dùng ở Ngày 009 và 010).
-- Trạng thái lệch rõ rệt như thật: đa số 'published', rất ít 'deleted'.
CREATE TABLE lab8.posts AS
SELECT i                                                            AS id,
       1 + (random()*19999)::int                                    AS user_id,
       TIMESTAMPTZ '2024-01-01' + random() * INTERVAL '730 days'    AS created_at,
       CASE WHEN r < 0.90  THEN 'published'
            WHEN r < 0.97  THEN 'draft'
            WHEN r < 0.999 THEN 'hidden'
            ELSE 'deleted' END                                      AS status,
       repeat(md5(i::text), 3)                                      AS caption
FROM (SELECT i, random() AS r FROM generate_series(1, 500000) AS i) AS s;
ALTER TABLE lab8.posts ADD PRIMARY KEY (id);
ANALYZE lab8.posts;
SELECT status, COUNT(*) AS so_bai FROM lab8.posts GROUP BY status ORDER BY so_bai DESC;
-- (random() nên số liệu mỗi người một khác chút; tỉ lệ khoảng 90% / 7% / 2,9% / 0,1%.)


-- =====================================================================
-- NGÀY 008 — B-TREE INDEX
-- =====================================================================

-- ---------------------------------------------------------------------
-- 8.1  Đo BASELINE khi chưa có index: tìm các đơn của 1 khách hàng
-- ---------------------------------------------------------------------
-- DỰ ĐOÁN: node chính là gì? PostgreSQL phải đọc bao nhiêu dòng để trả về ~15 dòng?
--          Bạn đoán Execution Time khoảng bao nhiêu ms?
-- Trả lời: ...
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM public.orders WHERE o_custkey = 12346;
-- Chạy lại lần 2. Ghi vào bảng:
--   node chính = ...   rows (actual) = ...   Rows Removed by Filter = ...   Buffers = ...   Execution Time = ... ms
-- TODO: INSERT INTO lab8.plan_log ... (ngay = 8, 'A trước index', ...)

-- ---------------------------------------------------------------------
-- 8.2  Tạo B-tree index trên cột hay lọc rồi đo lại
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_orders_custkey ON public.orders (o_custkey);   -- ~ 5–20 giây
-- DỰ ĐOÁN: node chính đổi thành gì? Execution Time giảm khoảng bao nhiêu lần?
-- Trả lời: ...
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM public.orders WHERE o_custkey = 12346;
-- Chạy lần 2. Ghi vào plan_log (ngay = 8, 'A sau index', ...). Tính: nhanh hơn bao nhiêu lần?
-- Để ý dòng Buffers: số trang phải đọc giảm từ ~30.000 xuống còn khoảng vài chục.

-- ---------------------------------------------------------------------
-- 8.3  Index tốn bao nhiêu chỗ?
-- ---------------------------------------------------------------------
SELECT pg_size_pretty(pg_relation_size('public.orders'))                  AS kich_thuoc_bang,
       pg_size_pretty(pg_relation_size('public.pk_orders'))               AS index_khoa_chinh,
       pg_size_pretty(pg_relation_size('public.idx_lab8_orders_custkey')) AS index_custkey;
-- Trả lời: index_custkey bằng khoảng bao nhiêu % kích thước bảng? ...

-- ---------------------------------------------------------------------
-- 8.4  Index "có mà không dùng được": hàm bọc quanh cột
-- ---------------------------------------------------------------------
-- Cột o_clerk có ~1000 giá trị khác nhau (mỗi giá trị ~1500 dòng).
CREATE INDEX idx_lab8_orders_clerk ON public.orders (o_clerk);

-- (a) So sánh 2 truy vấn "giống nhau về ý nghĩa". DỰ ĐOÁN cái nào dùng index:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_clerk = 'Clerk#000000951';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE lower(o_clerk) = 'clerk#000000951';
-- Trả lời: truy vấn nào dùng index, truy vấn nào Seq Scan? Vì sao hàm lower() làm index "mù"?
--          (Gợi ý: index lưu giá trị o_clerk, không lưu lower(o_clerk).)
-- Ghi 2 kết quả vào plan_log.

-- (b) Sửa: tạo EXPRESSION INDEX (index trên biểu thức) rồi chạy lại truy vấn thứ 2.
-- TODO: viết CREATE INDEX idx_lab8_orders_lower_clerk ON ... ;
-- Sau đó chạy lại: EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE lower(o_clerk) = 'clerk#000000951';

-- ---------------------------------------------------------------------
-- 8.5  Index giúp cả ORDER BY ... LIMIT
-- ---------------------------------------------------------------------
-- 10 đơn mới nhất. Chạy khi CHƯA có index trên o_orderdate:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders ORDER BY o_orderdate DESC LIMIT 10;
-- DỰ ĐOÁN: PostgreSQL phải sắp xếp bao nhiêu dòng để lấy 10 dòng? (xem node Sort / Seq Scan)
CREATE INDEX idx_lab8_orders_date ON public.orders (o_orderdate);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders ORDER BY o_orderdate DESC LIMIT 10;
-- Trả lời: node mới là gì ("Index Scan Backward"?). Vì sao không cần Sort nữa? Thời gian giảm bao nhiêu lần?

-- ---------------------------------------------------------------------
-- 8.6  Cái giá của index: ghi chậm hơn
-- ---------------------------------------------------------------------
-- Bảng orders_copy cùng cấu trúc với orders, ban đầu KHÔNG có index nào.
CREATE TABLE lab8.orders_copy (LIKE public.orders);

-- Lần 1: nạp 300.000 dòng vào bảng KHÔNG có index. Ghi lại Execution Time.
EXPLAIN (ANALYZE) INSERT INTO lab8.orders_copy SELECT * FROM public.orders WHERE o_orderkey <= 1200000;
TRUNCATE lab8.orders_copy;

-- Thêm 3 index rồi nạp lại đúng số dòng đó:
CREATE INDEX ON lab8.orders_copy (o_custkey);
CREATE INDEX ON lab8.orders_copy (o_orderdate);
CREATE INDEX ON lab8.orders_copy (o_clerk);
EXPLAIN (ANALYZE) INSERT INTO lab8.orders_copy SELECT * FROM public.orders WHERE o_orderkey <= 1200000;
-- Trả lời: nạp chậm hơn bao nhiêu lần khi có 3 index? Từ đó rút ra: nên tạo index cho cột nào,
--          và vì sao không nên "tạo index cho tất cả mọi cột cho chắc"?
DROP TABLE lab8.orders_copy;

-- ---------------------------------------------------------------------
-- 8.7  Tự kiểm tra Ngày 008 (viết ngắn, 1–2 câu mỗi ý)
-- ---------------------------------------------------------------------
-- Q1. Index dùng cấu trúc gì và vì sao tìm nhanh hơn quét cả bảng? ...
-- Q2. Kể 3 điều kiện B-tree giúp được và 2 trường hợp KHÔNG giúp được: ...
-- Q3. Khi nào việc thêm index làm hệ thống tệ đi? ...
-- Q4. Cột o_custkey ở bảng orders là FOREIGN KEY tới customer. PostgreSQL có tự tạo index
--     cho nó không? Hậu quả khi xóa 1 khách hàng (kiểm tra khóa ngoại phải tìm các đơn của khách đó)? ...
