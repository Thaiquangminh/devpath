-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 008 — INDEX B-TREE: TẠO, ĐỌC PLAN, ĐO HIỆU QUẢ
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Lưu kết quả plan và thời gian chạy.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Làm trên bản sao lab.orders / lab.customer / lab.lineitem để không ảnh hưởng bảng gốc. Mỗi bài EXPLAIN: ghi lại loại scan, cost, số dòng ước lượng.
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
-- Bảng lab.orders chưa có index nào. Liệt kê index hiện có của nó qua pg_indexes.
SELECT indexname, indexdef FROM pg_indexes WHERE schemaname = 'lab' AND tablename = 'orders';
-- Giải thích: Bảng tạo bằng CREATE TABLE AS không thừa kế PK/index.

-- Ví dụ 2:
-- Xem kích thước bảng và số dòng ước lượng của lab.orders.
SELECT pg_size_pretty(pg_relation_size('lab.orders')) AS size, reltuples::bigint AS rows_est FROM pg_class WHERE oid = 'lab.orders'::regclass;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- EXPLAIN truy vấn tìm đơn có o_orderkey = 1000 khi chưa có index. Loại scan là gì?
EXPLAIN SELECT * FROM lab.orders WHERE o_orderkey = 1000;
-- Giải thích: Seq Scan vì không có index.

-- Bài 2.2
-- Tạo index B-tree trên o_orderkey rồi ANALYZE, EXPLAIN lại truy vấn trên.
CREATE INDEX idx_o_orderkey ON lab.orders (o_orderkey);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderkey = 1000;
-- Giải thích: Mong đợi Index Scan hoặc Bitmap Index Scan, cost thấp hơn rất nhiều.

-- Bài 2.3
-- Index trên o_custkey: tìm các đơn của khách hàng 100.
CREATE INDEX idx_o_custkey ON lab.orders (o_custkey);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;

-- Bài 2.4
-- Index trên o_orderdate: đếm đơn trong tháng 3/1995, EXPLAIN.
CREATE INDEX idx_o_orderdate ON lab.orders (o_orderdate);
ANALYZE lab.orders;
EXPLAIN SELECT count(*) FROM lab.orders WHERE o_orderdate >= DATE '1995-03-01' AND o_orderdate < DATE '1995-04-01';

-- Bài 2.5
-- So sánh EXPLAIN của o_custkey = 100 và o_custkey <> 100. Vì sao khác?
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey <> 100;
-- Giải thích: <> khớp gần hết bảng nên planner chọn Seq Scan.

-- Bài 2.6
-- Xem kích thước các index vừa tạo (pg_relation_size) so với kích thước bảng.
SELECT indexrelname, pg_size_pretty(pg_relation_size(indexrelid)) AS size FROM pg_stat_user_indexes WHERE relname = 'orders' AND schemaname = 'lab' ORDER BY 1;
-- Giải thích: Mỗi index tốn dung lượng và làm chậm ghi.

-- Bài 2.7
-- Xóa index idx_o_orderkey và tạo lại bằng CREATE INDEX IF NOT EXISTS.
DROP INDEX lab.idx_o_orderkey;
CREATE INDEX IF NOT EXISTS idx_o_orderkey ON lab.orders (o_orderkey);

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Truy vấn ORDER BY o_orderdate DESC LIMIT 10: planner có dùng idx_o_orderdate không? EXPLAIN.
EXPLAIN SELECT * FROM lab.orders ORDER BY o_orderdate DESC LIMIT 10;
-- Giải thích: Index quét ngược (Backward) đủ để tránh sort toàn bảng.

-- Bài 3.2
-- Hàm bọc cột làm mất index: so sánh EXPLAIN của WHERE EXTRACT(YEAR FROM o_orderdate) = 1995 với dạng khoảng.
EXPLAIN SELECT count(*) FROM lab.orders WHERE EXTRACT(YEAR FROM o_orderdate) = 1995;
EXPLAIN SELECT count(*) FROM lab.orders WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01';
-- Giải thích: Viết điều kiện sargable: không bọc cột trong hàm.

-- Bài 3.3
-- Tạo expression index cho truy vấn WHERE lower(c_name) = 'customer#000000010' và chứng minh planner dùng nó.
CREATE INDEX idx_c_name_lower ON lab.customer (lower(c_name));
ANALYZE lab.customer;
EXPLAIN SELECT * FROM lab.customer WHERE lower(c_name) = 'customer#000000010';

-- Bài 3.4
-- LIKE tiền tố: WHERE c_name LIKE 'Customer#00000001%' có dùng B-tree thường không? Thử với text_pattern_ops.
EXPLAIN SELECT * FROM lab.customer WHERE c_name LIKE 'Customer#00000001%';
CREATE INDEX idx_c_name_pat ON lab.customer (c_name text_pattern_ops);
ANALYZE lab.customer;
EXPLAIN SELECT * FROM lab.customer WHERE c_name LIKE 'Customer#00000001%';
-- Giải thích: Với collation khác C, LIKE tiền tố cần text_pattern_ops.

-- Bài 3.5
-- LIKE ký tự đầu là %: WHERE c_name LIKE '%0010' có dùng index được không? Giải thích.
EXPLAIN SELECT * FROM lab.customer WHERE c_name LIKE '%0010';
-- Giải thích: Không: B-tree không tìm theo hậu tố; cần trigram (pg_trgm).

-- Bài 3.6
-- Partial index: chỉ index các đơn chưa hoàn tất (o_orderstatus = 'O'). So sánh kích thước với index đầy đủ.
CREATE INDEX idx_o_open ON lab.orders (o_orderdate) WHERE o_orderstatus = 'O';
SELECT pg_size_pretty(pg_relation_size('lab.idx_o_open')) AS partial, pg_size_pretty(pg_relation_size('lab.idx_o_orderdate')) AS full_idx;

-- Bài 3.7
-- Truy vấn nào dùng được partial index trên? Thử EXPLAIN hai biến thể (có và không có điều kiện o_orderstatus = 'O').
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'O' AND o_orderdate >= DATE '1998-01-01';
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate >= DATE '1998-01-01';
-- Giải thích: Điều kiện truy vấn phải suy ra được điều kiện của partial index.

-- Bài 3.8
-- Covering index: INCLUDE (o_totalprice) để truy vấn chỉ cần Index Only Scan.
CREATE INDEX idx_o_cust_cover ON lab.orders (o_custkey) INCLUDE (o_totalprice);
VACUUM (ANALYZE) lab.orders;
EXPLAIN SELECT o_custkey, o_totalprice FROM lab.orders WHERE o_custkey = 100;
-- Giải thích: Cần VACUUM để visibility map được cập nhật, Index Only Scan mới hiệu quả.

-- Bài 3.9
-- Unique index: tạo UNIQUE index trên c_custkey của lab.customer, thử chèn trùng.
CREATE UNIQUE INDEX ux_c_custkey ON lab.customer (c_custkey);
-- LỖI MONG ĐỢI: trùng khóa
INSERT INTO lab.customer SELECT * FROM lab.customer WHERE c_custkey = 1;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Đo chi phí ghi: INSERT 20000 dòng vào bảng không index và bảng có 4 index (dùng EXPLAIN ANALYZE, so sánh Execution Time).
CREATE TABLE lab.o_noidx AS SELECT * FROM public.orders WHERE false;
CREATE TABLE lab.o_idx AS SELECT * FROM public.orders WHERE false;
CREATE INDEX ON lab.o_idx (o_orderkey);
CREATE INDEX ON lab.o_idx (o_custkey);
CREATE INDEX ON lab.o_idx (o_orderdate);
CREATE INDEX ON lab.o_idx (o_totalprice);
EXPLAIN ANALYZE INSERT INTO lab.o_noidx SELECT * FROM public.orders LIMIT 20000;
EXPLAIN ANALYZE INSERT INTO lab.o_idx SELECT * FROM public.orders LIMIT 20000;
-- Giải thích: Index làm ghi chậm hơn, vì mỗi INSERT phải cập nhật mọi index.

-- Bài 4.2
-- Tìm index chưa từng được dùng: truy vấn pg_stat_user_indexes với idx_scan = 0.
SELECT relname, indexrelname, idx_scan FROM pg_stat_user_indexes WHERE schemaname = 'lab' AND idx_scan = 0 ORDER BY relname, indexrelname;
-- Giải thích: Index không dùng chỉ tốn chỗ và làm chậm ghi.

-- Bài 4.3
-- Index trùng lặp: tạo thêm idx_o_custkey_dup giống hệt idx_o_custkey. Viết truy vấn phát hiện hai index cùng định nghĩa cột.
CREATE INDEX idx_o_custkey_dup ON lab.orders (o_custkey);
SELECT indrelid::regclass AS bang, array_agg(indexrelid::regclass) AS cac_index FROM pg_index WHERE indrelid = 'lab.orders'::regclass GROUP BY indrelid, indkey HAVING count(*) > 1;

-- Bài 4.4
-- JOIN dùng index: so sánh EXPLAIN join lab.orders với lab.customer theo khóa trước và sau khi có index trên o_custkey (một khách cụ thể).
EXPLAIN SELECT c.c_name, o.o_orderkey FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey = 100;
-- Giải thích: Nested Loop với Index Scan phía orders.

-- Bài 4.5
-- Hash index: tạo hash index trên o_orderkey và nêu một hạn chế so với B-tree.
CREATE INDEX idx_o_hash ON lab.orders USING hash (o_orderkey);
EXPLAIN SELECT * FROM lab.orders WHERE o_orderkey = 1000;
-- Giải thích: Hash chỉ hỗ trợ so sánh bằng (=), không hỗ trợ range/ORDER BY và không dùng để UNIQUE.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sau khi tạo index trên cột có độ chọn lọc rất kém (o_orderstatus chỉ 3 giá trị), planner có dùng không? EXPLAIN WHERE o_orderstatus = 'F'.
CREATE INDEX idx_o_status ON lab.orders (o_orderstatus);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'F';
-- Giải thích: Thường vẫn Seq Scan vì khớp một phần lớn bảng.

-- Bài 5.2
-- Dự đoán: WHERE o_custkey::text = '100' có dùng idx_o_custkey không?
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey::text = '100';
-- Giải thích: Ép kiểu trên cột làm mất index; hãy ép giá trị: o_custkey = 100.

-- Bài 5.3
-- Dự đoán: WHERE o_custkey = 100 OR o_totalprice > 400000 có dùng index không? EXPLAIN.
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 OR o_totalprice > 400000;
-- Giải thích: OR cần BitmapOr nếu cả hai vế có index; không thì Seq Scan.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: DROP INDEX idx_o_custkey (lỗi vì thiếu schema khi search_path không có lab).
DROP INDEX IF EXISTS lab.idx_o_custkey_dup;
-- Giải thích: Luôn ghi rõ schema khi tên không nằm trong search_path.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Truy vấn dashboard: 20 đơn mới nhất của một khách hàng (o_custkey = 100) sắp theo o_orderdate DESC. Thiết kế index tối ưu và chứng minh bằng EXPLAIN (không có Sort).
CREATE INDEX idx_o_cust_date ON lab.orders (o_custkey, o_orderdate DESC);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 20;
-- Giải thích: Index ghép (lọc bằng, rồi sắp xếp) loại bỏ bước Sort. Ngày 9 sẽ đào sâu.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Index B-tree: tạo, đọc plan, đo hiệu quả" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Lưu kết quả plan và thời gian chạy.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Bảng tạo bằng CREATE TABLE AS không thừa kế PK/index.
--   • Seq Scan vì không có index.
--   • Mong đợi Index Scan hoặc Bitmap Index Scan, cost thấp hơn rất nhiều.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
