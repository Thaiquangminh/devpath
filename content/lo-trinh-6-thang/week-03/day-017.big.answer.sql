-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 017 — LOCKS, SELECT FOR UPDATE, SKIP LOCKED VÀ DEADLOCK
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Ghi cách giảm nguy cơ deadlock.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
-- A: BEGIN; UPDATE meo SET ten = 'A' WHERE id = 1;
-- B: UPDATE meo SET ten = 'B' WHERE id = 1;   -- bị treo, chờ A
-- A: COMMIT;   -- B được chạy tiếp
SELECT 'Ghi cùng dòng bị tuần tự hóa' AS ket_luan;

-- Bài 2.2
-- HAI PHIÊN — A UPDATE id = 1, B UPDATE id = 2. Có chặn nhau không?
-- A: BEGIN; UPDATE meo SET ten = 'A' WHERE id = 1;
-- B: UPDATE meo SET ten = 'B' WHERE id = 2;   -- chạy ngay, không chờ
SELECT 'Khóa ở mức dòng, không chặn dòng khác' AS ket_luan;

-- Bài 2.3
-- HAI PHIÊN — A UPDATE id = 1 (chưa commit), B SELECT id = 1. B có bị chặn không?
-- A: BEGIN; UPDATE meo SET ten = 'A' WHERE id = 1;
-- B: SELECT * FROM meo WHERE id = 1;   -- đọc ngay giá trị cũ (MVCC)
SELECT 'Đọc không chờ ghi (MVCC)' AS ket_luan;

-- Bài 2.4
-- SELECT ... FOR UPDATE: khóa dòng id = 3 để phiên khác không sửa được.
BEGIN;
SELECT * FROM meo WHERE id = 3 FOR UPDATE;
SELECT locktype, mode FROM pg_locks WHERE pid = pg_backend_pid() AND locktype = 'transactionid';
COMMIT;

-- Bài 2.5
-- Các mức khóa dòng: FOR UPDATE, FOR NO KEY UPDATE, FOR SHARE, FOR KEY SHARE. Liệt kê và nêu khi nào dùng.
SELECT * FROM (VALUES
 ('FOR UPDATE','Khóa mạnh nhất, chặn mọi sửa/xóa/khóa khác'),
 ('FOR NO KEY UPDATE','Cho phép FOR KEY SHARE (FK insert) - dùng khi UPDATE không đổi khóa'),
 ('FOR SHARE','Chặn sửa/xóa nhưng cho đọc-khóa chung'),
 ('FOR KEY SHARE','Yếu nhất, chỉ chặn xóa hoặc đổi khóa')
) t(muc, y_nghia);

-- Bài 2.6
-- NOWAIT: HAI PHIÊN — B dùng FOR UPDATE NOWAIT trên dòng A đang khóa. Kết quả?
-- A: BEGIN; SELECT * FROM meo WHERE id = 1 FOR UPDATE;
-- B: SELECT * FROM meo WHERE id = 1 FOR UPDATE NOWAIT;
--    ERROR: could not obtain lock on row in relation "meo"
SELECT 'NOWAIT báo lỗi ngay thay vì chờ' AS ket_luan;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Hàng đợi công việc: lấy 1 việc chưa ai nhận và đánh dấu worker = 'w1' trong MỘT câu lệnh với FOR UPDATE SKIP LOCKED.
UPDATE viec SET tt = 'dang_lam', worker = 'w1' WHERE id = (SELECT id FROM viec WHERE tt = 'cho' ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED) RETURNING *;
-- Giải thích: Mẫu queue trên PostgreSQL: nhiều worker không giẫm chân nhau.

-- Bài 3.2
-- HAI PHIÊN — A giữ khóa dòng viec id nhỏ nhất, B chạy truy vấn SKIP LOCKED. B lấy dòng nào?
-- A: BEGIN; SELECT * FROM viec WHERE tt='cho' ORDER BY id LIMIT 1 FOR UPDATE;
-- B: SELECT * FROM viec WHERE tt='cho' ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED;  -- dòng kế tiếp
SELECT 'SKIP LOCKED bỏ qua dòng đang bị khóa' AS ket_luan;

-- Bài 3.3
-- Lấy 3 việc cùng lúc cho worker w2 bằng SKIP LOCKED.
UPDATE viec SET tt = 'dang_lam', worker = 'w2' WHERE id IN (SELECT id FROM viec WHERE tt = 'cho' ORDER BY id LIMIT 3 FOR UPDATE SKIP LOCKED) RETURNING id, worker;

-- Bài 3.4
-- Nhận nuôi mèo an toàn: UPDATE meo SET tt = 'adopted' WHERE id = 5 AND tt = 'available'. Kiểm tra số dòng ảnh hưởng để biết ai thắng.
UPDATE meo SET tt = 'adopted' WHERE id = 5 AND tt = 'available';
UPDATE meo SET tt = 'adopted' WHERE id = 5 AND tt = 'available';
-- Giải thích: Lần đầu 1 dòng, lần hai 0 dòng: ứng dụng dựa vào số dòng bị ảnh hưởng.

-- Bài 3.5
-- Xem ai đang chờ ai: viết truy vấn pg_locks join pg_stat_activity tìm lock chưa được cấp (granted = false).
SELECT a.pid, a.query, l.mode, l.locktype FROM pg_locks l JOIN pg_stat_activity a ON a.pid = l.pid WHERE NOT l.granted;
-- Giải thích: Trong lúc có xung đột, bảng này hiện phiên đang chờ.

-- Bài 3.6
-- pg_blocking_pids(): tìm các phiên đang bị chặn và phiên chặn chúng.
SELECT pid, pg_blocking_pids(pid) AS bi_chan_boi, query FROM pg_stat_activity WHERE cardinality(pg_blocking_pids(pid)) > 0;

-- Bài 3.7
-- lock_timeout: đặt 2 giây rồi kể lại điều gì xảy ra nếu phải chờ lâu hơn.
BEGIN;
SET LOCAL lock_timeout = '2s';
SHOW lock_timeout;
COMMIT;
-- Giải thích: Hết hạn: ERROR canceling statement due to lock timeout.

-- Bài 3.8
-- Advisory lock: pg_advisory_xact_lock(42) để tuần tự hóa một thao tác nghiệp vụ.
BEGIN;
SELECT pg_advisory_xact_lock(42);
SELECT locktype, objid FROM pg_locks WHERE pid = pg_backend_pid() AND locktype = 'advisory';
COMMIT;
-- Giải thích: Khóa do ứng dụng quy ước; tự giải phóng khi kết thúc transaction.

-- Bài 3.9
-- pg_try_advisory_lock: thử lấy khóa không chờ, trả true/false.
SELECT pg_try_advisory_lock(7) AS lay_duoc_lan_1;
SELECT pg_try_advisory_lock(7) AS lay_duoc_lan_2;
SELECT pg_advisory_unlock_all();
-- Giải thích: Trong cùng một phiên khóa advisory có thể lấy lặp (đếm tham chiếu).

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Deadlock: HAI PHIÊN — A khóa id=1 rồi id=2, B khóa id=2 rồi id=1 xen kẽ. Dự đoán kết quả.
-- A: BEGIN; UPDATE meo SET ten='A' WHERE id = 1;
-- B: BEGIN; UPDATE meo SET ten='B' WHERE id = 2;
-- A: UPDATE meo SET ten='A' WHERE id = 2;   -- chờ B
-- B: UPDATE meo SET ten='B' WHERE id = 1;   -- vòng chờ → sau deadlock_timeout (1s) một phiên bị hủy
--    ERROR: deadlock detected
SELECT 'PostgreSQL phát hiện deadlock và hủy một transaction' AS ket_luan;

-- Bài 4.2
-- Cách phòng deadlock: luôn khóa các dòng theo thứ tự id tăng dần. Viết lệnh khóa hai dòng theo thứ tự bất kể tham số.
BEGIN;
SELECT id FROM meo WHERE id IN (2, 1) ORDER BY id FOR UPDATE;
COMMIT;
-- Giải thích: Thứ tự khóa nhất quán loại bỏ vòng chờ.

-- Bài 4.3
-- Xem deadlock_timeout hiện tại và tham số log_lock_waits.
SHOW deadlock_timeout;
SHOW log_lock_waits;
-- Giải thích: Bật log_lock_waits để biết lock chờ vượt deadlock_timeout.

-- Bài 4.4
-- Khóa bảng: LOCK TABLE meo IN SHARE MODE và các mức khóa bảng; xem lock đã giữ.
BEGIN;
LOCK TABLE meo IN SHARE MODE;
SELECT mode FROM pg_locks WHERE pid = pg_backend_pid() AND relation = 'lab.meo'::regclass;
COMMIT;
-- Giải thích: Hầu hết ALTER TABLE cần ACCESS EXCLUSIVE, chặn cả SELECT.

-- Bài 4.5
-- DDL và lock: HAI PHIÊN — A mở transaction đọc meo (giữ ACCESS SHARE), B chạy ALTER TABLE ... ADD COLUMN rồi C chạy SELECT. Chuyện gì xảy ra với C?
-- A: BEGIN; SELECT * FROM meo;   -- giữ lock đọc
-- B: ALTER TABLE meo ADD COLUMN x int;   -- chờ A (ACCESS EXCLUSIVE)
-- C: SELECT * FROM meo;   -- cũng bị chặn sau B! (hàng đợi lock)
SELECT 'DDL chờ có thể làm tắc nghẽn mọi truy vấn khác: đặt lock_timeout cho migration' AS ket_luan;

-- Bài 4.6
-- Migration an toàn: dùng lock_timeout và thử lại cho ALTER TABLE.
BEGIN;
SET LOCAL lock_timeout = '3s';
ALTER TABLE meo ADD COLUMN ghi_chu text;
COMMIT;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: FOR UPDATE trong truy vấn có JOIN khóa những dòng nào? Thử OF meo.
BEGIN;
SELECT m.id FROM meo m JOIN viec v ON v.id = m.id WHERE m.id <= 2 FOR UPDATE OF m;
COMMIT;
-- Giải thích: Mặc định khóa các dòng của mọi bảng trong JOIN; dùng OF để giới hạn.

-- Bài 5.2
-- Dự đoán: SELECT ... FOR UPDATE với LIMIT và ORDER BY có đảm bảo thứ tự khóa không?
BEGIN;
SELECT id FROM meo ORDER BY id LIMIT 3 FOR UPDATE;
COMMIT;
-- Giải thích: Khóa dòng đúng thứ tự trả về; nhưng với READ COMMITTED có thể trả sai số dòng nếu dòng bị đổi.

-- Bài 5.3
-- Dự đoán: transaction treo "idle in transaction" giữ khóa. Tìm chúng.
SELECT pid, state, now() - state_change AS ranh_roi, query FROM pg_stat_activity WHERE state = 'idle in transaction';
-- Giải thích: Đặt idle_in_transaction_session_timeout để tự hủy.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SELECT * FROM meo FOR UPDATE; chạy ngoài transaction — khóa kéo dài bao lâu?
BEGIN;
SELECT * FROM meo WHERE id = 1 FOR UPDATE;
COMMIT;
-- Giải thích: Ngoài BEGIN, khóa mất ngay khi câu lệnh kết thúc (autocommit).

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "worker lấy việc" an toàn cho nhiều worker: hàm lay_viec(worker text) trả về một dòng việc bằng SKIP LOCKED, đánh dấu đang làm, và đo số việc còn lại.
CREATE OR REPLACE FUNCTION lay_viec(p_worker text) RETURNS SETOF viec LANGUAGE sql AS $$
  UPDATE viec SET tt = 'dang_lam', worker = p_worker WHERE id = (SELECT id FROM viec WHERE tt = 'cho' ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED) RETURNING *
$$;
SELECT * FROM lay_viec('w9');
SELECT count(*) AS con_lai FROM viec WHERE tt = 'cho';
-- Giải thích: Thêm cột lock_until nếu cần chống worker chết giữa chừng.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Khóa dòng không hiện trong pg_locks (lưu ở tuple header); transactionid đại diện.
--   • Mẫu queue trên PostgreSQL: nhiều worker không giẫm chân nhau.
--   • Lần đầu 1 dòng, lần hai 0 dòng: ứng dụng dựa vào số dòng bị ảnh hưởng.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
