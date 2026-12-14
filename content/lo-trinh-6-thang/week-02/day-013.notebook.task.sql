-- =====================================================================
-- NGÀY 013 — TỐI ƯU TRUY VẤN THỰC TẾ
-- =====================================================================
-- ---------------------------------------------------------------------

-- 13.0 Chuẩn bị
SET max_parallel_workers_per_gather = 0;
SET jit = off;
DROP INDEX IF EXISTS public.idx_lab12_orders_custkey;
CREATE INDEX idx_lab13_orders_custkey ON public.orders (o_custkey);
CREATE INDEX idx_lab13_orders_date_key ON public.orders (o_orderdate, o_orderkey);
ANALYZE public.orders;


-- ---------------------------------------------------------------------
-- 13.1  Phân trang: OFFSET so với keyset
-- ---------------------------------------------------------------------
-- Giả sử người dùng nhảy tới "trang sâu": các đơn xếp theo (o_orderdate, o_orderkey), bắt đầu từ sau ngày 1996-06-01.
-- Vị trí "1996-06-01" nằm cách đầu danh sách khoảng 1.000.000 đơn (kiểm tra: SELECT count(*) FROM public.orders WHERE o_orderdate <= '1996-06-01').
-- (a) OFFSET: nhảy qua 1.000.000 dòng đầu
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_orderkey, o_orderdate, o_totalprice FROM public.orders
ORDER BY o_orderdate, o_orderkey OFFSET 1000000 LIMIT 20;
-- (b) KEYSET: trang đầu tiên sau ngày đó, so sánh theo cặp (ngày, mã đơn)
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_orderkey, o_orderdate, o_totalprice FROM public.orders
WHERE (o_orderdate, o_orderkey) > ('1996-06-01', 0)
ORDER BY o_orderdate, o_orderkey LIMIT 20;
-- Trả lời: (a) OFFSET: Buffers và thời gian? Bao nhiêu dòng bị đọc rồi vứt (xem rows trong node Index Scan)?
--          (b) KEYSET: Buffers và thời gian? So với (a) nhanh hơn bao nhiêu lần? (c) Nhược điểm của keyset là gì?
--          (d) vì sao cần thêm o_orderkey vào ORDER BY (nhiều đơn cùng ngày thì sao)?


-- ---------------------------------------------------------------------
-- 13.2  EXISTS, IN và cái bẫy NOT IN
-- ---------------------------------------------------------------------
-- (a) Khách có ít nhất một đơn trong tháng 3/1995: ba cách viết cho cùng một kết quả.
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.customer c
WHERE EXISTS (SELECT 1 FROM public.orders o WHERE o.o_custkey = c.c_custkey AND o.o_orderdate >= '1995-03-01' AND o.o_orderdate < '1995-04-01');

EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.customer c
WHERE c.c_custkey IN (SELECT o.o_custkey FROM public.orders o WHERE o.o_orderdate >= '1995-03-01' AND o.o_orderdate < '1995-04-01');

EXPLAIN (ANALYZE, BUFFERS)
SELECT count(DISTINCT c.c_custkey) FROM public.customer c
JOIN public.orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderdate >= '1995-03-01' AND o.o_orderdate < '1995-04-01';
-- Trả lời: ba plan giống nhau hay khác? Planner có biến EXISTS / IN thành một dạng join không (xem node Hash Join / Semi Join / HashAggregate)?
--          Câu nào ngắn gọn và an toàn nhất?

-- (b) Khách KHÔNG có đơn nào trong tháng 3/1995
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.customer c
WHERE NOT EXISTS (SELECT 1 FROM public.orders o WHERE o.o_custkey = c.c_custkey AND o.o_orderdate >= '1995-03-01' AND o.o_orderdate < '1995-04-01');

EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.customer c
WHERE c.c_custkey NOT IN (SELECT o.o_custkey FROM public.orders o WHERE o.o_orderdate >= '1995-03-01' AND o.o_orderdate < '1995-04-01');
-- Trả lời: node join của NOT EXISTS là gì (Anti Join)? NOT IN dùng gì (hashed SubPlan)? Hai con số count có bằng nhau không (ở đây o_custkey không NULL)?

-- (c) Cái bẫy NULL: bảng nhỏ để thấy rõ
CREATE TABLE lab13.a (id int);
CREATE TABLE lab13.b (a_id int);
INSERT INTO lab13.a VALUES (1), (2), (3);
INSERT INTO lab13.b VALUES (1), (NULL);
SELECT * FROM lab13.a WHERE id NOT IN (SELECT a_id FROM lab13.b);
SELECT * FROM lab13.a a WHERE NOT EXISTS (SELECT 1 FROM lab13.b b WHERE b.a_id = a.id);
-- DỰ ĐOÁN trước khi chạy: hai câu cuối cho kết quả giống hay khác nhau? Mỗi câu ra những dòng nào?
-- Trả lời: giải thích vì sao.


-- ---------------------------------------------------------------------
-- 13.3  N+1: nhiều truy vấn nhỏ so với một truy vấn lớn
-- ---------------------------------------------------------------------
CREATE TABLE lab13.timing (cach text, ms numeric);

-- Chạy CẢ KHỐI DO này một lần (bôi đen cả khối rồi Ctrl+Enter):
DO $$
DECLARE t0 timestamp; k int; n int;
BEGIN
  -- Cách 1: N+1, đếm số đơn của TỪNG khách trong 2000 khách đầu bằng 2000 truy vấn riêng
  t0 := clock_timestamp();
  FOR k IN 1..2000 LOOP
    SELECT count(*) INTO n FROM public.orders WHERE o_custkey = k;
  END LOOP;
  INSERT INTO lab13.timing VALUES ('N+1: 2000 truy van rieng, khong tinh mang', extract(epoch FROM clock_timestamp() - t0) * 1000);

  -- Cách 2: như cách 1 nhưng giả lập độ trễ mạng 1 ms mỗi vòng (database ở xa như RDS còn lớn hơn)
  t0 := clock_timestamp();
  FOR k IN 1..2000 LOOP
    SELECT count(*) INTO n FROM public.orders WHERE o_custkey = k;
    PERFORM pg_sleep(0.001);
  END LOOP;
  INSERT INTO lab13.timing VALUES ('N+1 + 1 ms mang moi vong', extract(epoch FROM clock_timestamp() - t0) * 1000);

  -- Cách 3: MỘT truy vấn GROUP BY lấy hết, cộng 1 ms mạng một lần duy nhất
  t0 := clock_timestamp();
  PERFORM o_custkey, count(*) FROM public.orders WHERE o_custkey BETWEEN 1 AND 2000 GROUP BY o_custkey;
  PERFORM pg_sleep(0.001);
  INSERT INTO lab13.timing VALUES ('1 truy van GROUP BY + 1 ms mang', extract(epoch FROM clock_timestamp() - t0) * 1000);
END $$;

SELECT cach, round(ms, 1) AS ms FROM lab13.timing ORDER BY ms DESC;
-- Trả lời: (a) tỉ lệ chậm giữa N+1 có mạng và một truy vấn là bao nhiêu? (b) mạng chiếm bao nhiêu phần của N+1?
--          (c) trong code .NET (EF Core), N+1 hay xuất hiện ở đâu (gợi ý: lazy loading, vòng foreach gọi truy vấn)? Cách tránh?


-- ---------------------------------------------------------------------
-- 13.4  Covering index và Index Only Scan
-- ---------------------------------------------------------------------
VACUUM (ANALYZE) public.orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_totalprice FROM public.orders WHERE o_custkey = 12346;
-- Trả lời: node là gì? có phải Index Only Scan không? Vì sao (o_totalprice không có trong idx_lab13_orders_custkey)?

-- TODO: tạo index idx_lab13_orders_cust_cover trên o_custkey có INCLUDE (o_totalprice), VACUUM (ANALYZE) bảng, chạy lại truy vấn trên.
-- Trả lời: node bây giờ là gì? Heap Fetches bằng bao nhiêu? Buffers giảm bao nhiêu so với trước? Chạy SELECT * thì sao, và vì sao?
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM public.orders WHERE o_custkey = 12346;
-- Trả lời: nhược điểm của covering index là gì (gợi ý: kích thước index và chi phí ghi)?


-- ---------------------------------------------------------------------
-- 13.5  PHÒNG KHÁM TRUY VẤN CHẬM
-- ---------------------------------------------------------------------
-- Mỗi truy vấn dưới đây "đang chậm". Với mỗi truy vấn: (1) EXPLAIN (ANALYZE, BUFFERS) ghi node và thời gian, (2) chẩn đoán nguyên
-- nhân theo checklist, (3) sửa, (4) chạy lại ghi thời gian mới. Truy vấn S4 là cái bẫy: hãy xem bạn có nhận ra không.

-- S1: đơn hàng tháng 3/1995
SELECT count(*) FROM public.orders WHERE date_trunc('month', o_orderdate) = DATE '1995-03-01';
-- S2: đơn của khách 12346
SELECT count(*) FROM public.orders WHERE o_custkey::text = '12346';
-- S3: 10 đơn có giá trị cao nhất
SELECT o_orderkey, o_totalprice FROM public.orders ORDER BY o_totalprice DESC LIMIT 10;
-- S4: đếm đơn có trạng thái 'F'
SELECT count(*) FROM public.orders WHERE o_orderstatus = 'F';
-- Ghi vào đây cho từng S1..S4:  node ban đầu ... | nguyên nhân ... | cách sửa ... | node và thời gian sau khi sửa ...


-- ---------------------------------------------------------------------
-- ĐẦU RA NGÀY 013: viết CHECKLIST CHẨN ĐOÁN TRUY VẤN CHẬM của bạn (6–8 dòng, theo thứ tự nên kiểm tra),
-- mỗi dòng kèm 1 ví dụ bạn VỪA ĐO trong 13.1–13.5.
-- ---------------------------------------------------------------------
-- 1. ...
-- 2. ...


-- =====================================================================
-- DỌN DẸP (chạy khi học xong)
-- =====================================================================
-- DROP INDEX IF EXISTS public.idx_lab13_orders_custkey, public.idx_lab13_orders_date_key, public.idx_lab13_orders_cust_cover,
--                      public.idx_lab13_orders_date, public.idx_lab13_orders_price, public.idx_lab12_orders_custkey, public.idx_lab11_orders_custkey;
-- RESET max_parallel_workers_per_gather;  RESET jit;
-- DROP SCHEMA lab11 CASCADE;  DROP SCHEMA lab12 CASCADE;  DROP SCHEMA lab13 CASCADE;
