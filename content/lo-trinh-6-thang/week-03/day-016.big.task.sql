-- =====================================================================
-- LAB NGÀY 016 — ISOLATION LEVELS: READ COMMITTED, REPEATABLE READ, SERIALIZABLE
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết ví dụ ngắn cho ít nhất 2 anomaly.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Các bài "HAI PHIÊN" cần mở 2 cửa sổ psql (A và B) và chạy xen kẽ theo thứ tự trong comment. Trong file đáp án, phần HAI PHIÊN được viết thành comment; phần một phiên chạy được trực tiếp.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS so_du, don;
CREATE TABLE so_du (id int PRIMARY KEY, ten text, tien numeric NOT NULL);
INSERT INTO so_du VALUES (1,'An',100),(2,'Bình',100);
CREATE TABLE don (id serial PRIMARY KEY, nhom int, gia int);
INSERT INTO don (nhom, gia) VALUES (1,10),(1,20),(2,30);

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
-- Xem isolation level mặc định và cách đổi cho một transaction.
SHOW transaction_isolation;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SHOW transaction_isolation;
COMMIT;
-- Giải thích: Có thể đặt bằng BEGIN ISOLATION LEVEL ..., hoặc SET TRANSACTION ISOLATION LEVEL ngay sau BEGIN.

-- Ví dụ 2:
-- PostgreSQL có READ UNCOMMITTED không? Thử và đọc kết quả.
BEGIN ISOLATION LEVEL READ UNCOMMITTED;
SHOW transaction_isolation;
COMMIT;
-- Giải thích: Chấp nhận cú pháp nhưng hoạt động như READ COMMITTED (không có dirty read).


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Dirty read: HAI PHIÊN — A cập nhật chưa commit, B có đọc thấy không (READ COMMITTED)?
-- TODO


-- Bài 2.2
-- Non-repeatable read (READ COMMITTED): HAI PHIÊN — B đọc hai lần, A commit xen giữa.
-- TODO


-- Bài 2.3
-- Repeatable read: lặp lại bài trên với B ở REPEATABLE READ. B thấy gì?
-- TODO


-- Bài 2.4
-- Phantom read (READ COMMITTED): HAI PHIÊN — B đếm đơn của nhóm 1 hai lần, A chèn thêm xen giữa.
-- TODO


-- Bài 2.5
-- Phantom ở REPEATABLE READ của PostgreSQL: có xảy ra không?
-- TODO


-- Bài 2.6
-- Lập bảng 4 mức isolation (READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ, SERIALIZABLE) × (dirty, non-repeatable, phantom) theo chuẩn SQL và theo PostgreSQL.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Lost update (READ COMMITTED): HAI PHIÊN cùng đọc tien = 100 rồi cùng ghi tien = 100 + 10. Kết quả cuối?
-- TODO


-- Bài 3.2
-- Sửa lost update bằng UPDATE tương đối: tien = tien + 10 và bằng SELECT ... FOR UPDATE.
-- TODO


-- Bài 3.3
-- Lost update ở REPEATABLE READ: HAI PHIÊN — B ghi dòng đã bị A sửa sau snapshot của B. Điều gì xảy ra?
-- TODO


-- Bài 3.4
-- Write skew kinh điển (bác sĩ trực): bảng truc(ten, dang_truc), quy tắc luôn có ≥ 1 người trực. Tạo bảng và dữ liệu.
-- TODO


-- Bài 3.5
-- HAI PHIÊN ở REPEATABLE READ: cả An và Bình cùng kiểm tra "còn ≥ 2 người trực" rồi mỗi người tự rút. Kết quả?
-- TODO


-- Bài 3.6
-- Chạy lại bài write skew với SERIALIZABLE. Một transaction sẽ gặp lỗi gì?
-- TODO


-- Bài 3.7
-- Giải pháp khác cho write skew ở REPEATABLE READ: khóa các dòng điều kiện bằng SELECT ... FOR UPDATE.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Đặt mặc định isolation cho phiên: SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL REPEATABLE READ rồi đọc lại.
-- TODO


-- Bài 4.2
-- SERIALIZABLE READ ONLY DEFERRABLE: dùng cho báo cáo dài và giải thích lợi ích.
-- TODO


-- Bài 4.3
-- Xem predicate lock của SERIALIZABLE qua pg_locks (mode = SIReadLock).
-- TODO


-- Bài 4.4
-- Viết hàm thử lại (retry) bằng PL/pgSQL bắt serialization_failure tối đa 3 lần.
-- TODO


-- Bài 4.5
-- Snapshot trong REPEATABLE READ bắt đầu khi nào? Chứng minh bằng txid_snapshot_xmin sau BEGIN và sau câu lệnh đầu tiên.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: SET TRANSACTION ISOLATION LEVEL gọi sau câu SELECT đầu tiên của transaction có lỗi không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: ứng dụng nhận lỗi 40001 nhưng không retry thì hậu quả gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: SERIALIZABLE có luôn chậm hơn nhiều không? Đo thời gian 1000 SELECT đơn giản ở hai mức.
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
-- Sửa: SET TRANSACTION ISOLATION LEVEL SERIALIZABLE; chạy ngoài transaction không có tác dụng như mong muốn.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Chọn isolation level cho 3 tình huống của CatHub: (1) hiển thị danh sách mèo, (2) nhận nuôi mèo (mỗi mèo một người), (3) báo cáo doanh thu cuối ngày. Viết bảng quyết định kèm lý do.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Isolation levels: READ COMMITTED, REPEATABLE READ, SERIALIZABLE" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết ví dụ ngắn cho ít nhất 2 anomaly.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
