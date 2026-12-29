-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 015 — TRANSACTION VÀ ACID: BEGIN, COMMIT, ROLLBACK, SAVEPOINT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Vẽ luồng transaction cho tạo đơn hoặc gửi tin nhắn.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
BEGIN;
UPDATE tai_khoan SET so_du = so_du - 300 WHERE id = 2;
UPDATE tai_khoan SET so_du = so_du + 300 WHERE id = 3;
ROLLBACK;
SELECT * FROM tai_khoan ORDER BY id;
-- Giải thích: ROLLBACK hủy toàn bộ thay đổi trong transaction.

-- Bài 2.2
-- LỖI MONG ĐỢI: chuyển 5000 từ Chi (số dư 0) sang An. Điều gì xảy ra với transaction?
BEGIN;
UPDATE tai_khoan SET so_du = so_du + 5000 WHERE id = 1;
-- LỖI MONG ĐỢI: CHECK so_du >= 0 bị vi phạm
UPDATE tai_khoan SET so_du = so_du - 5000 WHERE id = 3;
ROLLBACK;
SELECT * FROM tai_khoan ORDER BY id;
-- Giải thích: Sau lỗi, transaction rơi vào trạng thái aborted; mọi lệnh sau bị từ chối cho đến ROLLBACK.

-- Bài 2.3
-- Sau lỗi trong transaction, thử chạy SELECT: kết quả là gì?
BEGIN;
-- LỖI MONG ĐỢI
UPDATE tai_khoan SET so_du = -1 WHERE id = 1;
-- LỖI MONG ĐỢI: current transaction is aborted
SELECT 1;
ROLLBACK;
-- Giải thích: PostgreSQL bắt buộc ROLLBACK (khác một số DB khác).

-- Bài 2.4
-- Không có BEGIN: mỗi câu lệnh có là một transaction riêng không? Kiểm chứng bằng cách chạy một UPDATE hợp lệ rồi một UPDATE lỗi.
UPDATE tai_khoan SET so_du = so_du + 1 WHERE id = 1;
-- LỖI MONG ĐỢI
UPDATE tai_khoan SET so_du = -100 WHERE id = 2;
SELECT * FROM tai_khoan ORDER BY id;
-- Giải thích: Autocommit: câu đầu đã commit riêng.

-- Bài 2.5
-- Đọc trạng thái transaction hiện tại: xact_start và txid_current() trong và ngoài transaction.
SELECT now() = statement_timestamp() AS ngoai_tx;
BEGIN;
SELECT now() = statement_timestamp() AS trong_tx_cung_cau;
SELECT pg_sleep(0.1);
SELECT now() = statement_timestamp() AS trong_tx_sau_cho;
COMMIT;
SELECT txid_current() AS ngoai_tx_lan_1;
SELECT txid_current() AS ngoai_tx_lan_2;   -- khác số: mỗi câu là một transaction
BEGIN;
SELECT txid_current() AS txid, xact_start FROM pg_stat_activity WHERE pid = pg_backend_pid();
SELECT txid_current() AS txid, xact_start FROM pg_stat_activity WHERE pid = pg_backend_pid();   -- giống hệt câu trên
COMMIT;
-- Giải thích: now() trả thời điểm bắt đầu transaction, không đổi trong transaction.

-- Bài 2.6
-- SAVEPOINT: chuyển tiền hai bước, bước hai lỗi → ROLLBACK TO SAVEPOINT rồi COMMIT bước một.
BEGIN;
UPDATE tai_khoan SET so_du = so_du - 10 WHERE id = 1;
SAVEPOINT sp1;
-- LỖI MONG ĐỢI
UPDATE tai_khoan SET so_du = -1 WHERE id = 2;
ROLLBACK TO SAVEPOINT sp1;
UPDATE tai_khoan SET so_du = so_du + 10 WHERE id = 2;
COMMIT;
SELECT * FROM tai_khoan ORDER BY id;
-- Giải thích: Savepoint cho phép hủy từng phần mà không bỏ cả transaction.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Consistency: viết ràng buộc để tổng số dư không bao giờ âm và kiểm chứng tổng tiền không đổi sau một lần chuyển.
SELECT sum(so_du) AS tong_truoc FROM tai_khoan;
BEGIN;
UPDATE tai_khoan SET so_du = so_du - 50 WHERE id = 1;
UPDATE tai_khoan SET so_du = so_du + 50 WHERE id = 3;
COMMIT;
SELECT sum(so_du) AS tong_sau FROM tai_khoan;
-- Giải thích: Bảo toàn tổng là bất biến nghiệp vụ.

-- Bài 3.2
-- Thủ tục chuyển tiền bằng hàm PL/pgSQL chuyen_tien(tu, den, so_tien) kiểm tra đủ số dư và ném lỗi nếu không đủ.
CREATE OR REPLACE FUNCTION chuyen_tien(tu int, den int, so numeric) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF (SELECT so_du FROM tai_khoan WHERE id = tu FOR UPDATE) < so THEN
    RAISE EXCEPTION 'khong du so du';
  END IF;
  UPDATE tai_khoan SET so_du = so_du - so WHERE id = tu;
  UPDATE tai_khoan SET so_du = so_du + so WHERE id = den;
END $$;
SELECT chuyen_tien(1, 2, 100);
SELECT * FROM tai_khoan ORDER BY id;
-- Giải thích: Hàm chạy trong transaction của người gọi; RAISE làm hủy cả transaction.

-- Bài 3.3
-- Gọi hàm với số tiền quá lớn và bắt lỗi bằng khối EXCEPTION.
DO $$
BEGIN
  PERFORM chuyen_tien(3, 1, 999999);
EXCEPTION WHEN OTHERS THEN
  INSERT INTO nhat_ky (noi_dung) VALUES ('chuyen tien that bai: ' || SQLERRM);
END $$;
SELECT noi_dung FROM nhat_ky;
-- Giải thích: Khối EXCEPTION tạo savepoint ngầm, hủy phần thay đổi trong khối nhưng vẫn ghi nhật ký.

-- Bài 3.4
-- Isolation cơ bản: mặc định của PostgreSQL là gì? Truy vấn SHOW.
SHOW default_transaction_isolation;
SHOW transaction_isolation;
-- Giải thích: Mặc định READ COMMITTED.

-- Bài 3.5
-- Atomic nhiều bảng: ghi nhật ký và cập nhật số dư trong cùng một transaction. ROLLBACK thì cả nhật ký biến mất.
BEGIN;
UPDATE tai_khoan SET so_du = so_du - 1 WHERE id = 1;
INSERT INTO nhat_ky (noi_dung) VALUES ('thu thu nghiem');
ROLLBACK;
SELECT count(*) FROM nhat_ky WHERE noi_dung = 'thu thu nghiem';

-- Bài 3.6
-- DDL có transactional không? Tạo bảng trong BEGIN rồi ROLLBACK.
BEGIN;
CREATE TABLE tam_ddl (id int);
ROLLBACK;
SELECT to_regclass('lab.tam_ddl') AS ton_tai;
-- Giải thích: PostgreSQL hỗ trợ DDL trong transaction (khác MySQL).

-- Bài 3.7
-- SEQUENCE có được ROLLBACK không? Thử nextval trong transaction rồi rollback.
SELECT nextval('nhat_ky_id_seq') AS a;
BEGIN;
SELECT nextval('nhat_ky_id_seq') AS b;
ROLLBACK;
SELECT nextval('nhat_ky_id_seq') AS c;
-- Giải thích: Sequence không rollback nên số có thể bị "lỗ".

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Durability: giải thích synchronous_commit và xem giá trị hiện tại; thử SET LOCAL synchronous_commit = off trong transaction.
SHOW synchronous_commit;
BEGIN;
SET LOCAL synchronous_commit = off;
UPDATE tai_khoan SET so_du = so_du WHERE id = 1;
COMMIT;
-- Giải thích: off: nhanh hơn nhưng có thể mất vài giao dịch cuối nếu crash (không hỏng dữ liệu).

-- Bài 4.2
-- Savepoint lồng nhau: tạo sp_a, sp_b, rollback về sp_a và kiểm chứng thay đổi giữa hai savepoint biến mất.
BEGIN;
INSERT INTO nhat_ky (noi_dung) VALUES ('1');
SAVEPOINT sp_a;
INSERT INTO nhat_ky (noi_dung) VALUES ('2');
SAVEPOINT sp_b;
INSERT INTO nhat_ky (noi_dung) VALUES ('3');
ROLLBACK TO sp_a;
SELECT noi_dung FROM nhat_ky WHERE noi_dung IN ('1','2','3') ORDER BY id;
ROLLBACK;

-- Bài 4.3
-- Transaction chỉ đọc: BEGIN READ ONLY rồi thử UPDATE.
BEGIN READ ONLY;
SELECT 1;
-- LỖI MONG ĐỢI
UPDATE tai_khoan SET so_du = 0 WHERE id = 1;
ROLLBACK;
-- Giải thích: Hữu ích cho báo cáo; có thể gửi tới read replica.

-- Bài 4.4
-- Transaction dài nguy hiểm thế nào? Tìm các transaction đang mở lâu qua pg_stat_activity.
SELECT pid, state, now() - xact_start AS tuoi FROM pg_stat_activity WHERE xact_start IS NOT NULL ORDER BY xact_start LIMIT 5;
-- Giải thích: Transaction dài giữ lock, ngăn VACUUM dọn dead tuple.

-- Bài 4.5
-- Timeout cho transaction: SET LOCAL idle_in_transaction_session_timeout và statement_timeout.
BEGIN;
SET LOCAL statement_timeout = '2s';
SET LOCAL idle_in_transaction_session_timeout = '5s';
SHOW statement_timeout;
COMMIT;
-- Giải thích: Đặt timeout ở cấp ứng dụng/role để tránh transaction treo.

-- Bài 4.6
-- INSERT ... RETURNING trong transaction: chèn nhật ký và lấy id để dùng tiếp trong cùng transaction.
BEGIN;
WITH n AS (INSERT INTO nhat_ky (noi_dung) VALUES ('bat dau') RETURNING id)
SELECT id FROM n;
COMMIT;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: COMMIT sau transaction đã aborted làm gì?
BEGIN;
-- LỖI MONG ĐỢI
SELECT 1/0;
COMMIT;
SELECT 'sau COMMIT' AS ghi_chu;
-- Giải thích: COMMIT trên transaction aborted thực chất là ROLLBACK (trả về "ROLLBACK").

-- Bài 5.2
-- Dự đoán: hai lệnh BEGIN liên tiếp gây gì?
BEGIN;
BEGIN;
COMMIT;
-- Giải thích: Cảnh báo "there is already a transaction in progress", không lồng nhau.

-- Bài 5.3
-- Dự đoán: ứng dụng quên COMMIT sau khi UPDATE thì phiên khác thấy gì? Giải thích bằng comment.
SELECT 'Session khác chỉ thấy dữ liệu đã COMMIT; dòng bị UPDATE cũng bị khóa ghi' AS ghi_chu;
-- Giải thích: Quên COMMIT làm giữ lock và rò rỉ connection trong pool.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: BEGIN TRANSACTION; UPDATE ...; END TRANSACTION; — kiểm tra xem END có hợp lệ không.
BEGIN TRANSACTION;
UPDATE tai_khoan SET so_du = so_du WHERE id = 1;
END TRANSACTION;
-- Giải thích: END là bí danh của COMMIT trong PostgreSQL.

-- Bài 6.2
-- Sửa: ROLLBACK TO sp9 khi chưa có savepoint sp9.
BEGIN;
SAVEPOINT sp9;
ROLLBACK TO sp9;
COMMIT;
-- Giải thích: Phải tạo savepoint trước khi rollback tới nó.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết luồng "nhận nuôi mèo" an toàn: trừ phí 50 từ ví, ghi đơn, đánh dấu mèo đã nhận — tất cả hoặc không gì cả. Dùng transaction, kiểm tra điều kiện và ROLLBACK khi thất bại.
CREATE TABLE cats (id int PRIMARY KEY, tt text NOT NULL DEFAULT 'available');
CREATE TABLE don_nhan (id serial PRIMARY KEY, user_id int, cat_id int);
INSERT INTO cats VALUES (1,'available');
BEGIN;
UPDATE tai_khoan SET so_du = so_du - 50 WHERE id = 1;
INSERT INTO don_nhan (user_id, cat_id) VALUES (1, 1);
UPDATE cats SET tt = 'adopted' WHERE id = 1 AND tt = 'available';
COMMIT;
SELECT * FROM cats;
-- Giải thích: Ở tầng ứng dụng kiểm tra số dòng UPDATE affected = 1, nếu 0 thì ROLLBACK (mèo đã bị người khác nhận).

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Hai UPDATE nhận hoặc cùng thành công hoặc cùng bị hủy (Atomicity).
--   • ROLLBACK hủy toàn bộ thay đổi trong transaction.
--   • Sau lỗi, transaction rơi vào trạng thái aborted; mọi lệnh sau bị từ chối cho đến ROLLBACK.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
