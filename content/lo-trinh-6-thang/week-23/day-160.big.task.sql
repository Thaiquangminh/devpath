-- =====================================================================
-- LAB NGÀY 160 — RÀ SOÁT QUERY HOT PATH, INDEX TRÙNG/THỪA, MIGRATION INDEX THEO SỐ LIỆU
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Danh sách tối ưu có đo đạc.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Tìm index có TIỀN TỐ nằm trong index khác (i1 ⊂ i3).
-- TODO


-- Bài 2.3
-- Index chưa bao giờ được dùng: idx_scan = 0 (sau khi đã chạy một thời gian đại diện).
-- TODO


-- Bài 2.4
-- Chạy một mẫu truy vấn đại diện rồi xem lại idx_scan để biết index nào đang gánh việc.
-- TODO


-- Bài 2.5
-- Index trên cột text dài (o_comment): kích thước và có ích không? Thử một truy vấn.
-- TODO


-- Bài 2.6
-- Index trên cột ít giá trị (o_orderstatus): có ích với truy vấn nào? Thử EXPLAIN các giá trị khác nhau.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Đề xuất dọn: viết các lệnh DROP INDEX CONCURRENTLY cho index trùng/dư (i2, i1) và chạy.
-- TODO


-- Bài 3.2
-- Kiểm chứng: truy vấn theo o_custkey vẫn dùng i3 sau khi bỏ i1, i2.
-- TODO


-- Bài 3.3
-- Đo chi phí ghi trước/sau khi dọn: INSERT 30000 dòng vào bản sao có 6 index so với bản sao có 3 index.
-- TODO


-- Bài 3.4
-- Index thiếu: truy vấn hot path "đơn mới nhất của khách" có dùng Index không bị Sort? EXPLAIN.
-- TODO


-- Bài 3.5
-- Partial index thay cho index cột ít giá trị: chỉ index đơn đang mở.
-- TODO


-- Bài 3.6
-- Bloat: ước lượng độ phình của index bằng pgstattuple nếu có; nếu không, so sánh kích thước sau REINDEX.
-- TODO


-- Bài 3.7
-- Foreign key thiếu index: tìm các FK không có index phủ cột tham chiếu (trong schema lab).
-- TODO


-- Bài 3.8
-- Thống kê bảng: số dòng chết (n_dead_tup) và lần autovacuum gần nhất.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Top query tốn tài nguyên: nếu pg_stat_statements có, viết truy vấn lấy top 10 theo total_exec_time (hoặc nêu cách bật).
-- TODO


-- Bài 4.2
-- Kế hoạch migration index an toàn: bảng các bước (tạo CONCURRENTLY → đo → bỏ index cũ → ghi lại).
-- TODO


-- Bài 4.3
-- Đo trước/sau cho hot path "báo cáo doanh thu theo tháng của 1 khách" khi thêm index INCLUDE.
-- TODO


-- Bài 4.4
-- Bảng "danh sách tối ưu có đo đạc": mỗi dòng gồm vấn đề, bằng chứng, hành động, kết quả. Điền cho 4 phát hiện của bài này.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: xóa index có idx_scan = 0 trên primary có an toàn không nếu replica phục vụ đọc?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: index UNIQUE/PK có idx_scan = 0 có nên xóa không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: tạo index CONCURRENTLY thất bại giữa chừng để lại gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: DROP INDEX CONCURRENTLY chạy trong BEGIN...COMMIT.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Rà soát CatHub: viết 5 truy vấn kiểm tra catalog bạn sẽ chạy định kỳ (index trùng, index không dùng, FK thiếu index, bloat bảng, dead tuple) thành một script và chạy thử trên lab.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
