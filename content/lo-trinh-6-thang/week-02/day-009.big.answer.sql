-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 009 — COMPOSITE INDEX: THỨ TỰ CỘT, LEFTMOST PREFIX, COVERING
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Ghi quy tắc chọn thứ tự cột dựa trên điều kiện truy vấn.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Làm trên lab.orders. Với mỗi bài EXPLAIN, ghi lại: có Index Scan không, có Sort không, Filter hay Index Cond.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
ANALYZE lab.orders;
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
-- Tạo index ghép (o_custkey, o_orderdate) và liệt kê các cột của nó qua pg_indexes.
CREATE INDEX idx_cd ON lab.orders (o_custkey, o_orderdate);
ANALYZE lab.orders;
SELECT indexdef FROM pg_indexes WHERE indexname = 'idx_cd';

-- Ví dụ 2:
-- Truy vấn lọc cả hai cột: o_custkey = 100 AND o_orderdate >= 1995-01-01. EXPLAIN.
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 AND o_orderdate >= DATE '1995-01-01';


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Chỉ lọc cột đầu o_custkey = 100: index có dùng được không?
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;
-- Giải thích: Có: leftmost prefix.

-- Bài 2.2
-- Chỉ lọc cột thứ hai o_orderdate = 1995-06-01: index (o_custkey, o_orderdate) có hiệu quả không?
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate = DATE '1995-06-01';
-- Giải thích: Thường không hiệu quả: không có tiền tố trái.

-- Bài 2.3
-- Hai thứ tự cột: tạo thêm index (o_orderdate, o_custkey). Cùng truy vấn bằng ở cả hai cột, planner chọn index nào?
CREATE INDEX idx_dc ON lab.orders (o_orderdate, o_custkey);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 AND o_orderdate = DATE '1995-06-01';

-- Bài 2.4
-- Quy tắc ESR (Equality, Sort, Range): viết WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5, EXPLAIN. Có Sort không?
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5;
-- Giải thích: Equality trên cột trước, Sort theo cột sau: không cần Sort.

-- Bài 2.5
-- Đảo lại: WHERE o_orderdate >= 1995-01-01 ORDER BY o_custkey LIMIT 5. Index (o_custkey, o_orderdate) có tránh được Sort không?
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate >= DATE '1995-01-01' ORDER BY o_custkey LIMIT 5;
-- Giải thích: Index sắp theo o_custkey nên có thể quét theo thứ tự, lọc o_orderdate bằng Filter.

-- Bài 2.6
-- Index Cond và Filter khác nhau thế nào? Lấy một ví dụ từ plan của bài trên và mô tả.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab.orders WHERE o_custkey = 100 AND o_totalprice > 100000;
-- Giải thích: Index Cond: điều kiện dùng để tìm trong index; Filter: lọc sau khi đọc dòng.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Range ở cột đầu chặn cột sau: WHERE o_custkey BETWEEN 100 AND 200 AND o_orderdate = 1995-06-01. Quan sát Index Cond.
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey BETWEEN 100 AND 200 AND o_orderdate = DATE '1995-06-01';
-- Giải thích: Sau cột range, các cột tiếp theo kém hiệu quả để thu hẹp phạm vi quét.

-- Bài 3.2
-- Covering: tạo (o_custkey, o_orderdate) INCLUDE (o_totalprice, o_orderstatus). Truy vấn chỉ chọn 3 cột đó có Index Only Scan không?
CREATE INDEX idx_cover ON lab.orders (o_custkey, o_orderdate) INCLUDE (o_totalprice, o_orderstatus);
VACUUM (ANALYZE) lab.orders;
EXPLAIN SELECT o_orderdate, o_totalprice, o_orderstatus FROM lab.orders WHERE o_custkey = 100;

-- Bài 3.3
-- Thêm SELECT * vào truy vấn trên: Index Only Scan còn không? Giải thích.
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100;
-- Giải thích: Không: cần các cột ngoài index nên phải truy cập bảng (heap).

-- Bài 3.4
-- INCLUDE khác với thêm cột vào khóa index chỗ nào? So sánh kích thước idx_cover và idx_cd.
SELECT indexrelname, pg_size_pretty(pg_relation_size(indexrelid)) FROM pg_stat_user_indexes WHERE schemaname='lab' AND relname='orders' ORDER BY 1;
-- Giải thích: Cột INCLUDE không dùng để tìm/sắp xếp, chỉ chứa dữ liệu kèm theo.

-- Bài 3.5
-- Partial + composite: index (o_custkey, o_orderdate) chỉ cho o_orderstatus = 'O'. Truy vấn nào dùng được?
CREATE INDEX idx_open_cd ON lab.orders (o_custkey, o_orderdate) WHERE o_orderstatus = 'O';
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 AND o_orderstatus = 'O' ORDER BY o_orderdate;

-- Bài 3.6
-- DESC/ASC hỗn hợp: ORDER BY o_custkey ASC, o_orderdate DESC cần index thế nào để khỏi Sort?
CREATE INDEX idx_mix ON lab.orders (o_custkey ASC, o_orderdate DESC);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders ORDER BY o_custkey ASC, o_orderdate DESC LIMIT 10;

-- Bài 3.7
-- Dùng LIMIT lớn và nhỏ: so sánh plan của ORDER BY o_custkey, o_orderdate LIMIT 10 và LIMIT 1000000.
EXPLAIN SELECT * FROM lab.orders ORDER BY o_custkey, o_orderdate LIMIT 10;
EXPLAIN SELECT * FROM lab.orders ORDER BY o_custkey, o_orderdate LIMIT 1000000;
-- Giải thích: Với LIMIT lớn, planner có thể chọn Seq Scan + Sort.

-- Bài 3.8
-- GROUP BY dùng index: GROUP BY o_custkey có thể quét theo index (GroupAggregate)? EXPLAIN.
EXPLAIN SELECT o_custkey, count(*) FROM lab.orders GROUP BY o_custkey;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Chọn thứ tự cột: đếm số giá trị phân biệt của o_custkey, o_orderdate, o_orderstatus để quyết định cột nào đứng trước.
SELECT count(DISTINCT o_custkey) AS custkey, count(DISTINCT o_orderdate) AS orderdate, count(DISTINCT o_orderstatus) AS status FROM lab.orders;
-- Giải thích: Cột dùng so sánh bằng và có độ chọn lọc cao thường đứng trước; nhưng ưu tiên theo mẫu truy vấn thực tế.

-- Bài 4.2
-- Index skip scan không có sẵn (PG < 18): mô phỏng "WHERE o_orderdate = x" khi index là (o_orderstatus, o_orderdate) bằng cách thêm điều kiện o_orderstatus IN ('F','O','P').
CREATE INDEX idx_sd ON lab.orders (o_orderstatus, o_orderdate);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate = DATE '1995-06-01';
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus IN ('F','O','P') AND o_orderdate = DATE '1995-06-01';
-- Giải thích: Liệt kê hết giá trị cột đầu giúp dùng được index; cách này chỉ hợp khi cột đầu ít giá trị.

-- Bài 4.3
-- Đo thật: so sánh Execution Time và Buffers khi chạy WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5 trước và sau khi xóa idx_cd/idx_cover/idx_mix.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5;
DROP INDEX lab.idx_cd, lab.idx_cover, lab.idx_mix, lab.idx_open_cd;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 5;

-- Bài 4.4
-- Index (a,b) đã có thì index (a) đơn lẻ là dư thừa. Viết lại nhận xét và xóa index dư của o_custkey (nếu có).
CREATE INDEX idx_only_cust ON lab.orders (o_custkey);
DROP INDEX lab.idx_only_cust;
-- Giải thích: Index ghép bắt đầu bằng a đã phục vụ truy vấn theo a (nhưng to hơn một chút).

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: WHERE o_custkey = 100 OR o_orderdate = 1995-06-01 với index (o_custkey,o_orderdate) và (o_orderdate,o_custkey): Bitmap or Seq Scan?
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 OR o_orderdate = DATE '1995-06-01';
-- Giải thích: Có thể BitmapOr dùng cả hai index.

-- Bài 5.2
-- Dự đoán: WHERE o_orderdate::date = ... với cột đã là date có gây khác biệt plan không?
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate::date = DATE '1995-06-01';
-- Giải thích: Ép về cùng kiểu là no-op nên không ảnh hưởng.

-- Bài 5.3
-- Dự đoán: nhiều index hơn có luôn tốt hơn không? Đo kích thước tổng index so với bảng.
SELECT pg_size_pretty(pg_relation_size('lab.orders')) AS bang, pg_size_pretty(pg_indexes_size('lab.orders')) AS cac_index;
-- Giải thích: Mỗi index tốn chỗ và chậm ghi; chỉ giữ index có mẫu truy vấn thật.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE INDEX ON lab.orders (o_custkey, o_custkey) (lặp cột) — tìm lỗi hoặc ý nghĩa.
CREATE INDEX idx_double ON lab.orders (o_custkey, o_orderkey);
-- Giải thích: Cột lặp vô nghĩa; có thể dùng cột khác để làm key phụ.

-- Bài 6.2
-- Sửa: WHERE o_custkey = 100 AND o_orderdate::text LIKE '1995%' để dùng được index theo ngày.
SELECT * FROM lab.orders WHERE o_custkey = 100 AND o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01';

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế index cho 3 truy vấn của CatHub (đơn theo khách, đơn theo ngày, đơn theo trạng thái+ngày) sao cho TỐI THIỂU số index. Dùng EXPLAIN chứng minh từng truy vấn.
CREATE INDEX idx_h_cust_date ON lab.orders (o_custkey, o_orderdate DESC);
CREATE INDEX idx_h_status_date ON lab.orders (o_orderstatus, o_orderdate DESC);
ANALYZE lab.orders;
EXPLAIN SELECT * FROM lab.orders WHERE o_custkey = 100 ORDER BY o_orderdate DESC LIMIT 20;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderstatus = 'O' ORDER BY o_orderdate DESC LIMIT 20;
EXPLAIN SELECT * FROM lab.orders WHERE o_orderdate >= DATE '1998-06-01';
-- Giải thích: Truy vấn theo ngày đơn thuần có thể dùng một trong hai index tùy phân bố; đo để quyết định có cần index thứ ba.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Composite index: thứ tự cột, leftmost prefix, covering" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Ghi quy tắc chọn thứ tự cột dựa trên điều kiện truy vấn.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Có: leftmost prefix.
--   • Thường không hiệu quả: không có tiền tố trái.
--   • Equality trên cột trước, Sort theo cột sau: không cần Sort.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
