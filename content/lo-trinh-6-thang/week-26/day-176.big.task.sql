-- =====================================================================
-- LAB NGÀY 176 — ÔN DATABASE: INDEX, QUERY PLAN, TRANSACTION, ISOLATION, CONCURRENCY (KHÔNG XEM TÀI LIỆU)
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Một trang database cheat sheet.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Giải thích: Index Scan, Bitmap Heap Scan, Index Only Scan, Seq Scan khác nhau thế nào? Bảng tóm tắt.
-- TODO


-- Bài 2.3
-- Đọc plan: viết 4 thứ bạn kiểm tra đầu tiên trong EXPLAIN ANALYZE (và chạy một ví dụ).
-- TODO


-- Bài 2.4
-- ACID: mỗi chữ cái trong một câu, kèm cơ chế trong PostgreSQL.
-- TODO


-- Bài 2.5
-- Bốn mức isolation chuẩn: hiện tượng nào xảy ra ở PostgreSQL (dirty, non-repeatable, phantom, write skew)?
-- TODO


-- Bài 2.6
-- Chứng minh lost update ở mức READ COMMITTED bằng comment HAI PHIÊN, và hai cách sửa.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Giải thích MVCC trong 3 câu và xem xmin/xmax của một dòng trước/sau UPDATE.
-- TODO


-- Bài 3.2
-- Giải thích VACUUM/autovacuum và vì sao transaction dài làm bảng phình. Truy vấn xem dead tuple.
-- TODO


-- Bài 3.3
-- Deadlock: mô tả kịch bản 2 transaction và cách phòng.
-- TODO


-- Bài 3.4
-- Dùng FOR UPDATE SKIP LOCKED làm hàng đợi: viết truy vấn và nêu lý do không dùng SELECT rồi UPDATE riêng.
-- TODO


-- Bài 3.5
-- Optimistic concurrency: viết UPDATE có version và nêu mã HTTP khi 0 dòng.
-- TODO


-- Bài 3.6
-- Idempotency: viết INSERT ON CONFLICT chống tạo đơn trùng khi client retry.
-- TODO


-- Bài 3.7
-- Phân trang: so sánh OFFSET và keyset, nêu khi nào dùng OFFSET được.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Thiết kế: bạn chọn isolation nào cho "chuyển tiền", "danh sách sản phẩm", "báo cáo cuối ngày" và vì sao?
-- TODO


-- Bài 4.2
-- Write skew: nêu ví dụ bác sĩ trực và hai cách khắc phục (SERIALIZABLE hoặc khóa dòng điều kiện).
-- TODO


-- Bài 4.3
-- Index ghép (a,b,c): nêu 5 truy vấn dùng được và 3 truy vấn không dùng hiệu quả.
-- TODO


-- Bài 4.4
-- Index không đủ: liệt kê 5 cách tối ưu khác ngoài thêm index.
-- TODO


-- Bài 4.5
-- Kịch bản phỏng vấn: "API danh sách chậm khi dữ liệu tăng 10 lần". Viết quy trình điều tra 6 bước.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: SELECT count(*) trên bảng 100 triệu dòng nhanh hay chậm? Cách tránh.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: NOT IN với subquery có NULL trả gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: sau lỗi trong transaction, các lệnh tiếp theo chạy thế nào?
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
-- Sửa: câu hỏi phỏng vấn "đọc rồi ghi" gây lost update; viết lại thành một UPDATE nguyên tử.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "Database cheat sheet" một trang: 10 mục (index, plan, scan, join, transaction, isolation, lock, MVCC, idempotency, migration) mỗi mục 1–2 dòng cốt lõi + 1 lệnh minh họa.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
