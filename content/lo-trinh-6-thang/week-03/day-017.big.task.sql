-- =====================================================================
-- LAB NGÀY 017 — LOCKS, SELECT FOR UPDATE, SKIP LOCKED VÀ DEADLOCK
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Ghi cách giảm nguy cơ deadlock.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Các bài "HAI PHIÊN" cần hai cửa sổ psql (A, B); trong file đáp án chúng là comment. Phần một phiên chạy được trực tiếp.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS viec, meo;
CREATE TABLE meo (id int PRIMARY KEY, ten text, tt text NOT NULL DEFAULT 'available');
INSERT INTO meo SELECT g, 'Meo ' || g FROM generate_series(1,10) g;
CREATE TABLE viec (id serial PRIMARY KEY, noi_dung text, tt text NOT NULL DEFAULT 'cho', worker text);
INSERT INTO viec (noi_dung) SELECT 'viec ' || g FROM generate_series(1,10) g;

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
-- Lấy pid của phiên hiện tại và liệt kê các lock của nó trong pg_locks.
SELECT pg_backend_pid() AS pid;
SELECT locktype, mode, granted FROM pg_locks WHERE pid = pg_backend_pid() ORDER BY locktype;

-- Ví dụ 2:
-- UPDATE một dòng trong BEGIN rồi xem lock (RowExclusiveLock trên bảng, ExclusiveLock trên transactionid).
BEGIN;
UPDATE meo SET ten = 'X' WHERE id = 1;
SELECT locktype, relation::regclass, mode, granted FROM pg_locks WHERE pid = pg_backend_pid() AND locktype IN ('relation','transactionid');
ROLLBACK;
-- Giải thích: Khóa dòng không hiện trong pg_locks (lưu ở tuple header); transactionid đại diện.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- HAI PHIÊN — A UPDATE meo id = 1 (chưa commit), B UPDATE cùng dòng. Điều gì xảy ra với B?
-- TODO


-- Bài 2.2
-- HAI PHIÊN — A UPDATE id = 1, B UPDATE id = 2. Có chặn nhau không?
-- TODO


-- Bài 2.3
-- HAI PHIÊN — A UPDATE id = 1 (chưa commit), B SELECT id = 1. B có bị chặn không?
-- TODO


-- Bài 2.4
-- SELECT ... FOR UPDATE: khóa dòng id = 3 để phiên khác không sửa được.
-- TODO


-- Bài 2.5
-- Các mức khóa dòng: FOR UPDATE, FOR NO KEY UPDATE, FOR SHARE, FOR KEY SHARE. Liệt kê và nêu khi nào dùng.
-- TODO


-- Bài 2.6
-- NOWAIT: HAI PHIÊN — B dùng FOR UPDATE NOWAIT trên dòng A đang khóa. Kết quả?
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Hàng đợi công việc: lấy 1 việc chưa ai nhận và đánh dấu worker = 'w1' trong MỘT câu lệnh với FOR UPDATE SKIP LOCKED.
-- TODO


-- Bài 3.2
-- HAI PHIÊN — A giữ khóa dòng viec id nhỏ nhất, B chạy truy vấn SKIP LOCKED. B lấy dòng nào?
-- TODO


-- Bài 3.3
-- Lấy 3 việc cùng lúc cho worker w2 bằng SKIP LOCKED.
-- TODO


-- Bài 3.4
-- Nhận nuôi mèo an toàn: UPDATE meo SET tt = 'adopted' WHERE id = 5 AND tt = 'available'. Kiểm tra số dòng ảnh hưởng để biết ai thắng.
-- TODO


-- Bài 3.5
-- Xem ai đang chờ ai: viết truy vấn pg_locks join pg_stat_activity tìm lock chưa được cấp (granted = false).
-- TODO


-- Bài 3.6
-- pg_blocking_pids(): tìm các phiên đang bị chặn và phiên chặn chúng.
-- TODO


-- Bài 3.7
-- lock_timeout: đặt 2 giây rồi kể lại điều gì xảy ra nếu phải chờ lâu hơn.
-- TODO


-- Bài 3.8
-- Advisory lock: pg_advisory_xact_lock(42) để tuần tự hóa một thao tác nghiệp vụ.
-- TODO


-- Bài 3.9
-- pg_try_advisory_lock: thử lấy khóa không chờ, trả true/false.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Deadlock: HAI PHIÊN — A khóa id=1 rồi id=2, B khóa id=2 rồi id=1 xen kẽ. Dự đoán kết quả.
-- TODO


-- Bài 4.2
-- Cách phòng deadlock: luôn khóa các dòng theo thứ tự id tăng dần. Viết lệnh khóa hai dòng theo thứ tự bất kể tham số.
-- TODO


-- Bài 4.3
-- Xem deadlock_timeout hiện tại và tham số log_lock_waits.
-- TODO


-- Bài 4.4
-- Khóa bảng: LOCK TABLE meo IN SHARE MODE và các mức khóa bảng; xem lock đã giữ.
-- TODO


-- Bài 4.5
-- DDL và lock: HAI PHIÊN — A mở transaction đọc meo (giữ ACCESS SHARE), B chạy ALTER TABLE ... ADD COLUMN rồi C chạy SELECT. Chuyện gì xảy ra với C?
-- TODO


-- Bài 4.6
-- Migration an toàn: dùng lock_timeout và thử lại cho ALTER TABLE.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: FOR UPDATE trong truy vấn có JOIN khóa những dòng nào? Thử OF meo.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: SELECT ... FOR UPDATE với LIMIT và ORDER BY có đảm bảo thứ tự khóa không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: transaction treo "idle in transaction" giữ khóa. Tìm chúng.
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
-- Sửa: SELECT * FROM meo FOR UPDATE; chạy ngoài transaction — khóa kéo dài bao lâu?
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "worker lấy việc" an toàn cho nhiều worker: hàm lay_viec(worker text) trả về một dòng việc bằng SKIP LOCKED, đánh dấu đang làm, và đo số việc còn lại.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Locks, SELECT FOR UPDATE, SKIP LOCKED và deadlock" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Ghi cách giảm nguy cơ deadlock.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
