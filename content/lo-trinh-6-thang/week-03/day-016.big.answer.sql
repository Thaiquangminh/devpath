-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 016 — ISOLATION LEVELS: READ COMMITTED, REPEATABLE READ, SERIALIZABLE
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết ví dụ ngắn cho ít nhất 2 anomaly.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
-- A: BEGIN; UPDATE so_du SET tien = 0 WHERE id = 1;
-- B: SELECT tien FROM so_du WHERE id = 1;   -- vẫn 100
-- A: ROLLBACK;
SELECT 'B không bao giờ thấy 0: PG không có dirty read' AS ket_luan;
-- Giải thích: PostgreSQL không bao giờ cho dirty read.

-- Bài 2.2
-- Non-repeatable read (READ COMMITTED): HAI PHIÊN — B đọc hai lần, A commit xen giữa.
-- B: BEGIN; SELECT tien FROM so_du WHERE id = 1;   -- 100
-- A: UPDATE so_du SET tien = 150 WHERE id = 1;  (autocommit)
-- B: SELECT tien FROM so_du WHERE id = 1;   -- 150 (khác lần đầu)
-- B: COMMIT;
SELECT 'READ COMMITTED: mỗi câu lệnh thấy snapshot mới' AS ket_luan;
-- Giải thích: Mỗi câu lệnh có snapshot riêng.

-- Bài 2.3
-- Repeatable read: lặp lại bài trên với B ở REPEATABLE READ. B thấy gì?
-- B: BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT tien FROM so_du WHERE id = 1;  -- 100
-- A: UPDATE so_du SET tien = 150 WHERE id = 1;
-- B: SELECT tien FROM so_du WHERE id = 1;  -- vẫn 100
-- B: COMMIT; SELECT tien FROM so_du WHERE id = 1;  -- 150
SELECT 'REPEATABLE READ: snapshot cố định từ câu lệnh đầu tiên' AS ket_luan;
-- Giải thích: Snapshot lấy ở câu lệnh đầu tiên, không phải ở BEGIN.

-- Bài 2.4
-- Phantom read (READ COMMITTED): HAI PHIÊN — B đếm đơn của nhóm 1 hai lần, A chèn thêm xen giữa.
-- B: BEGIN; SELECT count(*) FROM don WHERE nhom = 1;   -- 2
-- A: INSERT INTO don (nhom, gia) VALUES (1, 5);
-- B: SELECT count(*) FROM don WHERE nhom = 1;   -- 3 (phantom)
-- B: COMMIT;
SELECT 'Có phantom ở READ COMMITTED' AS ket_luan;

-- Bài 2.5
-- Phantom ở REPEATABLE READ của PostgreSQL: có xảy ra không?
-- B: BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT count(*) FROM don WHERE nhom = 1;
-- A: INSERT INTO don (nhom, gia) VALUES (1, 5);
-- B: SELECT count(*) FROM don WHERE nhom = 1;  -- không đổi
-- B: COMMIT;
SELECT 'PG REPEATABLE READ không có phantom (mạnh hơn chuẩn SQL)' AS ket_luan;

-- Bài 2.6
-- Lập bảng 4 mức isolation (READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ, SERIALIZABLE) × (dirty, non-repeatable, phantom) theo chuẩn SQL và theo PostgreSQL.
SELECT * FROM (VALUES
 ('READ UNCOMMITTED','có thể (chuẩn) / không (PG)','có thể','có thể'),
 ('READ COMMITTED','không','có thể','có thể'),
 ('REPEATABLE READ','không','không','có thể (chuẩn) / không (PG)'),
 ('SERIALIZABLE','không','không','không')
) t(muc, dirty, non_repeatable, phantom);

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Lost update (READ COMMITTED): HAI PHIÊN cùng đọc tien = 100 rồi cùng ghi tien = 100 + 10. Kết quả cuối?
-- A: BEGIN; SELECT tien FROM so_du WHERE id = 1;     -- 100
-- B: BEGIN; SELECT tien FROM so_du WHERE id = 1;     -- 100
-- A: UPDATE so_du SET tien = 110 WHERE id = 1; COMMIT;
-- B: UPDATE so_du SET tien = 110 WHERE id = 1; COMMIT;   -- ghi đè, mất 10 của A
SELECT 'Cách đúng: UPDATE so_du SET tien = tien + 10 (nguyên tử) hoặc SELECT ... FOR UPDATE' AS ket_luan;
-- Giải thích: Đọc rồi ghi giá trị tính ở ứng dụng gây lost update.

-- Bài 3.2
-- Sửa lost update bằng UPDATE tương đối: tien = tien + 10 và bằng SELECT ... FOR UPDATE.
UPDATE so_du SET tien = tien + 10 WHERE id = 1;
BEGIN;
SELECT tien FROM so_du WHERE id = 1 FOR UPDATE;
UPDATE so_du SET tien = tien + 10 WHERE id = 1;
COMMIT;
SELECT * FROM so_du ORDER BY id;
-- Giải thích: FOR UPDATE khóa dòng, phiên khác phải chờ.

-- Bài 3.3
-- Lost update ở REPEATABLE READ: HAI PHIÊN — B ghi dòng đã bị A sửa sau snapshot của B. Điều gì xảy ra?
-- B: BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT tien FROM so_du WHERE id = 1;
-- A: UPDATE so_du SET tien = tien + 10 WHERE id = 1;
-- B: UPDATE so_du SET tien = tien + 5 WHERE id = 1;
--    ERROR: could not serialize access due to concurrent update
-- B: ROLLBACK;  (ứng dụng phải thử lại cả transaction)
SELECT 'Ứng dụng phải retry khi gặp lỗi 40001' AS ket_luan;
-- Giải thích: Mã lỗi serialization_failure là 40001.

-- Bài 3.4
-- Write skew kinh điển (bác sĩ trực): bảng truc(ten, dang_truc), quy tắc luôn có ≥ 1 người trực. Tạo bảng và dữ liệu.
CREATE TABLE truc (ten text PRIMARY KEY, dang_truc boolean NOT NULL);
INSERT INTO truc VALUES ('An', true), ('Bình', true);
SELECT * FROM truc ORDER BY ten;

-- Bài 3.5
-- HAI PHIÊN ở REPEATABLE READ: cả An và Bình cùng kiểm tra "còn ≥ 2 người trực" rồi mỗi người tự rút. Kết quả?
-- A: BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT count(*) FROM truc WHERE dang_truc;   -- 2
-- B: BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT count(*) FROM truc WHERE dang_truc;   -- 2
-- A: UPDATE truc SET dang_truc = false WHERE ten = 'An'; COMMIT;
-- B: UPDATE truc SET dang_truc = false WHERE ten = 'Bình'; COMMIT;   -- thành công!
-- Kết quả: không còn ai trực (write skew)
SELECT 'REPEATABLE READ không chặn write skew' AS ket_luan;
-- Giải thích: Hai transaction ghi vào các dòng khác nhau nên không xung đột trực tiếp.

-- Bài 3.6
-- Chạy lại bài write skew với SERIALIZABLE. Một transaction sẽ gặp lỗi gì?
-- A, B: BEGIN ISOLATION LEVEL SERIALIZABLE; ... (như trên)
-- Một trong hai khi COMMIT: ERROR: could not serialize access due to read/write dependencies among transactions
SELECT 'SERIALIZABLE (SSI) phát hiện và hủy một transaction; ứng dụng phải retry' AS ket_luan;

-- Bài 3.7
-- Giải pháp khác cho write skew ở REPEATABLE READ: khóa các dòng điều kiện bằng SELECT ... FOR UPDATE.
BEGIN;
SELECT * FROM truc WHERE dang_truc FOR UPDATE;
UPDATE truc SET dang_truc = false WHERE ten = 'An' AND (SELECT count(*) FROM truc WHERE dang_truc) >= 2;
COMMIT;
SELECT * FROM truc ORDER BY ten;
-- Giải thích: Khóa tường minh biến xung đột ẩn thành xung đột thật.
--   Đoạn trên chạy ở READ COMMITTED (BEGIN thường): phiên sau chờ khóa, rồi câu UPDATE đếm lại và thấy chỉ còn 1.
--   Nếu chạy ở REPEATABLE READ, phiên sau nhận lỗi 40001 ngay ở FOR UPDATE và phải thử lại.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Đặt mặc định isolation cho phiên: SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL REPEATABLE READ rồi đọc lại.
SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SHOW default_transaction_isolation;
RESET default_transaction_isolation;

-- Bài 4.2
-- SERIALIZABLE READ ONLY DEFERRABLE: dùng cho báo cáo dài và giải thích lợi ích.
BEGIN ISOLATION LEVEL SERIALIZABLE READ ONLY DEFERRABLE;
SELECT count(*) FROM don;
COMMIT;
-- Giải thích: Đợi tới khi có snapshot an toàn, sau đó chạy không bị hủy bởi serialization failure.

-- Bài 4.3
-- Xem predicate lock của SERIALIZABLE qua pg_locks (mode = SIReadLock).
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT count(*) FROM don WHERE nhom = 1;
SELECT locktype, mode FROM pg_locks WHERE mode = 'SIReadLock' LIMIT 3;
COMMIT;
-- Giải thích: SIReadLock chỉ để phát hiện xung đột, không chặn ai.

-- Bài 4.4
-- Viết hàm thử lại (retry) bằng PL/pgSQL bắt serialization_failure tối đa 3 lần.
CREATE OR REPLACE FUNCTION tang_tien_retry(p_id int, p_so numeric) RETURNS void LANGUAGE plpgsql AS $$
DECLARE n int := 0;
BEGIN
  LOOP
    BEGIN
      UPDATE so_du SET tien = tien + p_so WHERE id = p_id;
      RETURN;
    EXCEPTION WHEN serialization_failure THEN
      n := n + 1;
      IF n >= 3 THEN RAISE; END IF;
    END;
  END LOOP;
END $$;
SELECT tang_tien_retry(1, 1);
SELECT * FROM so_du ORDER BY id;
-- Giải thích: Thực tế thường retry ở tầng ứng dụng, quanh cả transaction.

-- Bài 4.5
-- Snapshot trong REPEATABLE READ bắt đầu khi nào? Chứng minh bằng txid_snapshot_xmin sau BEGIN và sau câu lệnh đầu tiên.
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT 1;
SELECT pg_current_snapshot();
COMMIT;
-- Giải thích: Snapshot được tạo ở câu lệnh truy vấn đầu tiên, không phải ở BEGIN.
--   Muốn thấy tận mắt cần HAI PHIÊN: A: BEGIN ISOLATION LEVEL REPEATABLE READ;  B: sửa một dòng (tự commit);
--   A: SELECT dòng đó → thấy giá trị MỚI của B (lúc BEGIN chưa chụp);  B: sửa tiếp;  A: SELECT lại → vẫn giá trị cũ.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: SET TRANSACTION ISOLATION LEVEL gọi sau câu SELECT đầu tiên của transaction có lỗi không?
BEGIN;
SELECT 1;
-- LỖI MONG ĐỢI
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
ROLLBACK;
-- Giải thích: Phải đặt trước câu truy vấn đầu tiên.

-- Bài 5.2
-- Dự đoán: ứng dụng nhận lỗi 40001 nhưng không retry thì hậu quả gì?
SELECT 'Người dùng thấy lỗi ngẫu nhiên và dữ liệu không được ghi: luôn phải có retry khi dùng REPEATABLE READ/SERIALIZABLE' AS ket_luan;

-- Bài 5.3
-- Dự đoán: SERIALIZABLE có luôn chậm hơn nhiều không? Đo thời gian 1000 SELECT đơn giản ở hai mức.
EXPLAIN ANALYZE SELECT count(*) FROM generate_series(1,1000);
BEGIN ISOLATION LEVEL SERIALIZABLE;
EXPLAIN ANALYZE SELECT count(*) FROM generate_series(1,1000);
COMMIT;
-- Giải thích: Với đọc ít xung đột chi phí thấp; chi phí chính là retry khi xung đột.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SET TRANSACTION ISOLATION LEVEL SERIALIZABLE; chạy ngoài transaction không có tác dụng như mong muốn.
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT 1;
COMMIT;
-- Giải thích: Dùng BEGIN ISOLATION LEVEL ... hoặc đặt ngay sau BEGIN.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Chọn isolation level cho 3 tình huống của CatHub: (1) hiển thị danh sách mèo, (2) nhận nuôi mèo (mỗi mèo một người), (3) báo cáo doanh thu cuối ngày. Viết bảng quyết định kèm lý do.
SELECT * FROM (VALUES
 ('Danh sách mèo','READ COMMITTED','Chấp nhận dữ liệu hơi cũ, ít xung đột'),
 ('Nhận nuôi mèo','READ COMMITTED + ràng buộc UNIQUE/UPDATE có điều kiện (hoặc SERIALIZABLE + retry)','Chống 2 người cùng nhận một mèo'),
 ('Báo cáo cuối ngày','REPEATABLE READ READ ONLY','Cần số liệu nhất quán trong một snapshot')
) t(tinh_huong, muc, ly_do);
-- Giải thích: Đừng mặc định dùng SERIALIZABLE cho mọi thứ; chọn theo rủi ro và chi phí retry.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Có thể đặt bằng BEGIN ISOLATION LEVEL ..., hoặc SET TRANSACTION ISOLATION LEVEL ngay sau BEGIN.
--   • Chấp nhận cú pháp nhưng hoạt động như READ COMMITTED (không có dirty read).
--   • PostgreSQL không bao giờ cho dirty read.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
