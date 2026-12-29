-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 176 — ÔN DATABASE: INDEX, QUERY PLAN, TRANSACTION, ISOLATION, CONCURRENCY (KHÔNG XEM TÀI LIỆU)
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Một trang database cheat sheet.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Hẹn giờ 90 phút, tự trả lời trước rồi mới xem đáp án. Mỗi câu "giải thích" hãy nói thành lời như khi phỏng vấn. Làm trên bản sao lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer, lab.tk;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
ANALYZE lab.orders; ANALYZE lab.customer;
CREATE TABLE lab.tk (id int PRIMARY KEY, so_du numeric NOT NULL CHECK (so_du >= 0));
INSERT INTO lab.tk VALUES (1, 100), (2, 100);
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
-- Phỏng vấn: B-tree index hoạt động thế nào và khi nào KHÔNG giúp được? Trả lời bằng bảng 5 dòng.
SELECT * FROM (VALUES ('Cấu trúc','Cây cân bằng, lá chứa khóa + con trỏ tới dòng, sắp xếp theo khóa'),('Giúp','=, <, >, BETWEEN, ORDER BY, tiền tố LIKE'),('Không giúp','Hàm bọc cột, LIKE %x, cột ít chọn lọc, bảng nhỏ'),('Chi phí','Dung lượng và làm chậm ghi'),('Ghép','Leftmost prefix, ESR')) t(chu_de, noi_dung);

-- Ví dụ 2:
-- Tạo index để truy vấn WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 10 không cần Sort và chứng minh.
CREATE INDEX idx_a ON lab.orders (o_custkey, o_orderdate DESC);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 10;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Giải thích nhanh: vì sao WHERE EXTRACT(YEAR FROM o_orderdate) = 1996 không dùng index? Viết lại đúng.
EXPLAIN SELECT count(*) FROM lab.orders WHERE o_orderdate >= DATE '1996-01-01' AND o_orderdate < DATE '1997-01-01';
-- Giải thích: Hàm bọc cột làm planner không so khớp với khóa index.

-- Bài 2.2
-- Giải thích: Index Scan, Bitmap Heap Scan, Index Only Scan, Seq Scan khác nhau thế nào? Bảng tóm tắt.
SELECT * FROM (VALUES ('Seq Scan','Đọc toàn bảng; tốt khi chọn nhiều dòng'),('Index Scan','Theo index rồi đọc từng dòng; ít dòng, cần thứ tự'),('Bitmap Heap Scan','Gom vị trí từ index rồi đọc theo thứ tự trang; số dòng vừa phải'),('Index Only Scan','Chỉ đọc index khi mọi cột cần đã có và visibility map sạch')) t(scan, khi_nao);

-- Bài 2.3
-- Đọc plan: viết 4 thứ bạn kiểm tra đầu tiên trong EXPLAIN ANALYZE (và chạy một ví dụ).
EXPLAIN (ANALYZE, BUFFERS) SELECT c.c_name, count(*) FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey GROUP BY c.c_name ORDER BY 2 DESC LIMIT 5;
-- Giải thích: 1) nút tốn thời gian nhất; 2) rows ước lượng vs thực; 3) loại scan/join; 4) Buffers và Sort/Hash tràn đĩa.

-- Bài 2.4
-- ACID: mỗi chữ cái trong một câu, kèm cơ chế trong PostgreSQL.
SELECT * FROM (VALUES ('A','Atomicity','Mọi thay đổi trong transaction cùng thành công hoặc cùng hủy (rollback)'),('C','Consistency','Ràng buộc (PK, FK, CHECK) luôn đúng sau commit'),('I','Isolation','MVCC + mức isolation quyết định thấy gì'),('D','Durability','WAL ghi trước khi commit trả về')) t(chu, ten, y_nghia);

-- Bài 2.5
-- Bốn mức isolation chuẩn: hiện tượng nào xảy ra ở PostgreSQL (dirty, non-repeatable, phantom, write skew)?
SELECT * FROM (VALUES ('READ COMMITTED','không','có','có','có'),('REPEATABLE READ','không','không','không (PG)','có'),('SERIALIZABLE','không','không','không','không')) t(muc, dirty, non_repeatable, phantom, write_skew);

-- Bài 2.6
-- Chứng minh lost update ở mức READ COMMITTED bằng comment HAI PHIÊN, và hai cách sửa.
-- A, B: cùng đọc so_du = 100 rồi ghi so_du = 100 + 10 → kết quả 110 thay vì 120
-- Cách 1: UPDATE tk SET so_du = so_du + 10 (nguyên tử)
-- Cách 2: SELECT ... FOR UPDATE rồi UPDATE, hoặc version (optimistic)
UPDATE tk SET so_du = so_du + 10 WHERE id = 1;
SELECT so_du FROM tk WHERE id = 1;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Giải thích MVCC trong 3 câu và xem xmin/xmax của một dòng trước/sau UPDATE.
SELECT xmin::text, xmax::text, * FROM tk WHERE id = 2;
UPDATE tk SET so_du = so_du WHERE id = 2;
SELECT xmin::text, xmax::text, * FROM tk WHERE id = 2;
-- Giải thích: UPDATE tạo phiên bản dòng mới; bản cũ (dead tuple) chờ VACUUM dọn.

-- Bài 3.2
-- Giải thích VACUUM/autovacuum và vì sao transaction dài làm bảng phình. Truy vấn xem dead tuple.
SELECT relname, n_live_tup, n_dead_tup FROM pg_stat_user_tables WHERE schemaname = 'lab';

-- Bài 3.3
-- Deadlock: mô tả kịch bản 2 transaction và cách phòng.
SELECT 'Phòng: luôn khóa theo thứ tự cố định (id tăng dần), giữ transaction ngắn, dùng lock_timeout, retry khi gặp 40P01' AS ket_luan;

-- Bài 3.4
-- Dùng FOR UPDATE SKIP LOCKED làm hàng đợi: viết truy vấn và nêu lý do không dùng SELECT rồi UPDATE riêng.
BEGIN;
SELECT id FROM tk ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED;
COMMIT;
-- Giải thích: SELECT rồi UPDATE riêng có khoảng hở: hai worker cùng lấy một việc.

-- Bài 3.5
-- Optimistic concurrency: viết UPDATE có version và nêu mã HTTP khi 0 dòng.
CREATE TABLE ho_so (id int PRIMARY KEY, ten text, version int NOT NULL DEFAULT 1);
INSERT INTO ho_so VALUES (1, 'A', 1);
UPDATE ho_so SET ten = 'B', version = version + 1 WHERE id = 1 AND version = 1 RETURNING version;
UPDATE ho_so SET ten = 'C', version = version + 1 WHERE id = 1 AND version = 1 RETURNING version;
-- Giải thích: Lần hai trả 0 dòng → 409/412 và bảo client tải lại.

-- Bài 3.6
-- Idempotency: viết INSERT ON CONFLICT chống tạo đơn trùng khi client retry.
CREATE TABLE don (id serial PRIMARY KEY, user_id int, khoa text, UNIQUE (user_id, khoa));
INSERT INTO don (user_id, khoa) VALUES (1, 'k') ON CONFLICT DO NOTHING RETURNING id;
INSERT INTO don (user_id, khoa) VALUES (1, 'k') ON CONFLICT DO NOTHING RETURNING id;

-- Bài 3.7
-- Phân trang: so sánh OFFSET và keyset, nêu khi nào dùng OFFSET được.
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderkey LIMIT 20 OFFSET 100000;
CREATE UNIQUE INDEX ON lab.orders (o_orderkey);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderkey > 400000 ORDER BY o_orderkey LIMIT 20;
-- Giải thích: OFFSET dùng được cho vài trang đầu hoặc dữ liệu nhỏ; còn lại dùng keyset.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Thiết kế: bạn chọn isolation nào cho "chuyển tiền", "danh sách sản phẩm", "báo cáo cuối ngày" và vì sao?
SELECT * FROM (VALUES ('Chuyển tiền','READ COMMITTED + UPDATE nguyên tử/khóa dòng (hoặc SERIALIZABLE + retry)'),('Danh sách sản phẩm','READ COMMITTED'),('Báo cáo cuối ngày','REPEATABLE READ READ ONLY')) t(tinh_huong, lua_chon);

-- Bài 4.2
-- Write skew: nêu ví dụ bác sĩ trực và hai cách khắc phục (SERIALIZABLE hoặc khóa dòng điều kiện).
SELECT 'Cách 1: SERIALIZABLE + retry 40001. Cách 2: SELECT ... FOR UPDATE các dòng điều kiện. Cách 3: ràng buộc DB (exclusion/unique) khi có thể' AS ket_luan;

-- Bài 4.3
-- Index ghép (a,b,c): nêu 5 truy vấn dùng được và 3 truy vấn không dùng hiệu quả.
SELECT * FROM (VALUES ('a = 1','dùng'),('a = 1 AND b = 2','dùng'),('a = 1 AND b > 2 ORDER BY b','dùng'),('a = 1 AND b = 2 AND c > 3','dùng'),('a = 1 ORDER BY b, c','dùng'),('b = 2','kém (không có tiền tố)'),('c = 3','kém'),('a > 1 AND b = 2','chỉ dùng a để thu hẹp, b là filter')) t(dieu_kien, danh_gia);

-- Bài 4.4
-- Index không đủ: liệt kê 5 cách tối ưu khác ngoài thêm index.
SELECT * FROM (VALUES ('Viết lại truy vấn (sargable, EXISTS)'),('Giảm cột (projection) và dữ liệu trả về'),('Cache (Redis) cho dữ liệu đọc nhiều'),('Bảng tổng hợp / materialized view'),('Phân vùng, đọc từ replica')) t(cach);

-- Bài 4.5
-- Kịch bản phỏng vấn: "API danh sách chậm khi dữ liệu tăng 10 lần". Viết quy trình điều tra 6 bước.
SELECT * FROM (VALUES (1,'Tái hiện và đo (p95/p99, query thực tế)'),(2,'Tìm truy vấn chậm (pg_stat_statements, log)'),(3,'EXPLAIN (ANALYZE, BUFFERS) và đọc plan'),(4,'Kiểm tra N+1, số query mỗi request'),(5,'Sửa: index/viết lại/cache/phân trang keyset'),(6,'Đo lại, thêm cảnh báo và test hồi quy')) t(buoc, viec);

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: SELECT count(*) trên bảng 100 triệu dòng nhanh hay chậm? Cách tránh.
SELECT 'Chậm vì phải kiểm tra visibility; dùng ước lượng (reltuples), bộ đếm bảo trì, hoặc lọc theo điều kiện có index' AS ket_luan;

-- Bài 5.2
-- Dự đoán: NOT IN với subquery có NULL trả gì?
SELECT count(*) AS so_dong FROM (SELECT 1) a WHERE 1 NOT IN (SELECT x FROM (VALUES (2), (NULL::int)) t(x));
-- Giải thích: Không trả dòng: so sánh với NULL cho UNKNOWN. Dùng NOT EXISTS.

-- Bài 5.3
-- Dự đoán: sau lỗi trong transaction, các lệnh tiếp theo chạy thế nào?
BEGIN;
-- LỖI MONG ĐỢI
SELECT 1/0;
-- LỖI MONG ĐỢI: current transaction is aborted
SELECT 1;
ROLLBACK;
-- Giải thích: Phải ROLLBACK (hoặc ROLLBACK TO SAVEPOINT).

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: câu hỏi phỏng vấn "đọc rồi ghi" gây lost update; viết lại thành một UPDATE nguyên tử.
UPDATE tk SET so_du = so_du - 30 WHERE id = 1 AND so_du >= 30 RETURNING so_du;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "Database cheat sheet" một trang: 10 mục (index, plan, scan, join, transaction, isolation, lock, MVCC, idempotency, migration) mỗi mục 1–2 dòng cốt lõi + 1 lệnh minh họa.
SELECT * FROM (VALUES ('Index','B-tree, leftmost prefix, ESR, INCLUDE, partial','CREATE INDEX ... INCLUDE ...'),('Plan','Đọc nút tốn nhất, rows ước vs thực, Buffers','EXPLAIN (ANALYZE, BUFFERS)'),('Scan','Seq / Index / Bitmap / Index Only','SET enable_* chỉ để thí nghiệm'),('Join','Nested loop / Hash / Merge','EXPLAIN ANALYZE join'),('Transaction','Atomic, SAVEPOINT, giữ ngắn','BEGIN; ...; COMMIT'),('Isolation','RC mặc định, RR snapshot, SERIALIZABLE + retry','BEGIN ISOLATION LEVEL ...'),('Lock','Khóa dòng, SKIP LOCKED, deadlock, lock_timeout','SELECT ... FOR UPDATE SKIP LOCKED'),('MVCC','Phiên bản dòng, VACUUM','xmin/xmax, n_dead_tup'),('Idempotency','UNIQUE + ON CONFLICT, khóa idempotency','INSERT ... ON CONFLICT DO NOTHING'),('Migration','Expand/contract, CONCURRENTLY, NOT VALID','CREATE INDEX CONCURRENTLY')) t(chu_de, cot_loi, lenh);
-- Giải thích: In ra một trang và đọc lại trước mỗi buổi phỏng vấn.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Ôn database: index, query plan, transaction, isolation, concurrency (không xem tài liệu)" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Một trang database cheat sheet.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Hàm bọc cột làm planner không so khớp với khóa index.
--   • 1) nút tốn thời gian nhất; 2) rows ước lượng vs thực; 3) loại scan/join; 4) Buffers và Sort/Hash tràn đĩa.
--   • UPDATE tạo phiên bản dòng mới; bản cũ (dead tuple) chờ VACUUM dọn.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
