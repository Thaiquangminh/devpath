-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 019 — IDEMPOTENCY: INSERT ON CONFLICT, KHÓA IDEMPOTENCY, RETRY AN TOÀN
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết flow chống tạo dữ liệu trùng khi client retry.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Làm trong schema lab. Mục tiêu: một yêu cầu gửi lại nhiều lần chỉ được áp dụng một lần.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS thanh_toan, khoa_idem, so_du, su_kien, dem_luot;
CREATE TABLE so_du (id int PRIMARY KEY, tien numeric NOT NULL DEFAULT 0);
INSERT INTO so_du VALUES (1, 0);
CREATE TABLE thanh_toan (id serial PRIMARY KEY, request_id text UNIQUE, so_tien numeric NOT NULL, tao_luc timestamptz DEFAULT now());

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
-- Chèn hai lần cùng một thanh toán (request_id = 'r1') bằng INSERT thường. Lần hai thế nào?
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r1', 100);
-- LỖI MONG ĐỢI: trùng request_id
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r1', 100);
-- Giải thích: Ràng buộc UNIQUE là nền tảng của idempotency.

-- Ví dụ 2:
-- Lặp lại với ON CONFLICT DO NOTHING và kiểm tra số dòng.
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r1', 100) ON CONFLICT (request_id) DO NOTHING;
SELECT count(*) FROM thanh_toan WHERE request_id = 'r1';
-- Giải thích: Không lỗi, không chèn thêm.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- ON CONFLICT DO NOTHING RETURNING: làm sao biết lần chèn này mới hay đã tồn tại?
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r2', 50) ON CONFLICT (request_id) DO NOTHING RETURNING id;
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r2', 50) ON CONFLICT (request_id) DO NOTHING RETURNING id;
-- Giải thích: Lần hai không trả dòng nào (rỗng): ứng dụng hiểu là đã xử lý trước đó.

-- Bài 2.2
-- Đảm bảo luôn trả về kết quả dù là mới hay cũ: dùng CTE kết hợp UNION ALL.
WITH ins AS (INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r2', 50) ON CONFLICT (request_id) DO NOTHING RETURNING id)
SELECT id, 'moi' AS trang_thai FROM ins UNION ALL SELECT id, 'da_co' FROM thanh_toan WHERE request_id = 'r2' AND NOT EXISTS (SELECT 1 FROM ins);

-- Bài 2.3
-- ON CONFLICT DO UPDATE: đếm lượt xem trang, tăng bộ đếm nếu đã có.
CREATE TABLE dem_luot (trang text PRIMARY KEY, luot bigint NOT NULL DEFAULT 0);
INSERT INTO dem_luot VALUES ('home', 1) ON CONFLICT (trang) DO UPDATE SET luot = dem_luot.luot + 1;
INSERT INTO dem_luot VALUES ('home', 1) ON CONFLICT (trang) DO UPDATE SET luot = dem_luot.luot + 1;
SELECT * FROM dem_luot;

-- Bài 2.4
-- EXCLUDED là gì? Viết UPSERT dùng EXCLUDED.luot.
INSERT INTO dem_luot VALUES ('home', 5) ON CONFLICT (trang) DO UPDATE SET luot = dem_luot.luot + EXCLUDED.luot RETURNING *;
-- Giải thích: EXCLUDED chứa dòng định chèn.

-- Bài 2.5
-- Idempotent tự nhiên: UPDATE so_du SET tien = 100 (đặt giá trị) và UPDATE so_du SET tien = tien + 100. Cái nào idempotent?
UPDATE so_du SET tien = 100 WHERE id = 1;
UPDATE so_du SET tien = 100 WHERE id = 1;
SELECT tien FROM so_du WHERE id = 1;
UPDATE so_du SET tien = tien + 100 WHERE id = 1;
UPDATE so_du SET tien = tien + 100 WHERE id = 1;
SELECT tien FROM so_du WHERE id = 1;
-- Giải thích: Đặt giá trị tuyệt đối thì lặp lại an toàn; cộng dồn thì không.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Bảng khoa_idem(khoa PK, phan_hoi jsonb, tao_luc): lưu phản hồi lần đầu để trả lại khi client gửi lại.
CREATE TABLE khoa_idem (khoa text PRIMARY KEY, phan_hoi jsonb, tao_luc timestamptz DEFAULT now());
INSERT INTO khoa_idem (khoa, phan_hoi) VALUES ('k1', '{"status":201,"id":1}') ON CONFLICT DO NOTHING;
SELECT phan_hoi FROM khoa_idem WHERE khoa = 'k1';

-- Bài 3.2
-- Thanh toán + idempotency trong cùng transaction: chèn khóa, nếu mới thì cộng tiền, nếu đã có thì bỏ qua.
BEGIN;
WITH k AS (INSERT INTO khoa_idem (khoa) VALUES ('pay-77') ON CONFLICT DO NOTHING RETURNING 1)
UPDATE so_du SET tien = tien + 25 WHERE id = 1 AND EXISTS (SELECT 1 FROM k);
COMMIT;
BEGIN;
WITH k AS (INSERT INTO khoa_idem (khoa) VALUES ('pay-77') ON CONFLICT DO NOTHING RETURNING 1)
UPDATE so_du SET tien = tien + 25 WHERE id = 1 AND EXISTS (SELECT 1 FROM k);
COMMIT;
SELECT tien FROM so_du WHERE id = 1;
-- Giải thích: Gửi hai lần nhưng chỉ cộng một lần.

-- Bài 3.3
-- Hết hạn khóa idempotency: xóa các khóa cũ hơn 24 giờ (viết câu DELETE).
DELETE FROM khoa_idem WHERE tao_luc < now() - interval '24 hours';
-- Giải thích: Giữ khóa đủ lâu hơn thời gian client có thể retry.

-- Bài 3.4
-- Phát hiện cùng khóa nhưng payload khác: lưu hash của nội dung và so sánh.
ALTER TABLE khoa_idem ADD COLUMN IF NOT EXISTS hash_noi_dung text;
INSERT INTO khoa_idem (khoa, hash_noi_dung) VALUES ('k9', md5('{"so":1}')) ON CONFLICT DO NOTHING;
SELECT khoa, hash_noi_dung = md5('{"so":2}') AS khop FROM khoa_idem WHERE khoa = 'k9';
-- Giải thích: Nếu hash khác: trả 422/409, không áp dụng.

-- Bài 3.5
-- Xử lý sự kiện (consumer) idempotent: bảng su_kien_da_xu_ly(event_id PK), chỉ xử lý nếu chèn mới thành công.
CREATE TABLE su_kien (event_id text PRIMARY KEY);
INSERT INTO su_kien VALUES ('e1') ON CONFLICT DO NOTHING RETURNING event_id;
INSERT INTO su_kien VALUES ('e1') ON CONFLICT DO NOTHING RETURNING event_id;
-- Giải thích: Mẫu "inbox" chống xử lý trùng lặp khi message được giao ít nhất một lần.

-- Bài 3.6
-- Số dòng bị ảnh hưởng của upsert: dùng GET DIAGNOSTICS hoặc RETURNING (xmax = 0) để phân biệt INSERT và UPDATE.
INSERT INTO dem_luot VALUES ('about', 1) ON CONFLICT (trang) DO UPDATE SET luot = dem_luot.luot + 1 RETURNING trang, (xmax = 0) AS la_chen_moi;
INSERT INTO dem_luot VALUES ('about', 1) ON CONFLICT (trang) DO UPDATE SET luot = dem_luot.luot + 1 RETURNING trang, (xmax = 0) AS la_chen_moi;
-- Giải thích: Mẹo dựa trên xmax; chỉ dùng khi cần.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- MERGE (PG 15+): đồng bộ bảng dem_luot từ nguồn tạm, cập nhật nếu có, chèn nếu chưa.
CREATE TEMP TABLE nguon (trang text, luot bigint);
INSERT INTO nguon VALUES ('home', 10), ('contact', 3);
MERGE INTO dem_luot d USING nguon n ON d.trang = n.trang WHEN MATCHED THEN UPDATE SET luot = d.luot + n.luot WHEN NOT MATCHED THEN INSERT VALUES (n.trang, n.luot);
SELECT * FROM dem_luot ORDER BY trang;
-- Giải thích: MERGE không nguyên tử trước xung đột đồng thời như ON CONFLICT; cẩn thận khi có tranh chấp.

-- Bài 4.2
-- Retry an toàn với backoff: viết truy vấn sinh lịch chờ 1s, 2s, 4s, 8s có jitter ngẫu nhiên ±20%.
SELECT n, round((power(2, n) * (0.8 + random() * 0.4))::numeric, 2) AS cho_giay FROM generate_series(0,3) n;
-- Giải thích: Jitter tránh hiện tượng nhiều client retry đồng loạt.

-- Bài 4.3
-- Outbox pattern: ghi thay đổi và sự kiện cần gửi trong CÙNG một transaction vào bảng outbox.
CREATE TABLE outbox (id bigserial PRIMARY KEY, loai text, payload jsonb, da_gui boolean NOT NULL DEFAULT false);
BEGIN;
UPDATE so_du SET tien = tien + 10 WHERE id = 1;
INSERT INTO outbox (loai, payload) VALUES ('so_du_doi', '{"id":1,"them":10}');
COMMIT;
SELECT * FROM outbox;
-- Giải thích: Tiến trình khác đọc outbox rồi gửi lên queue/SNS; kết hợp idempotency ở phía nhận.

-- Bài 4.4
-- Worker đọc outbox bằng SKIP LOCKED và đánh dấu da_gui sau khi gửi.
UPDATE outbox SET da_gui = true WHERE id IN (SELECT id FROM outbox WHERE NOT da_gui ORDER BY id LIMIT 10 FOR UPDATE SKIP LOCKED) RETURNING id, loai;

-- Bài 4.5
-- Xử lý đồng thời: hai request cùng khóa đến cùng lúc thì UNIQUE xử lý ra sao? Mô tả HAI PHIÊN bằng comment.
-- A: BEGIN; INSERT INTO khoa_idem (khoa) VALUES ('dong-thoi');
-- B: INSERT INTO khoa_idem (khoa) VALUES ('dong-thoi') ON CONFLICT DO NOTHING;   -- chờ A
-- A: COMMIT;   -- B nhận DO NOTHING (không chèn)
SELECT 'UNIQUE index tuần tự hóa hai chèn trùng khóa; không cần SELECT-trước-INSERT' AS ket_luan;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: kiểu "SELECT kiểm tra rồi INSERT" có an toàn khi hai request đồng thời không?
SELECT 'Không: giữa SELECT và INSERT có khoảng hở; cả hai cùng thấy chưa tồn tại. Phải dựa vào UNIQUE + ON CONFLICT' AS ket_luan;

-- Bài 5.2
-- Dự đoán: ON CONFLICT DO NOTHING làm tăng sequence không?
INSERT INTO dem_luot VALUES ('seqtest', 1) ON CONFLICT DO NOTHING;
CREATE TABLE seq_t (id serial PRIMARY KEY, k text UNIQUE);
INSERT INTO seq_t (k) VALUES ('a') ON CONFLICT DO NOTHING;
INSERT INTO seq_t (k) VALUES ('a') ON CONFLICT DO NOTHING;
INSERT INTO seq_t (k) VALUES ('b') ON CONFLICT DO NOTHING;
SELECT * FROM seq_t ORDER BY id;
-- Giải thích: Có: sequence bị tiêu thụ ngay cả khi không chèn, id có thể nhảy cóc (1, 3).

-- Bài 5.3
-- Dự đoán: ON CONFLICT DO UPDATE cập nhật hai lần cùng một dòng trong một câu lệnh có lỗi không?
-- LỖI MONG ĐỢI: ON CONFLICT DO UPDATE command cannot affect row a second time
INSERT INTO dem_luot VALUES ('dup', 1), ('dup', 1) ON CONFLICT (trang) DO UPDATE SET luot = dem_luot.luot + 1;
-- Giải thích: Dữ liệu chèn không được chứa hai dòng cùng khóa xung đột; cần gom trước.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: INSERT ... ON CONFLICT DO NOTHING không có UNIQUE/PK trên cột đang kiểm tra.
CREATE TABLE khong_unique (k text, v int);
-- LỖI MONG ĐỢI: no unique or exclusion constraint matching
INSERT INTO khong_unique VALUES ('a', 1) ON CONFLICT (k) DO NOTHING;
CREATE UNIQUE INDEX ux_k ON khong_unique (k);
INSERT INTO khong_unique VALUES ('a', 1) ON CONFLICT (k) DO NOTHING;
-- Giải thích: ON CONFLICT cần ràng buộc/chỉ mục duy nhất tương ứng.

-- Bài 6.2
-- Sửa: cộng tiền hai lần do client retry — thêm khóa idempotency để chặn.
INSERT INTO khoa_idem (khoa) VALUES ('retry-1') ON CONFLICT DO NOTHING RETURNING 1;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế API POST /adoptions của CatHub với header Idempotency-Key: viết DDL (bảng khóa + bảng đơn), câu lệnh xử lý trong một transaction, và quy tắc khi khóa đã tồn tại.
CREATE TABLE adoption (id serial PRIMARY KEY, user_id int NOT NULL, cat_id int NOT NULL, UNIQUE (cat_id));
BEGIN;
WITH k AS (INSERT INTO khoa_idem (khoa, phan_hoi) VALUES ('adopt-abc', '{}') ON CONFLICT DO NOTHING RETURNING khoa)
INSERT INTO adoption (user_id, cat_id) SELECT 1, 1 FROM k RETURNING id;
COMMIT;
SELECT * FROM adoption;
-- Giải thích: Khóa đã có → trả lại phản hồi đã lưu; UNIQUE(cat_id) là lưới an toàn cuối cùng cho nghiệp vụ.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Idempotency: INSERT ON CONFLICT, khóa idempotency, retry an toàn" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết flow chống tạo dữ liệu trùng khi client retry.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Ràng buộc UNIQUE là nền tảng của idempotency.
--   • Không lỗi, không chèn thêm.
--   • Lần hai không trả dòng nào (rỗng): ứng dụng hiểu là đã xử lý trước đó.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
