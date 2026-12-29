-- =====================================================================
-- LAB NGÀY 015 — TRANSACTION VÀ ACID: BEGIN, COMMIT, ROLLBACK, SAVEPOINT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Vẽ luồng transaction cho tạo đơn hoặc gửi tin nhắn.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Làm trong schema lab với bảng tai_khoan (số dư). Mọi bài đều chạy được trong MỘT phiên psql.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS tai_khoan, nhat_ky;
CREATE TABLE tai_khoan (id int PRIMARY KEY, ten text NOT NULL, so_du numeric(12,2) NOT NULL CHECK (so_du >= 0));
CREATE TABLE nhat_ky (id serial PRIMARY KEY, noi_dung text, luc timestamptz DEFAULT now());
INSERT INTO tai_khoan VALUES (1,'An',1000),(2,'Bình',500),(3,'Chi',0);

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
-- Xem số dư ban đầu của cả ba tài khoản.
SELECT * FROM tai_khoan ORDER BY id;

-- Ví dụ 2:
-- Chuyển 200 từ An sang Bình trong một transaction và COMMIT.
BEGIN;
UPDATE tai_khoan SET so_du = so_du - 200 WHERE id = 1;
UPDATE tai_khoan SET so_du = so_du + 200 WHERE id = 2;
COMMIT;
SELECT * FROM tai_khoan ORDER BY id;
-- Giải thích: Hai UPDATE nhận hoặc cùng thành công hoặc cùng bị hủy (Atomicity).


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Chuyển 300 từ Bình sang Chi nhưng ROLLBACK. Số dư sau đó thế nào?
-- TODO


-- Bài 2.2
-- LỖI MONG ĐỢI: chuyển 5000 từ Chi (số dư 0) sang An. Điều gì xảy ra với transaction?
-- TODO


-- Bài 2.3
-- Sau lỗi trong transaction, thử chạy SELECT: kết quả là gì?
-- TODO


-- Bài 2.4
-- Không có BEGIN: mỗi câu lệnh có là một transaction riêng không? Kiểm chứng bằng cách chạy một UPDATE hợp lệ rồi một UPDATE lỗi.
-- TODO


-- Bài 2.5
-- Đọc trạng thái transaction hiện tại: xact_start và txid_current() trong và ngoài transaction.
-- TODO


-- Bài 2.6
-- SAVEPOINT: chuyển tiền hai bước, bước hai lỗi → ROLLBACK TO SAVEPOINT rồi COMMIT bước một.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Consistency: viết ràng buộc để tổng số dư không bao giờ âm và kiểm chứng tổng tiền không đổi sau một lần chuyển.
-- TODO


-- Bài 3.2
-- Thủ tục chuyển tiền bằng hàm PL/pgSQL chuyen_tien(tu, den, so_tien) kiểm tra đủ số dư và ném lỗi nếu không đủ.
-- TODO


-- Bài 3.3
-- Gọi hàm với số tiền quá lớn và bắt lỗi bằng khối EXCEPTION.
-- TODO


-- Bài 3.4
-- Isolation cơ bản: mặc định của PostgreSQL là gì? Truy vấn SHOW.
-- TODO


-- Bài 3.5
-- Atomic nhiều bảng: ghi nhật ký và cập nhật số dư trong cùng một transaction. ROLLBACK thì cả nhật ký biến mất.
-- TODO


-- Bài 3.6
-- DDL có transactional không? Tạo bảng trong BEGIN rồi ROLLBACK.
-- TODO


-- Bài 3.7
-- SEQUENCE có được ROLLBACK không? Thử nextval trong transaction rồi rollback.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Durability: giải thích synchronous_commit và xem giá trị hiện tại; thử SET LOCAL synchronous_commit = off trong transaction.
-- TODO


-- Bài 4.2
-- Savepoint lồng nhau: tạo sp_a, sp_b, rollback về sp_a và kiểm chứng thay đổi giữa hai savepoint biến mất.
-- TODO


-- Bài 4.3
-- Transaction chỉ đọc: BEGIN READ ONLY rồi thử UPDATE.
-- TODO


-- Bài 4.4
-- Transaction dài nguy hiểm thế nào? Tìm các transaction đang mở lâu qua pg_stat_activity.
-- TODO


-- Bài 4.5
-- Timeout cho transaction: SET LOCAL idle_in_transaction_session_timeout và statement_timeout.
-- TODO


-- Bài 4.6
-- INSERT ... RETURNING trong transaction: chèn nhật ký và lấy id để dùng tiếp trong cùng transaction.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: COMMIT sau transaction đã aborted làm gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: hai lệnh BEGIN liên tiếp gây gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: ứng dụng quên COMMIT sau khi UPDATE thì phiên khác thấy gì? Giải thích bằng comment.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: BEGIN TRANSACTION; UPDATE ...; END TRANSACTION; — kiểm tra xem END có hợp lệ không.
-- TODO


-- Bài 6.2
-- Sửa: ROLLBACK TO sp9 khi chưa có savepoint sp9.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết luồng "nhận nuôi mèo" an toàn: trừ phí 50 từ ví, ghi đơn, đánh dấu mèo đã nhận — tất cả hoặc không gì cả. Dùng transaction, kiểm tra điều kiện và ROLLBACK khi thất bại.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Transaction và ACID: BEGIN, COMMIT, ROLLBACK, SAVEPOINT" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Vẽ luồng transaction cho tạo đơn hoặc gửi tin nhắn.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
