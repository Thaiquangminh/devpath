-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 160 — RÀ SOÁT QUERY HOT PATH, INDEX TRÙNG/THỪA, MIGRATION INDEX THEO SỐ LIỆU
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Danh sách tối ưu có đo đạc.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Dựng một "hệ thống có vấn đề" (index trùng, thiếu, không dùng) trên bản sao lab rồi rà soát bằng catalog và số đo. Mỗi đề xuất phải kèm số liệu trước/sau.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
ALTER TABLE lab.orders ADD PRIMARY KEY (o_orderkey);
ALTER TABLE lab.customer ADD PRIMARY KEY (c_custkey);
CREATE INDEX i1 ON lab.orders (o_custkey);
CREATE INDEX i2 ON lab.orders (o_custkey);
CREATE INDEX i3 ON lab.orders (o_custkey, o_orderdate);
CREATE INDEX i4 ON lab.orders (o_orderstatus);
CREATE INDEX i5 ON lab.orders (o_comment);
CREATE INDEX i6 ON lab.orders (o_orderdate);
ANALYZE lab.orders; ANALYZE lab.customer;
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
-- Liệt kê mọi index của lab.orders kèm kích thước và định nghĩa.
SELECT i.relname AS ten, pg_size_pretty(pg_relation_size(i.oid)) AS size, pg_get_indexdef(i.oid) AS dinh_nghia FROM pg_class t JOIN pg_index x ON x.indrelid = t.oid JOIN pg_class i ON i.oid = x.indexrelid WHERE t.oid = 'lab.orders'::regclass ORDER BY pg_relation_size(i.oid) DESC;

-- Ví dụ 2:
-- Tổng dung lượng index so với bảng.
SELECT pg_size_pretty(pg_relation_size('lab.orders')) AS bang, pg_size_pretty(pg_indexes_size('lab.orders')) AS cac_index;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Tìm index TRÙNG HOÀN TOÀN (cùng bảng, cùng cột, cùng điều kiện) bằng cách nhóm theo indkey, indclass, indpred.
SELECT indrelid::regclass AS bang, array_agg(indexrelid::regclass) AS trung FROM pg_index GROUP BY indrelid, indkey, indclass, indexprs, indpred HAVING count(*) > 1 AND indrelid = 'lab.orders'::regclass;
-- Giải thích: i1 và i2 trùng: giữ một.

-- Bài 2.2
-- Tìm index có TIỀN TỐ nằm trong index khác (i1 ⊂ i3).
SELECT a.indexrelid::regclass AS ngan, b.indexrelid::regclass AS dai FROM pg_index a JOIN pg_index b ON a.indrelid = b.indrelid AND a.indexrelid <> b.indexrelid WHERE a.indrelid = 'lab.orders'::regclass AND a.indnatts < b.indnatts AND string_to_array(a.indkey::text, ' ') = (string_to_array(b.indkey::text, ' '))[1:a.indnatts] AND NOT a.indisunique;
-- Giải thích: Index ngắn là dư nếu index dài có cùng tiền tố (trừ khi UNIQUE hoặc cần index nhỏ hơn cho Index Only Scan).

-- Bài 2.3
-- Index chưa bao giờ được dùng: idx_scan = 0 (sau khi đã chạy một thời gian đại diện).
SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid)) FROM pg_stat_user_indexes WHERE schemaname = 'lab' AND relname = 'orders' ORDER BY idx_scan, pg_relation_size(indexrelid) DESC;
-- Giải thích: Chỉ tin số liệu sau khi stats đủ lâu (và không bị reset) trên cả primary và replica.

-- Bài 2.4
-- Chạy một mẫu truy vấn đại diện rồi xem lại idx_scan để biết index nào đang gánh việc.
SELECT count(*) FROM lab.orders WHERE o_custkey = 100;
SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5;
SELECT count(*) FROM lab.orders WHERE o_orderdate >= DATE '1998-01-01';
SELECT pg_stat_force_next_flush();
SELECT indexrelname, idx_scan FROM pg_stat_user_indexes WHERE schemaname = 'lab' AND relname = 'orders' ORDER BY 1;

-- Bài 2.5
-- Index trên cột text dài (o_comment): kích thước và có ích không? Thử một truy vấn.
SELECT pg_size_pretty(pg_relation_size('lab.i5')) AS size;
EXPLAIN SELECT * FROM lab.orders WHERE o_comment LIKE '%abc%';
-- Giải thích: Index trên cột dài, tìm theo LIKE %..% là lãng phí; cân nhắc trigram nếu thật cần.

-- Bài 2.6
-- Index trên cột ít giá trị (o_orderstatus): có ích với truy vấn nào? Thử EXPLAIN các giá trị khác nhau.
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'F';
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'P';
-- Giải thích: Hữu ích khi giá trị hiếm; có thể thay bằng partial index.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Đề xuất dọn: viết các lệnh DROP INDEX CONCURRENTLY cho index trùng/dư (i2, i1) và chạy.
DROP INDEX CONCURRENTLY lab.i2;
DROP INDEX CONCURRENTLY lab.i1;
-- Giải thích: CONCURRENTLY không chặn ghi; không chạy trong transaction.

-- Bài 3.2
-- Kiểm chứng: truy vấn theo o_custkey vẫn dùng i3 sau khi bỏ i1, i2.
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;

-- Bài 3.3
-- Đo chi phí ghi trước/sau khi dọn: INSERT 30000 dòng vào bản sao có 6 index so với bản sao có 3 index.
CREATE TABLE lab.o6 AS SELECT * FROM public.orders WHERE false;
CREATE INDEX ON lab.o6 (o_custkey); CREATE INDEX ON lab.o6 (o_custkey); CREATE INDEX ON lab.o6 (o_custkey, o_orderdate); CREATE INDEX ON lab.o6 (o_orderstatus); CREATE INDEX ON lab.o6 (o_comment); CREATE INDEX ON lab.o6 (o_orderdate);
CREATE TABLE lab.o3 AS SELECT * FROM public.orders WHERE false;
CREATE INDEX ON lab.o3 (o_custkey, o_orderdate); CREATE INDEX ON lab.o3 (o_orderdate); CREATE INDEX ON lab.o3 (o_orderstatus);
EXPLAIN ANALYZE INSERT INTO lab.o6 SELECT * FROM public.orders LIMIT 30000;
EXPLAIN ANALYZE INSERT INTO lab.o3 SELECT * FROM public.orders LIMIT 30000;

-- Bài 3.4
-- Index thiếu: truy vấn hot path "đơn mới nhất của khách" có dùng Index không bị Sort? EXPLAIN.
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 10;
-- Giải thích: Index (o_custkey, o_orderdate) có thể quét ngược; nếu có Sort, kiểm tra lại.

-- Bài 3.5
-- Partial index thay cho index cột ít giá trị: chỉ index đơn đang mở.
CREATE INDEX CONCURRENTLY idx_open ON lab.orders (o_orderdate) WHERE o_orderstatus = 'O';
DROP INDEX CONCURRENTLY lab.i4;
SELECT pg_size_pretty(pg_relation_size('lab.idx_open')) AS partial;

-- Bài 3.6
-- Bloat: ước lượng độ phình của index bằng pgstattuple nếu có; nếu không, so sánh kích thước sau REINDEX.
SELECT pg_size_pretty(pg_relation_size('lab.i6')) AS truoc;
REINDEX INDEX CONCURRENTLY lab.i6;
SELECT pg_size_pretty(pg_relation_size('lab.i6')) AS sau;
-- Giải thích: REINDEX CONCURRENTLY dựng lại không chặn ghi (PG12+).

-- Bài 3.7
-- Foreign key thiếu index: tìm các FK không có index phủ cột tham chiếu (trong schema lab).
SELECT c.conrelid::regclass AS bang, c.conname, c.conkey FROM pg_constraint c WHERE c.contype = 'f' AND c.connamespace = 'lab'::regnamespace AND NOT EXISTS (SELECT 1 FROM pg_index i WHERE i.indrelid = c.conrelid AND (i.indkey::int2[])[0:array_length(c.conkey,1)-1] = c.conkey);
-- Giải thích: Trong schema lab hiện không có FK nên có thể rỗng; dùng truy vấn này trên schema thật của CatHub.

-- Bài 3.8
-- Thống kê bảng: số dòng chết (n_dead_tup) và lần autovacuum gần nhất.
SELECT relname, n_live_tup, n_dead_tup, last_autovacuum, last_analyze FROM pg_stat_user_tables WHERE schemaname = 'lab' ORDER BY n_dead_tup DESC;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Top query tốn tài nguyên: nếu pg_stat_statements có, viết truy vấn lấy top 10 theo total_exec_time (hoặc nêu cách bật).
SELECT name FROM pg_available_extensions WHERE name = 'pg_stat_statements';
-- Giải thích: Mẫu truy vấn khi đã bật: SELECT query, calls, total_exec_time, mean_exec_time FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10.

-- Bài 4.2
-- Kế hoạch migration index an toàn: bảng các bước (tạo CONCURRENTLY → đo → bỏ index cũ → ghi lại).
SELECT * FROM (VALUES (1,'CREATE INDEX CONCURRENTLY idx_mới','Kiểm indisvalid = true'),(2,'ANALYZE bảng','Cập nhật thống kê'),(3,'EXPLAIN truy vấn đại diện','Xác nhận plan dùng index mới'),(4,'Theo dõi idx_scan vài ngày','Đợi đủ chu kỳ nghiệp vụ'),(5,'DROP INDEX CONCURRENTLY index cũ','Có sẵn lệnh tạo lại để rollback')) t(buoc, viec, kiem_tra);

-- Bài 4.3
-- Đo trước/sau cho hot path "báo cáo doanh thu theo tháng của 1 khách" khi thêm index INCLUDE.
EXPLAIN (ANALYZE, BUFFERS) SELECT date_trunc('month', o_orderdate) m, sum(o_totalprice) FROM lab.orders WHERE o_custkey = 100 GROUP BY 1;
CREATE INDEX idx_cover ON lab.orders (o_custkey) INCLUDE (o_orderdate, o_totalprice);
VACUUM (ANALYZE) lab.orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT date_trunc('month', o_orderdate) m, sum(o_totalprice) FROM lab.orders WHERE o_custkey = 100 GROUP BY 1;

-- Bài 4.4
-- Bảng "danh sách tối ưu có đo đạc": mỗi dòng gồm vấn đề, bằng chứng, hành động, kết quả. Điền cho 4 phát hiện của bài này.
SELECT * FROM (VALUES ('Index trùng i1/i2','Cùng định nghĩa','DROP một','Ghi nhanh hơn, tiết kiệm dung lượng'),('i1 là tiền tố của i3','Truy vấn dùng i3','DROP i1','Giữ plan tốt'),('i5 trên text dài','idx_scan = 0, size lớn','DROP','Giảm dung lượng'),('i4 ít chọn lọc','Seq Scan vẫn được chọn','Thay bằng partial index','Index nhỏ hơn nhiều')) t(van_de, bang_chung, hanh_dong, ket_qua);

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: xóa index có idx_scan = 0 trên primary có an toàn không nếu replica phục vụ đọc?
SELECT 'Không chắc: thống kê idx_scan là theo từng node; kiểm tra cả replica trước khi xóa' AS ket_luan;

-- Bài 5.2
-- Dự đoán: index UNIQUE/PK có idx_scan = 0 có nên xóa không?
SELECT 'Không: chúng thực thi ràng buộc, không chỉ phục vụ đọc' AS ket_luan;

-- Bài 5.3
-- Dự đoán: tạo index CONCURRENTLY thất bại giữa chừng để lại gì?
SELECT indexrelid::regclass, indisvalid, indisready FROM pg_index WHERE indrelid = 'lab.orders'::regclass ORDER BY 1;
-- Giải thích: Index INVALID vẫn bị cập nhật khi ghi nhưng không dùng để đọc: phải DROP và tạo lại.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: DROP INDEX CONCURRENTLY chạy trong BEGIN...COMMIT.
DROP INDEX CONCURRENTLY IF EXISTS lab.idx_cover;
-- Giải thích: Chạy ngoài transaction.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Rà soát CatHub: viết 5 truy vấn kiểm tra catalog bạn sẽ chạy định kỳ (index trùng, index không dùng, FK thiếu index, bloat bảng, dead tuple) thành một script và chạy thử trên lab.
SELECT 'trung' AS kiem_tra, count(*) FROM (SELECT 1 FROM pg_index WHERE indrelid = 'lab.orders'::regclass GROUP BY indkey, indclass, indpred HAVING count(*) > 1) x
UNION ALL SELECT 'khong_dung', count(*) FROM pg_stat_user_indexes WHERE schemaname = 'lab' AND idx_scan = 0
UNION ALL SELECT 'dead_tup_cao', count(*) FROM pg_stat_user_tables WHERE schemaname = 'lab' AND n_dead_tup > 0.1 * greatest(n_live_tup, 1);
-- Giải thích: Lưu script và chạy hằng tháng; mỗi lần ghi lại số đo vào sổ.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Rà soát query hot path, index trùng/thừa, migration index theo số liệu" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Danh sách tối ưu có đo đạc.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • i1 và i2 trùng: giữ một.
--   • Index ngắn là dư nếu index dài có cùng tiền tố (trừ khi UNIQUE hoặc cần index nhỏ hơn cho Index Only Scan).
--   • Chỉ tin số liệu sau khi stats đủ lâu (và không bị reset) trên cả primary và replica.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
