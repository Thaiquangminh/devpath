-- =====================================================================
-- NGÀY 009 — COMPOSITE INDEX
-- =====================================================================
DROP INDEX IF EXISTS public.idx_lab8_orders_custkey, public.idx_lab8_orders_clerk,
      public.idx_lab8_orders_lower_clerk, public.idx_lab8_orders_date, public.idx_lab8_orders_cust_date,
      public.idx_lab8_orders_date_cust, public.idx_lab8_orders_status, public.idx_lab8_orders_cust_price,
      public.idx_lab8_orders_clerk_pattern, public.idx_lab8_orders_clerk_date, public.idx_lab8_orders_date_clerk;
ANALYZE public.orders;

-- ---------------------------------------------------------------------
-- 9.1  Baseline: chưa có index
-- ---------------------------------------------------------------------
-- QA
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 AND o_orderdate >= DATE '1994-01-01' AND o_orderdate < DATE '1996-01-01';
-- QB
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
-- QC
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-03-04';
-- QD
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 ORDER BY o_orderdate DESC LIMIT 3;
-- ĐÁP ÁN: cả 4 là Seq Scan (QD thêm Sort top-N), ≈ 110–190 ms, Buffers ≈ 28.000.
--   rows: QA 3 | QB 13 | QC ~1.900 | QD 3 (sau Limit).

-- ---------------------------------------------------------------------
-- 9.2  Index X = (o_custkey, o_orderdate)
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_orders_cust_date ON public.orders (o_custkey, o_orderdate);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 AND o_orderdate >= DATE '1994-01-01' AND o_orderdate < DATE '1996-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-03-04';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 ORDER BY o_orderdate DESC LIMIT 3;
-- ĐÁP ÁN (index X, cột "bằng" trước, cột "khoảng" sau):
--   QA  Index Scan using idx_lab8_orders_cust_date; Index Cond có CẢ 2 điều kiện; ≈ 0,05 ms.   → HƯỞNG LỢI NHIỀU NHẤT
--   QB  Bitmap (hoặc Index) Scan, Index Cond: o_custkey = 12346; ≈ 0,06 ms.                  → hưởng lợi (cột đầu)
--   QC  Không tra được theo cột sau. Có thể ra Seq Scan, hoặc Bitmap Index Scan phải QUÉT CẢ INDEX
--       (Buffers ≈ 4.000 trang chỉ riêng index) ≈ 40 ms — vẫn nhanh hơn Seq Scan (~150 ms) nhưng chậm gấp ~20 lần
--       so với index đúng thứ tự (xem 9.3).
--   QD  Limit → Index Scan Backward, KHÔNG có Sort; Index Cond: o_custkey = 12346; ≈ 0,03 ms.
--       Vì trong cùng 1 o_custkey, các mục đã sắp xếp theo o_orderdate; đi ngược lấy 3 mục đầu là xong.
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms, ghi_chu) VALUES
 (9, 'QA index X', 'Index Scan',                 3,    0.04, NULL),
 (9, 'QB index X', 'Bitmap Heap Scan',           13,   0.06, NULL),
 (9, 'QC index X', 'Bitmap Heap Scan (quét cả index)', 1894, 42, 'Buffers ~4.000 chỉ ở index'),
 (9, 'QD index X', 'Index Scan Backward, không Sort', 3, 0.03, NULL);

-- ---------------------------------------------------------------------
-- 9.3  Index Y = (o_orderdate, o_custkey)
-- ---------------------------------------------------------------------
DROP INDEX public.idx_lab8_orders_cust_date;
CREATE INDEX idx_lab8_orders_date_cust ON public.orders (o_orderdate, o_custkey);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 AND o_orderdate >= DATE '1994-01-01' AND o_orderdate < DATE '1996-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-03-04';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 ORDER BY o_orderdate DESC LIMIT 3;
-- ĐÁP ÁN (index Y, cột khoảng đứng trước):
--   QA  vẫn Index Scan, Index Cond có cả 2 điều kiện, NHƯNG Buffers ≈ 1.250 trang và ≈ 15 ms
--       (so với ≈ 0,04 ms ở index X → chậm khoảng 300 lần). Lý do: index sắp xếp theo ngày trước, nên PostgreSQL
--       phải đi qua TOÀN BỘ mục index của 2 năm (~400.000 mục) và dò o_custkey trong từng mục để tìm 3 dòng.
--   QB  Index Scan quét toàn bộ index (cột o_custkey không phải cột đầu) ≈ 25 ms; chậm hơn index X ~400 lần.
--   QC  Bitmap Index Scan hẹp, ≈ 2 ms → TỐT NHẤT (ở index X là ≈ 40 ms).
--   QD  Index Scan Backward theo ngày, lọc o_custkey dần dần cho đến khi đủ 3 dòng: Buffers ≈ 630, ≈ 3 ms.
--       Không có Sort nhưng phải đi qua hàng trăm nghìn mục thay vì 3 mục như index X (≈ 100 lần chậm hơn).
--   Tóm lại: index X hợp truy vấn "theo khách" (QA, QB, QD); index Y hợp truy vấn "theo ngày" (QC).
--   Nếu app của bạn chủ yếu hỏi theo khách → chọn X. Nếu chủ yếu thống kê theo khoảng ngày → chọn Y.
INSERT INTO lab8.plan_log (ngay, cau_hoi, node_chinh, so_dong, ms, ghi_chu) VALUES
 (9, 'QA index Y', 'Index Scan',          3,    15,   'Buffers ~1.250'),
 (9, 'QB index Y', 'Index Scan',          13,   26,   'quét cả index'),
 (9, 'QC index Y', 'Bitmap Heap Scan',    1894, 2.3,  NULL),
 (9, 'QD index Y', 'Index Scan Backward', 3,    3.1,  'Buffers ~630');

-- ---------------------------------------------------------------------
-- 9.4  Hai index đơn thay cho một index đôi?
-- ---------------------------------------------------------------------
DROP INDEX public.idx_lab8_orders_date_cust;
CREATE INDEX idx_lab8_orders_custkey ON public.orders (o_custkey);
CREATE INDEX idx_lab8_orders_date    ON public.orders (o_orderdate);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 AND o_orderdate >= DATE '1994-01-01' AND o_orderdate < DATE '1996-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 ORDER BY o_orderdate DESC LIMIT 3;
-- ĐÁP ÁN (2 index đơn):
--   QA  Bitmap Heap Scan dùng index o_custkey; điều kiện ngày chỉ là "Filter" áp lên 13 dòng ("Rows Removed by Filter: 10").
--       ≈ 0,06 ms — NGANG index đôi! Vì o_custkey đã lọc xuống còn 13 dòng, lọc thêm trên 13 dòng là không đáng kể.
--   QD  Limit → Sort → Bitmap Heap Scan: lấy 13 dòng của khách rồi sort 13 dòng, ≈ 0,08 ms. Cũng nhanh.
--   Kết luận cho dữ liệu này: khi cột đầu đã rất chọn lọc (13 dòng/khách), index đôi không hơn index đơn đáng kể.
--   Đừng kết luận "index đôi luôn tốt hơn" — hãy ĐO. Index đơn o_custkey còn dùng cho mọi truy vấn chỉ lọc theo khách.
-- QE (cột đầu lọc ít hơn: ~1.500 dòng/nhân viên):
DROP INDEX public.idx_lab8_orders_custkey;
DROP INDEX public.idx_lab8_orders_date;
-- (i) không index:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_clerk = 'Clerk#000000951' AND o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';
-- (ii) 1 index đơn trên o_clerk:
CREATE INDEX idx_lab8_orders_clerk ON public.orders (o_clerk);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_clerk = 'Clerk#000000951' AND o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';
-- (iii) 2 index đơn (o_clerk, o_orderdate):
CREATE INDEX idx_lab8_orders_date ON public.orders (o_orderdate);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_clerk = 'Clerk#000000951' AND o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';
DROP INDEX public.idx_lab8_orders_clerk;
DROP INDEX public.idx_lab8_orders_date;
-- (iv) index đôi (o_clerk, o_orderdate):
CREATE INDEX idx_lab8_orders_clerk_date ON public.orders (o_clerk, o_orderdate);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_clerk = 'Clerk#000000951' AND o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';
DROP INDEX public.idx_lab8_orders_clerk_date;
-- (v) index đôi (o_orderdate, o_clerk):
CREATE INDEX idx_lab8_orders_date_clerk ON public.orders (o_orderdate, o_clerk);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_clerk = 'Clerk#000000951' AND o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';
DROP INDEX public.idx_lab8_orders_date_clerk;
-- ĐÁP ÁN QE (30 dòng kết quả):
--   (i)   Seq Scan                                              ≈ 160–200 ms
--   (ii)  Bitmap Heap Scan theo o_clerk, đọc 1.545 dòng rồi lọc bỏ 1.515 dòng ("Rows Removed by Filter")   ≈ 2–6 ms
--   (iii) BitmapAnd của 2 Bitmap Index Scan (o_clerk ~1.545 mục, o_orderdate ~19.000 mục)                    ≈ 2–3 ms
--   (iv)  Bitmap Index Scan trên (o_clerk, o_orderdate): ĐÚNG 30 mục index, Index Cond có cả 2 điều kiện      ≈ 0,1 ms
--   (v)   Index Scan trên (o_orderdate, o_clerk) — vẫn tốt vì khoảng ngày chỉ 1 tháng                         ≈ 0,7 ms
--   Index đôi (iv) nhanh hơn (ii) và (iii) khoảng 20–60 lần. Lưu ý (iii) KHÔNG nhất thiết nhanh hơn (ii): BitmapAnd
--   phải duyệt cả ~19.000 mục của index ngày rồi mới "giao" với 1.545 mục của index nhân viên.
--   Khác với QA vì: ở QA cột đầu o_custkey chỉ để lại 13 dòng nên việc lọc thêm là rẻ; ở QE cột đầu o_clerk để lại
--   1.545 dòng nên phải lọc thêm cũng tốn công, và index đôi cho phép "nhảy thẳng" tới 30 dòng cần.
--   QUY TẮC: index đôi đáng tạo khi CỘT ĐẦU vẫn còn để lại NHIỀU dòng mà cột thứ hai thu hẹp mạnh; hoặc khi cần
--   ORDER BY ... LIMIT trong từng nhóm. Index (a, b) cũng phục vụ truy vấn chỉ theo a → không cần thêm index riêng cho a.

-- ---------------------------------------------------------------------
-- 9.5  Bài thiết kế CatHub
-- ---------------------------------------------------------------------
-- Baseline (chưa index trên posts ngoài khóa chính):
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE user_id = 777 AND status = 'published'
ORDER BY created_at DESC LIMIT 20;
EXPLAIN (ANALYZE, BUFFERS) SELECT COUNT(*) FROM lab8.posts WHERE user_id = 777 AND created_at >= TIMESTAMPTZ '2025-12-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden' ORDER BY created_at DESC LIMIT 50;
-- Baseline: cả 3 là Seq Scan (P1, P3 có thêm Sort); mỗi câu ≈ 30–60 ms, đọc cả ~9.700 trang.

-- P1 (+ P2): index đôi (user_id, created_at DESC)
CREATE INDEX idx_lab8_posts_user_created ON lab8.posts (user_id, created_at DESC);
VACUUM (ANALYZE) lab8.posts;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE user_id = 777 AND status = 'published'
ORDER BY created_at DESC LIMIT 20;
EXPLAIN (ANALYZE, BUFFERS) SELECT COUNT(*) FROM lab8.posts WHERE user_id = 777 AND created_at >= TIMESTAMPTZ '2025-12-01';
-- ĐÁP ÁN P1: (user_id, created_at DESC). Cột "bằng" (user_id) đứng trước, cột sắp xếp (created_at) đứng sau →
--   Limit → Index Scan, KHÔNG có Sort, ≈ 0,07 ms (so với ≈ 40 ms Seq Scan + Sort).
--   status KHÔNG đưa vào index: 'published' chiếm 90% nên không giúp thu hẹp; "Filter: status = 'published'" chỉ
--   áp lên vài dòng của 1 user. (Mỗi user có ~25 bài nên mọi thứ rất nhỏ.)
-- ĐÁP ÁN P2: DÙNG LẠI chính index của P1: Index Only Scan (sau VACUUM, Heap Fetches ≈ 0), ≈ 0,03 ms.
--   created_at dùng làm điều kiện khoảng ở cột thứ hai — đúng quy tắc "bằng trước, khoảng sau".
--   Không cần tạo thêm index cho P2.

-- P3: so sánh 3 phương án
-- (a) index chỉ trên status
CREATE INDEX idx_lab8_posts_status ON lab8.posts (status);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden' ORDER BY created_at DESC LIMIT 50;
DROP INDEX lab8.idx_lab8_posts_status;
-- (b) index chỉ trên created_at DESC
CREATE INDEX idx_lab8_posts_created ON lab8.posts (created_at DESC);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden' ORDER BY created_at DESC LIMIT 50;
DROP INDEX lab8.idx_lab8_posts_created;
-- (c) index đôi (status, created_at DESC)
CREATE INDEX idx_lab8_posts_status_created ON lab8.posts (status, created_at DESC);
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden' ORDER BY created_at DESC LIMIT 50;
DROP INDEX lab8.idx_lab8_posts_status_created;
-- (d) bonus: partial index (chỉ index các bài 'hidden')
CREATE INDEX idx_lab8_posts_hidden ON lab8.posts (created_at DESC) WHERE status = 'hidden';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab8.posts WHERE status = 'hidden' ORDER BY created_at DESC LIMIT 50;
SELECT pg_size_pretty(pg_relation_size('lab8.idx_lab8_posts_hidden')) AS partial_index_size,
       pg_size_pretty(pg_relation_size('lab8.posts_pkey'))            AS pk_size;
DROP INDEX lab8.idx_lab8_posts_hidden;
-- ĐÁP ÁN P3 (hidden ≈ 14.600 bài, ≈ 3% bảng):
--   (a) chỉ status:          Bitmap Heap Scan 14.600 dòng + Sort rồi mới Limit 50          ≈ 30–35 ms  (không hết việc sắp xếp)
--   (b) chỉ created_at DESC: Index Scan Backward, "Rows Removed by Filter" ≈ 1.700–1.900 (quét ngược ~1.900 mục
--                            mới gặp đủ 50 bài hidden)                                      ≈ 3–4 ms
--   (c) (status, created_at DESC): Index Cond status = 'hidden', không Filter, không Sort, đọc đúng 50 mục ≈ 0,15 ms  ← NÊN CHỌN
--   (d) partial index WHERE status = 'hidden': ≈ 0,1 ms và NHỎ HƠN rất nhiều (≈ 340 kB so với ≈ 11 MB của index khóa chính,
--       vì chỉ chứa ~14.600 mục thay vì 500.000).
--   Bài học: index trên cột ít giá trị (status) một mình gần như vô dụng (a), nhưng đặt status làm cột ĐẦU của
--   index đôi cùng cột sắp xếp thì rất mạnh (c). Nếu chỉ quan tâm đúng 1 giá trị hiếm (hidden, deleted) thì partial index (d) gọn nhất.
--   Chi phí: mỗi index phải bảo trì khi ghi. Bảng posts ghi nhiều → chỉ giữ (user_id, created_at DESC) và
--   (status, created_at DESC) hoặc partial nếu màn admin thật sự cần.

-- ---------------------------------------------------------------------
-- 9.6  ĐẦU RA NGÀY 009: quy tắc chọn thứ tự cột (mẫu — bạn viết bằng lời của bạn)
-- ---------------------------------------------------------------------
-- Quy tắc 1: Cột dùng điều kiện "=" đứng TRƯỚC, cột dùng điều kiện khoảng (>, <, BETWEEN) đứng SAU.
--            Sau cột khoảng, các cột còn lại trong index không thu hẹp được phạm vi quét nữa.
-- Quy tắc 2: Cột dùng ORDER BY đặt ngay SAU các cột "=" thì index trả dữ liệu đã sắp xếp, hết Sort,
--            và LIMIT dừng sớm (QD ở X: 0,03 ms; ở Y: 3 ms; không index: 110 ms).
-- Quy tắc 3: Index nhiều cột chỉ dùng hiệu quả khi truy vấn có điều kiện trên cột ĐẦU (tiền tố bên trái).
--            Truy vấn chỉ lọc cột sau (QC ở X) vẫn có thể quét cả index — chậm hơn index đúng thứ tự khoảng 20 lần.
-- Quy tắc 4: Cột nào xuất hiện một mình trong nhiều truy vấn nhất → đặt trước. Index (a, b) đã phục vụ truy vấn theo a,
--            không cần thêm index riêng cho a.
-- Quy tắc 5: Index đôi chỉ đáng tạo khi cột đầu còn để lại nhiều dòng (QE: 1.545 dòng → 30 dòng), hoặc khi cần ORDER BY ... LIMIT.
--            Khi cột đầu đã rất chọn lọc (QA: 13 dòng) thì index đơn là đủ. ĐO trước khi thêm.
