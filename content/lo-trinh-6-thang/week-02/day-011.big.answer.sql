-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 011 — EXPLAIN ANALYZE: ĐỌC PLAN VÀ TÌM NÚT THẮT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết phân tích một query plan thành lời.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Mỗi bài có một plan để đọc. Ghi lại nút tốn thời gian nhất, rows ước lượng vs thực tế, và đề xuất cải thiện. Dùng bản sao lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer, lab.lineitem;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
CREATE TABLE lab.lineitem AS SELECT * FROM public.lineitem;
ANALYZE lab.orders; ANALYZE lab.customer; ANALYZE lab.lineitem;
SET search_path = lab, public;

SELECT 'region' AS bang, COUNT(*) AS so_dong FROM region   UNION ALL
SELECT 'nation',         COUNT(*)            FROM nation   UNION ALL
SELECT 'supplier',       COUNT(*)            FROM supplier UNION ALL
SELECT 'customer',       COUNT(*)            FROM customer UNION ALL
SELECT 'part',           COUNT(*)            FROM part     UNION ALL
SELECT 'partsupp',       COUNT(*)            FROM partsupp UNION ALL
SELECT 'orders',         COUNT(*)            FROM orders   UNION ALL
SELECT 'lineitem',       COUNT(*)            FROM lineitem;


-- =====================================================================
-- PHẦN 1 — VÍ DỤ MẪU (đọc hiểu, đã có lời giải) (15 phút)
-- Chạy từng câu, đọc kết quả và phần giải thích. Đây là khuôn mẫu cho các phần sau.
-- =====================================================================

-- Ví dụ 1:
-- Chạy EXPLAIN (không ANALYZE) và EXPLAIN ANALYZE cho SELECT count(*) FROM lab.orders. Khác nhau điểm gì?
EXPLAIN SELECT count(*) FROM lab.orders;
EXPLAIN ANALYZE SELECT count(*) FROM lab.orders;
-- Giải thích: EXPLAIN chỉ ước lượng; ANALYZE thực sự chạy và đo thời gian.

-- Ví dụ 2:
-- Thêm BUFFERS: EXPLAIN (ANALYZE, BUFFERS) và đọc shared hit / read.
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM lab.orders;
-- Giải thích: hit = lấy từ cache; read = đọc từ đĩa/OS cache.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Đọc plan JOIN orders-customer: nút nào là cha, nút nào là con? Mô tả bằng comment.
EXPLAIN (ANALYZE) SELECT c.c_name, count(*) FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey GROUP BY c.c_name ORDER BY 2 DESC LIMIT 10;
-- Giải thích: Đọc từ nút trong cùng ra ngoài.

-- Bài 2.2
-- Xem Join type: truy vấn join nhỏ (một khách) so với join lớn (toàn bộ). Loại join là gì?
EXPLAIN SELECT * FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey = 1;
EXPLAIN SELECT * FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey;
-- Giải thích: Nested Loop khi ít dòng; Hash Join/Merge Join khi nhiều.

-- Bài 2.3
-- Sort: EXPLAIN ANALYZE ORDER BY o_totalprice DESC (không LIMIT). Sort Method là gì, dùng bao nhiêu bộ nhớ?
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab.orders ORDER BY o_totalprice DESC;
-- Giải thích: quicksort (bộ nhớ) hay external merge (ra đĩa) phụ thuộc work_mem.

-- Bài 2.4
-- Ảnh hưởng của work_mem: SET work_mem = '64kB' rồi chạy lại Sort ở trên, so sánh Sort Method.
SET work_mem = '64kB';
EXPLAIN (ANALYZE) SELECT * FROM lab.orders ORDER BY o_totalprice DESC;
RESET work_mem;
-- Giải thích: Sort tràn ra đĩa chậm hơn đáng kể.

-- Bài 2.5
-- Aggregate: so sánh HashAggregate và GroupAggregate cho GROUP BY o_custkey.
EXPLAIN ANALYZE SELECT o_custkey, sum(o_totalprice) FROM lab.orders GROUP BY o_custkey;
SET enable_hashagg = off;
EXPLAIN ANALYZE SELECT o_custkey, sum(o_totalprice) FROM lab.orders GROUP BY o_custkey;
RESET enable_hashagg;

-- Bài 2.6
-- Loops: giải thích "loops=" và vì sao thời gian hiển thị là trung bình mỗi vòng, thử với Nested Loop.
CREATE INDEX idx_l_ok ON lab.lineitem (l_orderkey);
ANALYZE lab.lineitem;
EXPLAIN (ANALYZE) SELECT * FROM lab.orders o JOIN lab.lineitem l ON l.l_orderkey = o.o_orderkey WHERE o.o_custkey = 100;
-- Giải thích: Tổng thời gian nút = actual time x loops.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Phát hiện ước lượng sai: tìm truy vấn có rows ước lượng lệch > 10 lần so với thực tế (thử WHERE o_totalprice > 200000 AND o_orderstatus = 'F').
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_totalprice > 200000 AND o_orderstatus = 'F';

-- Bài 3.2
-- Rows Removed by Filter: tìm chỉ số này trong plan WHERE o_totalprice > 300000 và nêu ý nghĩa.
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_totalprice > 300000;
-- Giải thích: Con số lớn nghĩa là đọc nhiều dòng rồi bỏ; ứng viên cho index.

-- Bài 3.3
-- Tối ưu theo plan: thêm index cho truy vấn trên và so sánh Execution Time trước/sau.
CREATE INDEX idx_o_price ON lab.orders (o_totalprice);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_totalprice > 300000;

-- Bài 3.4
-- Subquery tương quan: so sánh plan của NOT EXISTS và NOT IN cho khách chưa mua hàng.
EXPLAIN ANALYZE SELECT count(*) FROM lab.customer c WHERE NOT EXISTS (SELECT 1 FROM lab.orders o WHERE o.o_custkey = c.c_custkey);
-- Cẩn thận: với work_mem mặc định (4MB), bảng băm cho 1,5 triệu o_custkey không vừa bộ nhớ nên NOT IN quét lại
-- danh sách cho từng khách và chạy rất lâu (hàng giờ). Xem plan đó bằng EXPLAIN, rồi tăng work_mem mới chạy thật.
EXPLAIN SELECT count(*) FROM lab.customer c WHERE c.c_custkey NOT IN (SELECT o_custkey FROM lab.orders);   -- SubPlan thường
SET work_mem = '256MB';
EXPLAIN ANALYZE SELECT count(*) FROM lab.customer c WHERE c.c_custkey NOT IN (SELECT o_custkey FROM lab.orders);   -- hashed SubPlan
RESET work_mem;
-- Giải thích: NOT IN thường chậm hơn (SubPlan) và nhạy cảm với NULL.

-- Bài 3.5
-- CTE: so sánh plan của WITH ... (mặc định) và WITH ... AS MATERIALIZED / NOT MATERIALIZED.
EXPLAIN ANALYZE WITH t AS NOT MATERIALIZED (SELECT * FROM lab.orders WHERE o_custkey = 100) SELECT * FROM t WHERE o_orderstatus = 'O';
EXPLAIN ANALYZE WITH t AS MATERIALIZED (SELECT * FROM lab.orders WHERE o_custkey = 100) SELECT * FROM t WHERE o_orderstatus = 'O';

-- Bài 3.6
-- Tìm n+1 dạng SQL: so sánh 1 truy vấn JOIN lấy 10 khách + đơn với 10 truy vấn riêng lẻ (mô phỏng qua 2 EXPLAIN ANALYZE).
EXPLAIN ANALYZE SELECT c.c_custkey, o.o_orderkey FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey <= 10;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 1;
-- Giải thích: Mỗi round trip thêm độ trễ mạng; gộp truy vấn khi có thể.

-- Bài 3.7
-- Window function trong plan: EXPLAIN ANALYZE row_number() OVER (PARTITION BY o_custkey ORDER BY o_orderdate).
EXPLAIN ANALYZE SELECT o_custkey, o_orderdate, row_number() OVER (PARTITION BY o_custkey ORDER BY o_orderdate) FROM lab.orders;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- auto_explain mô phỏng: LOAD 'auto_explain' và cấu hình log_min_duration = 0 rồi chạy một truy vấn.
LOAD 'auto_explain';
SET auto_explain.log_min_duration = 0;
SET auto_explain.log_analyze = on;
SELECT count(*) FROM lab.orders;
RESET auto_explain.log_min_duration; RESET auto_explain.log_analyze;
-- Giải thích: Plan được ghi vào log server; hữu ích để bắt truy vấn chậm trong production.

-- Bài 4.2
-- pg_stat_statements: kiểm tra extension có sẵn không (nếu có, liệt kê 5 truy vấn tốn tổng thời gian nhất).
SELECT name, installed_version FROM pg_available_extensions WHERE name = 'pg_stat_statements';
-- Giải thích: Cần shared_preload_libraries để dùng; trên RDS thường bật sẵn qua parameter group.

-- Bài 4.3
-- Kỹ thuật so sánh plan: viết cùng truy vấn bằng JOIN và bằng subquery IN, so sánh plan.
EXPLAIN ANALYZE SELECT * FROM lab.customer WHERE c_custkey IN (SELECT o_custkey FROM lab.orders WHERE o_totalprice > 400000);
EXPLAIN ANALYZE SELECT DISTINCT c.* FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE o.o_totalprice > 400000;

-- Bài 4.4
-- Xuất plan dạng JSON và tách thời gian thực thi bằng jsonb.
EXPLAIN (ANALYZE, FORMAT JSON) SELECT count(*) FROM lab.orders;
-- Giải thích: Có thể đưa vào công cụ như explain.dalibo.com để trực quan hóa.

-- Bài 4.5
-- Khóa nhẹ: kiểm chứng EXPLAIN ANALYZE trên INSERT thật sự thực hiện ghi, rồi ROLLBACK để không giữ dữ liệu.
BEGIN;
EXPLAIN ANALYZE INSERT INTO lab.orders SELECT * FROM lab.orders LIMIT 1000;
SELECT count(*) FROM lab.orders;
ROLLBACK;
SELECT count(*) FROM lab.orders;
-- Giải thích: EXPLAIN ANALYZE chạy câu lệnh thật; luôn bọc trong transaction và ROLLBACK khi thử DML.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: EXPLAIN ANALYZE DELETE sẽ xóa dữ liệu thật không? Kiểm tra bằng ROLLBACK.
BEGIN;
EXPLAIN ANALYZE DELETE FROM lab.orders WHERE o_orderkey < 100;
SELECT count(*) FROM lab.orders WHERE o_orderkey < 100;
ROLLBACK;
SELECT count(*) FROM lab.orders WHERE o_orderkey < 100;
-- Giải thích: Có, trong transaction đang mở; ROLLBACK hoàn tác.

-- Bài 5.2
-- Dự đoán: thời gian "Planning Time" so với "Execution Time" của truy vấn trivial SELECT 1.
EXPLAIN ANALYZE SELECT 1;
-- Giải thích: Truy vấn quá nhanh thì Planning Time có thể lớn hơn Execution Time.

-- Bài 5.3
-- Dự đoán: chạy cùng truy vấn hai lần liên tiếp, lần hai nhanh hơn không? So sánh shared read.
EXPLAIN (ANALYZE, BUFFERS) SELECT sum(o_totalprice) FROM lab.orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT sum(o_totalprice) FROM lab.orders;
-- Giải thích: Lần hai thường nhờ cache (shared hit tăng, read giảm).

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: EXPLAIN ANALYSE SELECT * FROM lab.nonexistent_table.
SELECT to_regclass('lab.nonexistent_table') AS ton_tai;
-- Giải thích: Kiểm tra bảng tồn tại trước khi EXPLAIN; ANALYSE/ANALYZE đều hợp lệ.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Tối ưu một truy vấn báo cáo: top 10 khách theo tổng tiền năm 1996 (join customer-orders). Đo trước/sau khi thêm index phù hợp, và ghi lại 3 thay đổi trong plan.
EXPLAIN ANALYZE SELECT c.c_custkey, c.c_name, sum(o.o_totalprice) AS t FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01' GROUP BY 1, 2 ORDER BY t DESC LIMIT 10;
CREATE INDEX idx_o_date_cust ON lab.orders (o_orderdate) INCLUDE (o_custkey, o_totalprice);
VACUUM (ANALYZE) lab.orders;
EXPLAIN ANALYZE SELECT c.c_custkey, c.c_name, sum(o.o_totalprice) AS t FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01' GROUP BY 1, 2 ORDER BY t DESC LIMIT 10;
-- Giải thích: Index Only Scan với INCLUDE tránh truy cập heap.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "EXPLAIN ANALYZE: đọc plan và tìm nút thắt" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết phân tích một query plan thành lời.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • EXPLAIN chỉ ước lượng; ANALYZE thực sự chạy và đo thời gian.
--   • hit = lấy từ cache; read = đọc từ đĩa/OS cache.
--   • Đọc từ nút trong cùng ra ngoài.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
