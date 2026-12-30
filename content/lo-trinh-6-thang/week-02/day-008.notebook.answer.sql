-- =====================================================================
-- ĐÁP ÁN — LAB NGÀY 008 + 009 + 010 (INDEX, COMPOSITE INDEX, SELECTIVITY VÀ SCAN)
-- Làm xong lab rồi mới mở file này.
--
-- File này CHẠY ĐƯỢC từ đầu đến cuối (giống lab, kèm lời giải). Chạy trên PostgreSQL, database tpch.
--
-- ĐỌC CON SỐ THẾ NÀO: các số ms ghi ở đây đo trên 1 máy khác, dữ liệu 1,5 triệu dòng giống TPC-H sf=1
-- (PostgreSQL 16). Máy bạn sẽ ra số khác — vài lần nhanh hơn hoặc chậm hơn đều bình thường.
-- Hãy so HÌNH DẠNG plan (tên node) và TỈ LỆ trước/sau, không so từng con số.
-- Chỗ nào plan có thể khác theo máy/dữ liệu, mình ghi "có thể".
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — DỰNG MÔI TRƯỜNG (giống lab)
-- =====================================================================
DROP INDEX IF EXISTS public.idx_lab8_orders_custkey, public.idx_lab8_orders_clerk,
      public.idx_lab8_orders_lower_clerk, public.idx_lab8_orders_date, public.idx_lab8_orders_cust_date,
      public.idx_lab8_orders_date_cust, public.idx_lab8_orders_status, public.idx_lab8_orders_cust_price,
      public.idx_lab8_orders_clerk_pattern, public.idx_lab8_orders_clerk_date, public.idx_lab8_orders_date_clerk;

DROP SCHEMA IF EXISTS lab8 CASCADE;
CREATE SCHEMA lab8;
SET search_path = lab8, public;
SET max_parallel_workers_per_gather = 0;
SET jit = off;

SELECT COUNT(*) AS so_dong FROM public.orders;                       -- 1500000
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
SELECT indexname FROM pg_indexes WHERE schemaname = 'public' AND tablename = 'orders';   -- chỉ pk_orders
ANALYZE public.orders;

CREATE TABLE lab8.plan_log (
    id         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ngay       SMALLINT NOT NULL,
    cau_hoi    TEXT     NOT NULL,
    node_chinh TEXT,
    so_dong    BIGINT,
    ms         NUMERIC(10,3),
    ghi_chu    TEXT
);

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


-- =====================================================================
-- NGÀY 008 — B-TREE INDEX
-- =====================================================================

-- ---------------------------------------------------------------------
-- 8.1  Baseline
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
-- ĐÁP ÁN: Seq Scan on orders, Filter: (o_custkey = 12346).
--   rows (actual) = ~13, "Rows Removed by Filter" ≈ 1.499.987  → đọc 1,5 triệu dòng để giữ lại 13.
--   Buffers ≈ 28.000 trang (hit + read) ≈ 220 MB, Execution Time ≈ 100–200 ms.
--   Nếu bạn đoán Seq Scan thì đúng: không có index trên o_custkey nên PostgreSQL không còn cách nào khác.
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms, ghi_chu)
VALUES (8, 'A trước index', 'Seq Scan', 13, 118, 'Rows Removed by Filter ~1,5 triệu; Buffers ~28.000');

-- ---------------------------------------------------------------------
-- 8.2  Tạo index rồi đo lại
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_orders_custkey ON public.orders (o_custkey);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
-- ĐÁP ÁN: Bitmap Index Scan on idx_lab8_orders_custkey + Bitmap Heap Scan on orders
--   (CÓ THỂ ra "Index Scan using idx_lab8_orders_custkey" tùy máy — cả hai đều là "dùng index").
--   rows = 13, Buffers chỉ còn ~16–30 trang (so với ~28.000), Execution Time ≈ 0,1–0,5 ms.
--   Nhanh hơn khoảng 300–1.000 lần. Lý do: đi qua ~3 tầng của cây B-tree rồi nhảy tới ~13 trang chứa các dòng đó.
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms, ghi_chu)
VALUES (8, 'A sau index', 'Bitmap Heap Scan', 13, 0.235, 'Buffers ~30; nhanh hơn ~500 lần');

-- ---------------------------------------------------------------------
-- 8.3  Kích thước index
-- ---------------------------------------------------------------------
SELECT pg_size_pretty(pg_relation_size('public.orders'))                  AS kich_thuoc_bang,
       pg_size_pretty(pg_relation_size('public.pk_orders'))               AS index_khoa_chinh,
       pg_size_pretty(pg_relation_size('public.idx_lab8_orders_custkey')) AS index_custkey;
-- ĐÁP ÁN: bảng ≈ 220 MB; index khóa chính ≈ 32 MB; index o_custkey ≈ 11–12 MB.
--   Index trên 1 cột số nguyên ≈ 5–15% kích thước bảng. Mỗi cột chuỗi dài thì index to hơn.
--   Bài học: index rẻ hơn bảng rất nhiều, nhưng 5 index = thêm vài chục % ổ đĩa và RAM cache.

-- ---------------------------------------------------------------------
-- 8.4  Hàm bọc quanh cột làm index "mù"
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_orders_clerk ON public.orders (o_clerk);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_clerk = 'Clerk#000000951';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE lower(o_clerk) = 'clerk#000000951';
-- ĐÁP ÁN:
--   Câu 1: Bitmap Index Scan trên idx_lab8_orders_clerk, rows ≈ 1.500, ≈ 5 ms.
--   Câu 2: Seq Scan, Filter: (lower(o_clerk) = ...), ≈ 300–800 ms → chậm hơn hàng trăm lần.
--   Vì sao: index lưu giá trị o_clerk đã sắp xếp. Với lower(o_clerk), PostgreSQL không biết thứ tự của
--   lower(...) trong index nên không tra được, buộc phải tính lower() cho TỪNG dòng của cả bảng.
--   Quy tắc: muốn dùng index thì cột phải đứng MỘT MÌNH ở một vế của điều kiện (người ta gọi là "sargable").
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms) VALUES
 (8, 'o_clerk = ...',        'Bitmap Heap Scan', 1545, 4.8),
 (8, 'lower(o_clerk) = ...', 'Seq Scan',         1545, 480);

-- (b) Expression index: lưu sẵn giá trị lower(o_clerk) đã sắp xếp
CREATE INDEX idx_lab8_orders_lower_clerk ON public.orders (lower(o_clerk));
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE lower(o_clerk) = 'clerk#000000951';
-- ĐÁP ÁN: giờ là Bitmap Index Scan trên idx_lab8_orders_lower_clerk, ≈ 2–5 ms (nhanh hơn hàng trăm lần).
--   Hai cách sửa: (1) viết lại truy vấn để cột đứng 1 mình (o_clerk = 'Clerk#...'), hoặc
--   (2) tạo expression index khi buộc phải dùng hàm (vd tìm email không phân biệt hoa thường: lower(email)).

-- ---------------------------------------------------------------------
-- 8.5  Index giúp ORDER BY ... LIMIT
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders ORDER BY o_orderdate DESC LIMIT 10;
-- ĐÁP ÁN (chưa có index): Limit → Sort (top-N heapsort) → Seq Scan. Phải đọc hết 1,5 triệu dòng
--   (rows=1500000 ở Seq Scan) chỉ để giữ lại 10 dòng lớn nhất. ≈ 200 ms.
CREATE INDEX idx_lab8_orders_date ON public.orders (o_orderdate);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders ORDER BY o_orderdate DESC LIMIT 10;
-- ĐÁP ÁN (có index): Limit → Index Scan Backward using idx_lab8_orders_date. Không còn node Sort,
--   Buffers chỉ ~10–20 trang, ≈ 0,04–0,1 ms → nhanh hơn ~2.000–5.000 lần.
--   Vì sao: index ĐÃ sắp xếp theo o_orderdate. Đi ngược từ cuối index, lấy 10 mục đầu tiên là xong.
--   Đây là lý do "10 bài mới nhất", "10 đơn gần đây" trong app thật cần index trên cột thời gian.
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms) VALUES
 (8, '10 đơn mới nhất, chưa index', 'Sort + Seq Scan',      10, 221),
 (8, '10 đơn mới nhất, có index',   'Index Scan Backward', 10, 0.04);

-- ---------------------------------------------------------------------
-- 8.6  Cái giá của index: ghi chậm hơn
-- ---------------------------------------------------------------------
CREATE TABLE lab8.orders_copy (LIKE public.orders);
EXPLAIN (ANALYZE) INSERT INTO lab8.orders_copy SELECT * FROM public.orders WHERE o_orderkey <= 1200000;
TRUNCATE lab8.orders_copy;
CREATE INDEX ON lab8.orders_copy (o_custkey);
CREATE INDEX ON lab8.orders_copy (o_orderdate);
CREATE INDEX ON lab8.orders_copy (o_clerk);
EXPLAIN (ANALYZE) INSERT INTO lab8.orders_copy SELECT * FROM public.orders WHERE o_orderkey <= 1200000;
-- ĐÁP ÁN: nạp 300.000 dòng — không index ≈ 0,4 s; có 3 index ≈ 2,3–2,5 s → chậm hơn khoảng 5–7 lần
--   (Execution Time của node "Insert on orders_copy"). Mỗi dòng mới phải chèn vào 3 cây B-tree.
--   Kết luận: index đánh đổi tốc độ ĐỌC lấy tốc độ GHI + dung lượng. Chỉ tạo index cho cột mà
--   truy vấn thật sự lọc / sắp xếp / join thường xuyên và trả về ít dòng. Bảng ghi nhiều (log, sự kiện)
--   càng phải tiết kiệm index. "Index mọi cột cho chắc" làm mọi INSERT/UPDATE chậm đi mà đa số index không ai dùng.
DROP TABLE lab8.orders_copy;

-- ---------------------------------------------------------------------
-- 8.7  Đáp án tự kiểm tra Ngày 008
-- ---------------------------------------------------------------------
-- Q1. B-tree: cây cân bằng các khóa đã sắp xếp. Tìm 1 giá trị đi từ gốc xuống lá qua vài tầng (~3–4 tầng cho
--     1,5 triệu dòng) thay vì đọc hết bảng: độ phức tạp ~ log(n) thay vì n.
-- Q2. Giúp: =, <, <=, >, >=, BETWEEN, IN, LIKE 'abc%', ORDER BY / MIN / MAX.
--     Không giúp: hàm bọc cột (lower(col) = ...), LIKE '%abc', điều kiện trả về phần lớn bảng,
--     (và chỉ-theo-cột-sau của index nhiều cột — Ngày 009).
-- Q3. Khi bảng ghi (INSERT/UPDATE/DELETE) rất nhiều mà đọc ít; khi có quá nhiều index thừa; khi index ngốn RAM
--     làm dữ liệu nóng bị đẩy ra khỏi cache; khi index đánh vào cột có ít giá trị khác nhau.
-- Q4. KHÔNG. PostgreSQL chỉ tự tạo index cho PRIMARY KEY và UNIQUE, KHÔNG tự tạo cho cột khóa ngoại phía con.
--     Khi xóa 1 khách hàng, PostgreSQL phải kiểm tra bảng orders xem còn đơn nào của khách đó không →
--     không có index trên o_custkey thì Seq Scan cả bảng 1,5 triệu dòng cho MỖI khách bị xóa
--     (và tương tự khi dùng ON DELETE CASCADE). Quy tắc thực tế: cột khóa ngoại thường nên có index.
