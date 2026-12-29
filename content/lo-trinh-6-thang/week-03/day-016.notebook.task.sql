-- =====================================================================
-- LAB NGÀY 016 — ISOLATION LEVELS (MỨC CÁCH LY GIAO DỊCH) (TUẦN 3)
--
-- Theo lộ trình: tìm hiểu Read Committed, Repeatable Read, Serializable;
--                mô tả dirty / non-repeatable / phantom read.
-- Đầu ra:        ví dụ ngắn cho ít nhất 2 anomaly (bài này bạn viết 3).
-- Cần biết trước: Ngày 015 (BEGIN / COMMIT / ROLLBACK).
--
-- Chạy trên PostgreSQL, database nào cũng được (bài tự tạo schema lab16, không đụng dữ liệu TPC-H).
-- KHÔNG chạy trên DuckDB.
-- Đáp án: nút “Đáp án” của bài lab này (làm xong rồi mới mở).
--
-- BÀI NÀY CẦN HAI CỬA SỔ: A và B (hai kết nối riêng, như hai người dùng cùng lúc).
--
-- CÁCH LÀM
--   1. DBeaver: mở 2 tab SQL Editor (SQL Editor → New SQL script, làm 2 lần), đổi tên thành A và B.
--      Mỗi tab phải là MỘT KẾT NỐI RIÊNG (DBeaver mặc định đã vậy; nếu không, bật "Open separate connection
--      for each editor" trong cài đặt kết nối). Chế độ giao dịch của cả hai tab phải là Auto-commit
--      (thanh công cụ ghi "Auto"). Nếu để Manual, DBeaver tự mở giao dịch trước nên mức cách ly bạn đặt
--      trong BEGIN sẽ bị BỎ QUA. Cách dễ nhất: mở 2 cửa sổ Terminal, mỗi cửa sổ chạy  psql -d tpch
--   2. Chạy TỪNG DÒNG bằng Ctrl+Enter, KHÔNG chạy cả file bằng Alt+X. Làm đúng thứ tự các bước,
--      mỗi bước ghi rõ cửa sổ nào.
--   3. Một lệnh "đứng yên" mãi (vòng xoay) nghĩa là nó đang CHỜ khóa của cửa sổ kia. Đây là chủ ý của bài:
--      sang cửa sổ kia chạy COMMIT hoặc ROLLBACK, lệnh đang chờ sẽ chạy tiếp.
--   4. Một cửa sổ báo lỗi thì mọi lệnh sau đó trong giao dịch đều bị từ chối ("current transaction is
--      aborted"). Chạy ROLLBACK; ở cửa sổ đó rồi làm tiếp.
--   5. Chỗ ghi  -- DỰ ĐOÁN  → viết dự đoán TRƯỚC khi chạy bước kế tiếp. Chỗ ghi  -- Trả lời  → tự viết.
--   6. Giữa các bài, chạy lại khối "ĐẶT LẠI DỮ LIỆU" (Phần 0) ở cửa sổ A.
--
-- Thời lượng gợi ý: lý thuyết 30 phút | 16.1–16.3 45 phút | 16.4 25 phút | 16.5 25 phút | tự kiểm tra và đầu ra 15 phút
-- =====================================================================


-- =====================================================================
-- ---------------------------------------------------------------------


-- =====================================================================
-- PHẦN 0 — DỰNG DỮ LIỆU (chạy 1 lần ở cửa sổ A; chạy lại bao nhiêu lần cũng được)
-- =====================================================================
DROP SCHEMA IF EXISTS lab16 CASCADE;
CREATE SCHEMA lab16;

CREATE TABLE lab16.account (id int PRIMARY KEY, owner text NOT NULL, balance int NOT NULL);
INSERT INTO lab16.account VALUES (1, 'An', 1000), (2, 'Binh', 1000);

CREATE TABLE lab16.task (id int PRIMARY KEY, title text NOT NULL, status text NOT NULL);
INSERT INTO lab16.task VALUES (1, 'Viet bao cao', 'open'), (2, 'Sua loi login', 'open'), (3, 'Review PR', 'open'),
                              (4, 'Deploy v1', 'done'), (5, 'Hop team', 'done');

CREATE TABLE lab16.oncall (doctor text PRIMARY KEY, on_duty boolean NOT NULL);
INSERT INTO lab16.oncall VALUES ('Lan', true), ('Mai', true);

-- ĐẶT LẠI DỮ LIỆU (chạy ở cửa sổ A giữa các bài; cả hai cửa sổ phải đã COMMIT hoặc ROLLBACK xong)
UPDATE lab16.account SET balance = 1000;
UPDATE lab16.oncall SET on_duty = true;
DELETE FROM lab16.task WHERE id > 5;

SELECT * FROM lab16.account ORDER BY id;      -- phải thấy 1000 và 1000


-- =====================================================================
-- 16.1  DIRTY READ — đọc dữ liệu chưa commit
-- =====================================================================
-- Bước 1 [A]:
BEGIN;
UPDATE lab16.account SET balance = 0 WHERE id = 1;
-- (CHƯA COMMIT. Để nguyên cửa sổ A.)

-- Bước 2 [B]: xin hẳn mức thấp nhất của chuẩn SQL
BEGIN ISOLATION LEVEL READ UNCOMMITTED;
SHOW transaction_isolation;
-- DỰ ĐOÁN: câu SELECT dưới đây B sẽ thấy balance bằng bao nhiêu: 1000 hay 0?  ........
SELECT balance FROM lab16.account WHERE id = 1;

-- Bước 3 [B]:
COMMIT;
-- Bước 4 [A]:
ROLLBACK;
SELECT balance FROM lab16.account WHERE id = 1;

-- Trả lời: (a) SHOW ở bước 2 in ra gì? B có thực sự thấy số 0 không?
--          (b) Nếu B thấy 0 rồi A ROLLBACK, B đã đọc thứ gì? Vì sao dirty read nguy hiểm với số dư tài khoản?
--          (c) Vậy trong PostgreSQL có ba hay bốn mức cách ly có tác dụng khác nhau?


-- =====================================================================
-- 16.2  NON-REPEATABLE READ — cùng một dòng, hai lần đọc, hai giá trị
-- =====================================================================
-- 16.2a  Mức READ COMMITTED (mặc định)
-- Bước 1 [B]:
BEGIN;
SHOW transaction_isolation;
SELECT balance FROM lab16.account WHERE id = 1;          -- lần đọc thứ 1

-- Bước 2 [A]: (A tự commit ngay vì đang ở chế độ Auto-commit)
UPDATE lab16.account SET balance = 900 WHERE id = 1;

-- Bước 3 [B]:
-- DỰ ĐOÁN: lần đọc thứ 2 trong CÙNG giao dịch của B ra bao nhiêu?  ........
SELECT balance FROM lab16.account WHERE id = 1;          -- lần đọc thứ 2
COMMIT;

-- Bước 4 [A]: đặt lại
UPDATE lab16.account SET balance = 1000 WHERE id = 1;

-- 16.2b  Làm lại y hệt, nhưng B dùng REPEATABLE READ
-- Bước 5 [B]:
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM lab16.account WHERE id = 1;          -- lần đọc thứ 1

-- Bước 6 [A]:
UPDATE lab16.account SET balance = 900 WHERE id = 1;

-- Bước 7 [B]:
-- DỰ ĐOÁN: lần đọc thứ 2 ra bao nhiêu?  ........
SELECT balance FROM lab16.account WHERE id = 1;          -- lần đọc thứ 2
COMMIT;
SELECT balance FROM lab16.account WHERE id = 1;          -- lần đọc thứ 3, SAU khi đã COMMIT

-- Bước 8 [A]: đặt lại
UPDATE lab16.account SET balance = 1000 WHERE id = 1;

-- Trả lời: (a) 16.2a: lần đọc thứ 2 ra bao nhiêu? Vì sao (nhớ: READ COMMITTED chụp bản mới cho mỗi ... gì)?
--          (b) 16.2b: lần đọc thứ 2 ra bao nhiêu? Lần thứ 3 (sau COMMIT) ra bao nhiêu? Vì sao khác lần thứ 2?
--          (c) Cho một ví dụ nghiệp vụ mà non-repeatable read gây sai (gợi ý: một báo cáo tính tổng số dư,
--              gồm hai bước đọc cách nhau vài giây).


-- =====================================================================
-- 16.3  PHANTOM READ — cùng một điều kiện, số dòng thay đổi
-- =====================================================================
-- 16.3a  READ COMMITTED
-- Bước 1 [B]:
BEGIN;
SELECT count(*) FROM lab16.task WHERE status = 'open';   -- lần 1

-- Bước 2 [A]:
INSERT INTO lab16.task VALUES (6, 'Tu van khach', 'open');

-- Bước 3 [B]:
-- DỰ ĐOÁN: count lần 2 ra mấy?  ........
SELECT count(*) FROM lab16.task WHERE status = 'open';   -- lần 2
COMMIT;

-- Bước 4 [A]: đặt lại
DELETE FROM lab16.task WHERE id = 6;

-- 16.3b  REPEATABLE READ
-- Bước 5 [B]:
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT count(*) FROM lab16.task WHERE status = 'open';   -- lần 1

-- Bước 6 [A]:
INSERT INTO lab16.task VALUES (6, 'Tu van khach', 'open');

-- Bước 7 [B]:
-- DỰ ĐOÁN: count lần 2 ra mấy?  ........
SELECT count(*) FROM lab16.task WHERE status = 'open';   -- lần 2
COMMIT;
SELECT count(*) FROM lab16.task WHERE status = 'open';   -- lần 3, sau COMMIT

-- Bước 8 [A]: đặt lại
DELETE FROM lab16.task WHERE id = 6;

-- Trả lời: (a) Kết quả 16.3a và 16.3b là gì? Đây là non-repeatable hay phantom? Giải thích khác biệt giữa hai
--              hiện tượng này bằng lời của bạn (dòng cũ đổi giá trị so với có thêm/bớt dòng).
--          (b) Chuẩn SQL nói REPEATABLE READ vẫn cho phantom. PostgreSQL làm gì khác? (nhớ cơ chế bản chụp)


-- =====================================================================
-- 16.4  LOST UPDATE — hai người cùng rút tiền từ tài khoản 1
-- =====================================================================
-- Tình huống: số dư 1000. A rút 100, B rút 200. Số dư đúng sau cả hai phải là bao nhiêu?  ........

-- 16.4a  Kiểu "đọc rồi để ứng dụng tự tính" (READ COMMITTED)
-- Bước 1 [A]:
BEGIN;
SELECT balance FROM lab16.account WHERE id = 1;          -- ứng dụng của A đọc được 1000, tính 1000 - 100 = 900
-- Bước 2 [B]:
BEGIN;
SELECT balance FROM lab16.account WHERE id = 1;          -- ứng dụng của B cũng đọc 1000, tính 1000 - 200 = 800
-- Bước 3 [A]:
UPDATE lab16.account SET balance = 900 WHERE id = 1;
COMMIT;
-- Bước 4 [B]:
UPDATE lab16.account SET balance = 800 WHERE id = 1;
COMMIT;
-- Bước 5 [A]:
-- DỰ ĐOÁN: số dư cuối ra bao nhiêu? So với số đúng ở trên?  ........
SELECT balance FROM lab16.account WHERE id = 1;
-- Đặt lại (khối ĐẶT LẠI DỮ LIỆU ở Phần 0).

-- 16.4b  Cách sửa 1: ghi nguyên tử, để DB tự tính
-- Bước 6 [A]:
BEGIN;
UPDATE lab16.account SET balance = balance - 100 WHERE id = 1;
-- Bước 7 [B]: (lệnh này sẽ ĐỨNG YÊN, hãy để nguyên)
BEGIN;
UPDATE lab16.account SET balance = balance - 200 WHERE id = 1;
-- Bước 8 [A]:
COMMIT;
-- Bước 9 [B]: (lệnh ở bước 7 giờ chạy xong)
COMMIT;
SELECT balance FROM lab16.account WHERE id = 1;
-- Đặt lại.

-- 16.4c  Cách sửa 2: khóa dòng khi đọc (SELECT ... FOR UPDATE)
-- Bước 10 [A]:
BEGIN;
SELECT balance FROM lab16.account WHERE id = 1 FOR UPDATE;
-- Bước 11 [B]: (đứng yên)
BEGIN;
SELECT balance FROM lab16.account WHERE id = 1 FOR UPDATE;
-- Bước 12 [A]:
UPDATE lab16.account SET balance = 900 WHERE id = 1;
COMMIT;
-- Bước 13 [B]: B nhận được số dư bao nhiêu? Tính tiếp rồi ghi:
UPDATE lab16.account SET balance = 700 WHERE id = 1;
COMMIT;
SELECT balance FROM lab16.account WHERE id = 1;
-- Đặt lại.

-- 16.4d  Cách sửa 3: nâng mức cách ly, để DB báo lỗi khi đụng nhau
-- Bước 14 [B]:
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM lab16.account WHERE id = 1;
-- Bước 15 [A]:
UPDATE lab16.account SET balance = 900 WHERE id = 1;
-- Bước 16 [B]:
-- DỰ ĐOÁN: lệnh dưới chạy được hay báo lỗi? Nếu lỗi, lỗi gì?  ........
UPDATE lab16.account SET balance = balance - 200 WHERE id = 1;
-- Bước 17 [B]: (dù thế nào) dọn và thử lại giao dịch từ đầu
ROLLBACK;
BEGIN ISOLATION LEVEL REPEATABLE READ;
UPDATE lab16.account SET balance = balance - 200 WHERE id = 1;
COMMIT;
SELECT balance FROM lab16.account WHERE id = 1;
-- Đặt lại.

-- Trả lời: (a) 16.4a số dư cuối là bao nhiêu và khoản rút nào bị "mất"? Vì sao bước 4 của B không thấy bước 3 của A?
--          (b) 16.4b: B đã chờ gì? Số dư cuối bao nhiêu? B có đọc được 900 của A hay vẫn tính trên 1000 cũ?
--          (c) 16.4c: B nhận được số dư nào ở bước 13? So với lúc B gọi SELECT (trước khi A commit)?
--          (d) 16.4d: lỗi tên gì, mã gì? Ứng dụng phải làm gì khi gặp lỗi này?
--          (e) Với một thao tác "trừ tiền" đơn giản, cách nào trong 16.4b/c/d là rẻ nhất? Vì sao?


-- =====================================================================
-- 16.5  WRITE SKEW — mỗi người sửa một dòng khác nhau, ghép lại sai luật
-- =====================================================================
-- Luật: bệnh viện luôn phải có ÍT NHẤT 1 bác sĩ trực. Hiện có 2 người đang trực (Lan, Mai).
-- Mỗi bác sĩ muốn nghỉ thì kiểm tra "còn ít nhất 2 người trực không?" rồi mới tự xin nghỉ.

-- 16.5a  REPEATABLE READ
-- Bước 1 [A]:
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT count(*) FROM lab16.oncall WHERE on_duty;         -- A thấy 2, nên Lan được phép nghỉ
-- Bước 2 [B]:
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT count(*) FROM lab16.oncall WHERE on_duty;         -- B cũng thấy 2, nên Mai được phép nghỉ
-- Bước 3 [A]:
UPDATE lab16.oncall SET on_duty = false WHERE doctor = 'Lan';
-- Bước 4 [B]:
-- DỰ ĐOÁN: lệnh này có phải chờ A không? Có báo lỗi 40001 không?  ........
UPDATE lab16.oncall SET on_duty = false WHERE doctor = 'Mai';
-- Bước 5 [A]:
COMMIT;
-- Bước 6 [B]:
-- DỰ ĐOÁN: COMMIT của B thành công hay lỗi?  ........
COMMIT;
-- Bước 7 [A]:
SELECT * FROM lab16.oncall ORDER BY doctor;
SELECT count(*) FROM lab16.oncall WHERE on_duty;
-- Đặt lại.

-- 16.5b  SERIALIZABLE (làm y hệt 16.5a, chỉ đổi mức cách ly ở hai lệnh BEGIN)
-- Bước 8 [A]:
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT count(*) FROM lab16.oncall WHERE on_duty;
-- Bước 9 [B]:
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT count(*) FROM lab16.oncall WHERE on_duty;
-- Bước 10 [A]:
UPDATE lab16.oncall SET on_duty = false WHERE doctor = 'Lan';
-- Bước 11 [B]:
UPDATE lab16.oncall SET on_duty = false WHERE doctor = 'Mai';
-- Bước 12 [A]:
COMMIT;
-- Bước 13 [B]:
-- DỰ ĐOÁN: COMMIT của B lần này ra sao?  ........
COMMIT;
-- Bước 14 [A]: xem kết quả
SELECT * FROM lab16.oncall ORDER BY doctor;
-- Bước 15 [B]: thử lại giao dịch từ đầu, như ứng dụng sẽ làm
ROLLBACK;
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT count(*) FROM lab16.oncall WHERE on_duty;         -- giờ B thấy gì? Mai còn được nghỉ không?
ROLLBACK;
-- Đặt lại.

-- 16.5c  Cách sửa không cần SERIALIZABLE: khóa các dòng bạn dựa vào (READ COMMITTED mặc định)
-- Bước 16 [A]:
BEGIN;
SELECT * FROM lab16.oncall WHERE on_duty FOR UPDATE;
-- Bước 17 [B]: (đứng yên)
BEGIN;
SELECT * FROM lab16.oncall WHERE on_duty FOR UPDATE;
-- Bước 18 [A]:
UPDATE lab16.oncall SET on_duty = false WHERE doctor = 'Lan';
COMMIT;
-- Bước 19 [B]: B nhận được mấy dòng? Mai có nên xin nghỉ không?
ROLLBACK;
-- Đặt lại.

-- Trả lời: (a) 16.5a kết thúc với bao nhiêu bác sĩ trực? Vì sao REPEATABLE READ không phát hiện được dù A và B
--              sửa HAI DÒNG KHÁC NHAU nên không đụng nhau?
--          (b) 16.5b: lỗi gì, ở lệnh nào, mã gì? Ai bị hủy? Sau khi thử lại, B thấy gì?
--          (c) 16.5c: B bị chặn ở đâu, và sau khi A commit B thấy mấy dòng? Vì sao mức READ COMMITTED mà vẫn đúng?
--          (d) Hai cách (16.5b và 16.5c) khác nhau thế nào về chi phí và về độ "bất ngờ" với ứng dụng?


-- =====================================================================
-- 16.6  TỰ KIỂM TRA (viết câu trả lời ngắn)
-- =====================================================================
-- Q1. Mức cách ly mặc định của PostgreSQL là gì?
-- Q2. Vì sao yêu cầu READ UNCOMMITTED trong PostgreSQL vẫn không bao giờ đọc được dữ liệu chưa commit?
-- Q3. Hai câu SELECT liên tiếp trong cùng một giao dịch READ COMMITTED có thể thấy dữ liệu khác nhau không? Vì sao?
-- Q4. Ứng dụng nhận lỗi 40001. Phải làm gì?
-- Q5. Hai giao dịch REPEATABLE READ cùng đếm số bác sĩ trực rồi mỗi bên cho một bác sĩ KHÁC nghỉ. Có lỗi không?
-- Q6. Chuyển tiền từ tài khoản 1 sang 2 chạy 100 lần song song ở READ COMMITTED, mỗi lần là hai câu
--     UPDATE ... SET balance = balance - x / + x. Có mất tiền không? Nếu thêm bước "SELECT kiểm tra đủ tiền rồi mới
--     trừ" thì sao, và sửa thế nào?


-- =====================================================================
-- ĐẦU RA NGÀY 016
-- =====================================================================
-- Viết bằng lời của bạn (khoảng 10–15 dòng), gồm:
--   (1) Bảng: 3 mức cách ly (RC / RR / SERIALIZABLE) x 5 hiện tượng (dirty, non-repeatable, phantom, lost update,
--       write skew), ô nào "có thể xảy ra", ô nào "bị chặn". Kèm cách chặn (im lặng, hay báo lỗi 40001?).
--   (2) Ví dụ ngắn cho ÍT NHẤT 2 anomaly, lấy tình huống CatHub (ví dụ: hai người cùng nhận nuôi con mèo cuối cùng,
--       hai request cùng cộng số lượt thích). Mỗi ví dụ 3–4 dòng: ai làm gì, theo thứ tự nào, kết quả sai là gì.
--   (3) Với mỗi ví dụ: bạn sẽ chặn bằng cách nào (ghi nguyên tử, FOR UPDATE, nâng mức cách ly + thử lại, hay ràng buộc),
--       và vì sao chọn cách đó.
