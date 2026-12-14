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
-- ĐÁP ÁN: (a) OFFSET 1.000.000: Index Scan chạy qua 1.000.020 mục (rows=1000020 ở node Index Scan) rồi bỏ 1.000.000 dòng đầu; Buffers
--   gần 1.000.000 (vì mỗi mục nhảy vào bảng), thời gian ~1,5 giây, và càng sâu càng chậm. (b) Keyset: Index Scan using
--   idx_lab13_orders_date_key, nhảy thẳng đến (1996-06-01, 0) rồi đọc đúng 20 mục, Buffers ≈ 23 trang, ~0,1 ms → nhanh hơn
--   khoảng 15.000 lần và KHÔNG đổi theo độ sâu.
--   (c) Không nhảy thẳng đến trang số k được, chỉ đi tiếp/lùi (hợp "tải thêm" / cuộn vô hạn / API cursor); cần client giữ giá trị
--   cuối của trang trước; cột sắp xếp phải có index. (d) Nhiều đơn cùng ngày; nếu chỉ sắp theo ngày thì thứ tự giữa các đơn trùng
--   ngày không cố định và trang sau có thể trùng/bỏ sót dòng. Thêm o_orderkey (duy nhất) làm "chốt" để thứ tự xác định.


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
-- ĐÁP ÁN: (a) EXISTS và IN cho CÙNG một plan: Hash Join nối customer với kết quả của HashAggregate trên orders (planner gom các o_custkey
--   khác nhau của đơn tháng 3/1995 rồi nối, tương đương Semi Join: mỗi khách chỉ cần có 1 đơn). JOIN + DISTINCT ra plan khác
--   (Merge Join + Sort) nhưng cùng bậc thời gian (~35–65 ms) và cùng kết quả (17.795 khách). Bản PostgreSQL hiện đại coi EXISTS và IN
--   gần như tương đương về tốc độ; chọn EXISTS cho rõ ý và an toàn, đừng chọn JOIN + DISTINCT chỉ để "lọc" (dễ nhân bản dòng).
--   (b) NOT EXISTS → Anti Join (Hash Right Anti Join): nhanh và đúng (~60 ms). NOT IN → "Filter: NOT (hashed SubPlan 1)" (nếu danh sách con vừa work_mem) hoặc SubPlan
--   thường (chậm khủng khiếp nếu không vừa). Ở đây hai count bằng nhau vì o_custkey không NULL, nhưng không nên dựa vào may mắn đó.
--   (c) NOT IN trả về RỖNG (0 dòng), còn NOT EXISTS trả về 2 và 3 (đúng). Lý do: id NOT IN (1, NULL) mở ra thành id <> 1 AND id <> NULL;
--   "id <> NULL" là chưa biết (NULL), nên cả biểu thức không bao giờ là TRUE → không dòng nào được chọn. Quy tắc: dùng NOT EXISTS,
--   hoặc đảm bảo danh sách con không có NULL (WHERE a_id IS NOT NULL).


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
-- ĐÁP ÁN: Cách 1 chỉ vài ms đến vài chục ms (2000 lần tra index nằm sẵn trong RAM, mỗi lần chỉ vài µs); Cách 2 ≈ 2000 x ~1–2 ms ≈ 2.000–4.000 ms
--   (pg_sleep(0.001) thực tế ngủ ~1–2 ms mỗi lần); Cách 3 ≈ 2–5 ms. (a) N+1 có mạng chậm hơn một truy vấn hàng nghìn lần
--   (ví dụ 4.100 ms so với 3 ms). (b) Mạng chiếm ~99% thời gian của N+1: từng truy vấn không chậm, chính SỐ VÒNG đi về mới tốn. Với RDS ở xa (5–20 ms mỗi vòng), 2000 vòng sẽ là 10–40 giây.
--   (c) EF Core: lazy loading (đụng vào thuộc tính liên quan trong vòng foreach), hoặc gọi repository trong vòng lặp. Tránh: Include() /
--   ThenInclude() hoặc Select() ra DTO để đẩy thành một truy vấn JOIN; hoặc lấy danh sách Id trước rồi một truy vấn WHERE Id IN (...).
--   Cách phát hiện: bật log SQL, thấy cùng một mẫu truy vấn lặp hàng trăm lần liên tiếp.


-- ---------------------------------------------------------------------
-- 13.4  Covering index và Index Only Scan
-- ---------------------------------------------------------------------
VACUUM (ANALYZE) public.orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_totalprice FROM public.orders WHERE o_custkey = 12346;
-- Trả lời: node là gì? có phải Index Only Scan không? Vì sao (o_totalprice không có trong idx_lab13_orders_custkey)?

CREATE INDEX idx_lab13_orders_cust_cover ON public.orders (o_custkey) INCLUDE (o_totalprice);
VACUUM (ANALYZE) public.orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT o_totalprice FROM public.orders WHERE o_custkey = 12346;
-- Trả lời: node bây giờ là gì? Heap Fetches bằng bao nhiêu? Buffers giảm bao nhiêu so với trước? Chạy SELECT * thì sao, và vì sao?
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM public.orders WHERE o_custkey = 12346;
-- Trả lời: nhược điểm của covering index là gì (gợi ý: kích thước index và chi phí ghi)?
-- ĐÁP ÁN: Trước: Index Scan (hoặc Bitmap Heap Scan) using idx_lab13_orders_custkey vì o_totalprice không nằm trong index → phải
--   vào bảng lấy, Buffers ≈ 18 trang (3 trang index + 15 trang bảng). Sau khi tạo index có INCLUDE và VACUUM: Index Only Scan using
--   idx_lab13_orders_cust_cover, Heap Fetches: 0, Buffers chỉ ≈ 4 trang (chỉ đọc index). SELECT * vẫn phải vào bảng
--   (Index Scan/Bitmap Heap Scan) vì index không chứa các cột còn lại. Nhược điểm: index to hơn (chứa thêm cột), mỗi INSERT/UPDATE
--   ghi thêm cột đó vào index, nên chỉ dùng cho truy vấn quan trọng và hay chạy, đừng INCLUDE cả bảng.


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
-- ĐÁP ÁN:
--   S1: Seq Scan (~150 ms). Nguyên nhân: hàm date_trunc bọc quanh cột nên index o_orderdate (nếu có) không dùng được ("sargable").
--       Sửa: viết lại thành khoảng  WHERE o_orderdate >= '1995-03-01' AND o_orderdate < '1995-04-01'  và có index o_orderdate
--       (CREATE INDEX idx_lab13_orders_date ON public.orders (o_orderdate)). Sau sửa (chỉ cần count): Index Only Scan ≈ 2 ms; nếu
--       SELECT * thì Bitmap Heap Scan ≈ 15–30 ms vì vẫn phải đọc ~19.600 dòng ở bảng.
--   S2: Seq Scan. Nguyên nhân: ép kiểu CỘT (o_custkey::text) làm index trên o_custkey vô dụng. Sửa: so sánh với hằng đúng kiểu,
--       WHERE o_custkey = 12346  → Index Scan / Index Only Scan ≈ 0,02–0,05 ms. Bài học: ép kiểu hằng số, đừng ép kiểu cột.
--   S3: Seq Scan + top-N heapsort (~400 ms ở máy mình, vì còn phải sắp xếp). Nguyên nhân: không có index theo o_totalprice. Sửa: CREATE INDEX idx_lab13_orders_price
--       ON public.orders (o_totalprice); → Index Scan Backward + Limit, không Sort, chỉ đọc 10 mục (≈13 trang), ≈ 0,06 ms.
--   S4: Seq Scan (~150 ms), ~49% bảng là 'F' (730.455 dòng). KHÔNG sửa được bằng index: truy vấn phải đếm gần nửa bảng; có index thì planner vẫn
--       Seq Scan hoặc Index Only Scan chậm tương đương. Hướng xử lý khác: nếu chỉ cần con số xấp xỉ thì dùng thống kê
--       (pg_class.reltuples x tỉ lệ most_common_freqs); nếu cần chính xác thường xuyên thì bảng tổng hợp đếm sẵn (cập nhật bằng
--       trigger hoặc job), hoặc hỏi lại nghiệp vụ có cần số tức thời không. Bài học: biết khi nào KHÔNG thêm index.
-- Chạy thử các bản sửa để xác nhận:
CREATE INDEX idx_lab13_orders_date ON public.orders (o_orderdate);
CREATE INDEX idx_lab13_orders_price ON public.orders (o_totalprice);
ANALYZE public.orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM public.orders WHERE o_orderdate >= '1995-03-01' AND o_orderdate < '1995-04-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM public.orders WHERE o_custkey = 12346;
EXPLAIN (ANALYZE, BUFFERS) SELECT o_orderkey, o_totalprice FROM public.orders ORDER BY o_totalprice DESC LIMIT 10;
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM public.orders WHERE o_orderstatus = 'F';


-- ---------------------------------------------------------------------
-- ĐẦU RA NGÀY 013: viết CHECKLIST CHẨN ĐOÁN TRUY VẤN CHẬM của bạn (6–8 dòng, theo thứ tự nên kiểm tra),
-- mỗi dòng kèm 1 ví dụ bạn VỪA ĐO trong 13.1–13.5.
-- ---------------------------------------------------------------------
-- 1. ...
-- 2. ...
-- ĐÁP ÁN MẪU:
--   1. Chạy EXPLAIN (ANALYZE, BUFFERS), đọc từ node sâu nhất, nhân loops (11.2, 11.7).
--   2. Có Seq Scan trên bảng lớn mà chỉ lấy ít dòng? → thiếu index hoặc điều kiện không dùng được index (S3: thêm index orders(o_totalprice)).
--   3. Điều kiện có "sargable" không: không bọc hàm/ép kiểu quanh cột (S1 date_trunc, S2 ::text), nối chuỗi LIKE '%x'.
--   4. Thứ tự cột trong composite index đúng chưa: bằng trước, khoảng sau (Ngày 009); khóa ngoại dùng để join đã có index chưa (12.2).
--   5. rows ước lượng lệch rows thật nhiều? → ANALYZE, CREATE STATISTICS cho cột tương quan (11.5).
--   6. Phân trang sâu thì dùng keyset thay vì OFFSET (13.1); NOT EXISTS thay NOT IN (13.2).
--   7. Nhiều truy vấn nhỏ lặp lại → N+1, gộp thành một truy vấn JOIN/IN/GROUP BY (13.3).
--   8. Vẫn chậm và index không giúp (S4)? → đổi cách làm: bảng tổng hợp, cache, số xấp xỉ, hỏi lại nghiệp vụ.


-- =====================================================================
-- DỌN DẸP (chạy khi học xong)
-- =====================================================================
-- DROP INDEX IF EXISTS public.idx_lab13_orders_custkey, public.idx_lab13_orders_date_key, public.idx_lab13_orders_cust_cover,
--                      public.idx_lab13_orders_date, public.idx_lab13_orders_price, public.idx_lab12_orders_custkey, public.idx_lab11_orders_custkey;
-- RESET max_parallel_workers_per_gather;  RESET jit;
-- DROP SCHEMA lab11 CASCADE;  DROP SCHEMA lab12 CASCADE;  DROP SCHEMA lab13 CASCADE;
