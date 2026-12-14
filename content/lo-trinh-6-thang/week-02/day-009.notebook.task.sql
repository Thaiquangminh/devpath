-- =====================================================================
-- NGÀY 009 — COMPOSITE INDEX (INDEX NHIỀU CỘT)
-- =====================================================================
-- Dọn MỌI index của lab trên orders, bắt đầu lại từ trạng thái "chưa có index":
DROP INDEX IF EXISTS public.idx_lab8_orders_custkey, public.idx_lab8_orders_clerk,
      public.idx_lab8_orders_lower_clerk, public.idx_lab8_orders_date, public.idx_lab8_orders_cust_date,
      public.idx_lab8_orders_date_cust, public.idx_lab8_orders_status, public.idx_lab8_orders_cust_price,
      public.idx_lab8_orders_clerk_pattern, public.idx_lab8_orders_clerk_date, public.idx_lab8_orders_date_clerk;
ANALYZE public.orders;

-- 4 truy vấn thử (giống cách một app CatHub "xem đơn / xem bài của 1 người"):
--   QA  khách 12346 VÀ đơn đặt trong 2 năm 1994–1995          (lọc 2 cột)
--   QB  khách 12346                                            (chỉ cột đầu)
--   QC  đơn đặt trong 3 ngày 1995-03-01 .. 1995-03-03          (chỉ cột sau)
--   QD  3 đơn MỚI NHẤT của khách 12346                         (lọc + sắp xếp + LIMIT)
-- Copy 4 câu này ra, dán lại nhiều lần mỗi lần đổi index:
--   QA: EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
--        WHERE o_custkey = 12346 AND o_orderdate >= DATE '1994-01-01' AND o_orderdate < DATE '1996-01-01';
--   QB: EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
--   QC: EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
--        WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-03-04';
--   QD: EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
--        WHERE o_custkey = 12346 ORDER BY o_orderdate DESC LIMIT 3;

-- ---------------------------------------------------------------------
-- 9.1  Baseline: chưa có index nào (chạy cả 4 câu)
-- ---------------------------------------------------------------------
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 AND o_orderdate >= DATE '1994-01-01' AND o_orderdate < DATE '1996-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders WHERE o_custkey = 12346;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-03-04';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
 WHERE o_custkey = 12346 ORDER BY o_orderdate DESC LIMIT 3;
-- Ghi vào plan_log 4 dòng (ngay = 9, 'QA không index', ...).

-- ---------------------------------------------------------------------
-- 9.2  Index X = (o_custkey, o_orderdate)  — cột "bằng" đứng trước, cột "khoảng/sắp xếp" đứng sau
-- ---------------------------------------------------------------------
CREATE INDEX idx_lab8_orders_cust_date ON public.orders (o_custkey, o_orderdate);
-- DỰ ĐOÁN trước khi chạy: câu nào trong QA, QB, QC, QD dùng được index X? Câu nào Seq Scan?
-- Trả lời: ...
-- Chạy lại cả 4 câu (copy từ trên). Ghi vào plan_log. Đặc biệt xem QD: có node Sort không?

-- ---------------------------------------------------------------------
-- 9.3  Index Y = (o_orderdate, o_custkey)  — đổi thứ tự cột, CÙNG 2 cột
-- ---------------------------------------------------------------------
DROP INDEX public.idx_lab8_orders_cust_date;
CREATE INDEX idx_lab8_orders_date_cust ON public.orders (o_orderdate, o_custkey);
-- DỰ ĐOÁN: lần này câu nào hưởng lợi, câu nào mất? QA có nhanh bằng lúc dùng index X không?
-- Trả lời: ...
-- Chạy lại cả 4 câu. Ghi vào plan_log.
-- Gợi ý quan sát: trong QA, so "Buffers: shared hit" và "actual rows" của node Index Scan giữa X và Y.
--   Index Y phải đi qua bao nhiêu mục của index để tìm đủ 13 dòng khớp?

-- ---------------------------------------------------------------------
-- 9.4  Hai index đơn thay cho một index đôi? (ĐO rồi mới kết luận)
-- ---------------------------------------------------------------------
DROP INDEX public.idx_lab8_orders_date_cust;
CREATE INDEX idx_lab8_orders_custkey ON public.orders (o_custkey);
CREATE INDEX idx_lab8_orders_date    ON public.orders (o_orderdate);
-- Chạy QA và QD. Quan sát: PostgreSQL dùng index nào? QD có node Sort không?
-- Trả lời: với QA, 2 index đơn có chậm hơn index đôi (o_custkey, o_orderdate) không? Vì sao
--          (gợi ý: mỗi khách chỉ có khoảng 13 đơn — sau khi lọc theo o_custkey còn lại bao nhiêu dòng để lọc tiếp?)

-- Một tình huống khác, cột đầu LỌC ÍT HƠN: QE = đơn của 1 nhân viên (o_clerk, ~1.500 đơn/người) trong 1 tháng.
--   QE: EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.orders
--        WHERE o_clerk = 'Clerk#000000951' AND o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';
-- Đo QE lần lượt với 5 cấu hình (xóa cấu hình cũ trước khi tạo cấu hình mới), ghi vào plan_log:
--   (i)   không có index nào
--   (ii)  1 index đơn trên o_clerk
--   (iii) 2 index đơn: o_clerk và o_orderdate           → xem có "BitmapAnd" không
--   (iv)  1 index đôi (o_clerk, o_orderdate)
--   (v)   1 index đôi (o_orderdate, o_clerk)
-- TODO: viết các lệnh CREATE INDEX / DROP INDEX (đặt tên idx_lab8_orders_clerk, idx_lab8_orders_date,
--       idx_lab8_orders_clerk_date, idx_lab8_orders_date_clerk).
-- Trả lời: cấu hình nào nhanh nhất? Index đôi hơn 2 index đơn ở QE bao nhiêu lần, và vì sao khác với kết luận ở QA?
-- Rút ra: khi nào index đôi THẬT SỰ đáng tạo? ...

-- ---------------------------------------------------------------------
-- 9.5  Bài thiết kế cho CatHub (bảng lab8.posts đã tạo ở Phần 0)
-- ---------------------------------------------------------------------
-- Cột: id, user_id, created_at, status ('published' 90% | 'draft' 7% | 'hidden' 2,9% | 'deleted' 0,1%), caption.
-- Dữ liệu trải từ 2024-01-01 đến 2025-12-31.

-- 3 truy vấn của app. Với MỖI truy vấn, viết CREATE INDEX tốt nhất bạn nghĩ ra (đừng tạo thừa).
--   P1  trang cá nhân: 20 bài MỚI NHẤT của user 777, chỉ bài published
--       SELECT * FROM lab8.posts WHERE user_id = 777 AND status = 'published'
--       ORDER BY created_at DESC LIMIT 20;
--   P2  đếm số bài của user 777 từ 2025-12-01 trở đi
--       SELECT COUNT(*) FROM lab8.posts WHERE user_id = 777 AND created_at >= TIMESTAMPTZ '2025-12-01';
--   P3  admin: các bài đang 'hidden' mới nhất toàn hệ thống
--       SELECT * FROM lab8.posts WHERE status = 'hidden' ORDER BY created_at DESC LIMIT 50;
-- TODO P1: CREATE INDEX ... ;   (cột nào đứng trước? status có nên nằm trong index không?)
-- TODO P2: ...  (có thể dùng lại index của P1 không?)
-- TODO P3: ...  (thử 3 phương án và so sánh: (a) index chỉ trên status; (b) index chỉ trên created_at DESC;
--          (c) index đôi (status, created_at DESC). Bonus: biết "partial index" (index có WHERE) không? Thử:
--          CREATE INDEX ... ON lab8.posts (created_at DESC) WHERE status = 'hidden';)
-- Với mỗi index: chạy EXPLAIN (ANALYZE, BUFFERS) trước và sau, ghi vào plan_log.

-- ---------------------------------------------------------------------
-- 9.6  Đầu ra Ngày 009: quy tắc chọn thứ tự cột (viết bằng lời của bạn, 4–6 dòng)
-- ---------------------------------------------------------------------
-- Quy tắc 1 (cột điều kiện "=" so với cột điều kiện khoảng): ...
-- Quy tắc 2 (cột dùng để ORDER BY): ...
-- Quy tắc 3 (truy vấn chỉ lọc cột đứng sau): ...
-- Quy tắc 4 (1 index đôi hay 2 index đơn): ...
