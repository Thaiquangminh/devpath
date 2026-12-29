-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 115 — IDEMPOTENT API: KHÓA IDEMPOTENCY, TRẠNG THÁI XỬ LÝ, RETRY VÀ XUNG ĐỘT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Thiết kế endpoint an toàn khi client retry.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Thiết kế tầng DB của endpoint tạo đơn an toàn khi client retry. Làm trong schema lab; bài hai phiên ghi bằng comment.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS idem, don_hang, kho;
CREATE TABLE don_hang (id bigserial PRIMARY KEY, user_id int NOT NULL, tong numeric(12,2) NOT NULL, tt text NOT NULL DEFAULT 'moi', tao_luc timestamptz NOT NULL DEFAULT now());
CREATE TABLE kho (sp int PRIMARY KEY, sl int NOT NULL CHECK (sl >= 0));
INSERT INTO kho VALUES (1, 3);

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
-- Phân loại: POST tạo đơn, PUT cập nhật toàn bộ, DELETE, PATCH tăng số lượng — cái nào idempotent tự nhiên?
SELECT * FROM (VALUES ('GET','có'),('PUT','có (đặt giá trị tuyệt đối)'),('DELETE','có (xóa lần hai vẫn kết quả "không còn")'),('POST tạo','KHÔNG: cần khóa idempotency'),('PATCH cộng dồn','KHÔNG')) t(phuong_thuc, idempotent);

-- Ví dụ 2:
-- Tạo bảng idem(khoa, user_id, hash_yeu_cau, trang_thai, phan_hoi, tao_luc) với PK (user_id, khoa).
CREATE TABLE idem (user_id int NOT NULL, khoa text NOT NULL, hash_yeu_cau text NOT NULL, trang_thai text NOT NULL DEFAULT 'dang_xu_ly' CHECK (trang_thai IN ('dang_xu_ly','xong')), phan_hoi jsonb, tao_luc timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (user_id, khoa));
-- Giải thích: Khóa nên có phạm vi theo người dùng để không đụng nhau giữa các client.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Bước 1 của request: cố chiếm khóa bằng INSERT ... ON CONFLICT DO NOTHING RETURNING.
INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (1, 'abc-1', md5('{"sp":1,"sl":1}')) ON CONFLICT DO NOTHING RETURNING khoa;
-- Giải thích: Có dòng trả về: request này là lần đầu. Không có: đã gặp khóa này.

-- Bài 2.2
-- Request lặp lại cùng khóa: không chiếm được, đọc trạng thái hiện có.
INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (1, 'abc-1', md5('{"sp":1,"sl":1}')) ON CONFLICT DO NOTHING RETURNING khoa;
SELECT trang_thai, phan_hoi FROM idem WHERE user_id = 1 AND khoa = 'abc-1';

-- Bài 2.3
-- Bước 2: xử lý nghiệp vụ và lưu phản hồi, đánh dấu xong, trong CÙNG transaction.
BEGIN;
INSERT INTO don_hang (user_id, tong) VALUES (1, 99.50);
UPDATE kho SET sl = sl - 1 WHERE sp = 1 AND sl > 0;
UPDATE idem SET trang_thai = 'xong', phan_hoi = '{"status":201,"don":1}' WHERE user_id = 1 AND khoa = 'abc-1';
COMMIT;
SELECT * FROM idem;
-- Giải thích: Tất cả hoặc không gì cả: không có trạng thái nửa vời.

-- Bài 2.4
-- Request lặp lại sau khi xong: trả lại đúng phản hồi đã lưu.
SELECT phan_hoi FROM idem WHERE user_id = 1 AND khoa = 'abc-1' AND trang_thai = 'xong';

-- Bài 2.5
-- Cùng khóa nhưng payload khác: phát hiện bằng so sánh hash.
SELECT hash_yeu_cau = md5('{"sp":2,"sl":5}') AS cung_noi_dung FROM idem WHERE user_id = 1 AND khoa = 'abc-1';
-- Giải thích: Khác hash → trả 422 (khóa bị dùng lại sai).

-- Bài 2.6
-- Request đang xử lý (chưa xong) mà client retry: trả 409 hay chờ? Viết truy vấn nhận biết.
INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (1, 'abc-2', 'h') ON CONFLICT DO NOTHING;
SELECT trang_thai FROM idem WHERE user_id = 1 AND khoa = 'abc-2';
-- Giải thích: Đang xử lý: 409 Conflict + Retry-After, hoặc chờ ngắn.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Khóa mồ côi: request chết giữa chừng, khóa kẹt ở dang_xu_ly. Viết truy vấn tìm khóa kẹt quá 5 phút.
SELECT user_id, khoa, tao_luc FROM idem WHERE trang_thai = 'dang_xu_ly' AND tao_luc < now() - interval '5 minutes';
-- Giải thích: Cho phép chiếm lại khóa kẹt (heartbeat/lease).

-- Bài 3.2
-- Chiếm lại khóa kẹt bằng UPDATE có điều kiện thời gian (lease).
UPDATE idem SET tao_luc = now() WHERE user_id = 1 AND khoa = 'abc-2' AND trang_thai = 'dang_xu_ly' AND tao_luc < now() - interval '5 minutes' RETURNING khoa;
-- Giải thích: Chỉ một request thắng khi UPDATE có điều kiện.

-- Bài 3.3
-- Tính idempotent tự nhiên bằng business key: UNIQUE (user_id, ma_don_ngoai) để chống tạo trùng.
ALTER TABLE don_hang ADD COLUMN ma_ngoai text;
CREATE UNIQUE INDEX ux_don_ngoai ON don_hang (user_id, ma_ngoai) WHERE ma_ngoai IS NOT NULL;
INSERT INTO don_hang (user_id, tong, ma_ngoai) VALUES (1, 10, 'INV-1') ON CONFLICT DO NOTHING;
INSERT INTO don_hang (user_id, tong, ma_ngoai) VALUES (1, 10, 'INV-1') ON CONFLICT DO NOTHING;
SELECT count(*) FROM don_hang WHERE ma_ngoai = 'INV-1';
-- Giải thích: Khi có khóa nghiệp vụ tự nhiên thì không cần bảng idem riêng.

-- Bài 3.4
-- Trừ kho idempotent: đặt hàng có khóa → chỉ trừ một lần dù request lặp.
SELECT sl FROM kho WHERE sp = 1;
WITH k AS (INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (2, 'k-kho', 'h') ON CONFLICT DO NOTHING RETURNING 1)
UPDATE kho SET sl = sl - 1 WHERE sp = 1 AND sl > 0 AND EXISTS (SELECT 1 FROM k);
WITH k AS (INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (2, 'k-kho', 'h') ON CONFLICT DO NOTHING RETURNING 1)
UPDATE kho SET sl = sl - 1 WHERE sp = 1 AND sl > 0 AND EXISTS (SELECT 1 FROM k);
SELECT sl FROM kho WHERE sp = 1;

-- Bài 3.5
-- Hết hạn khóa: DELETE các khóa xong cũ hơn 24 giờ. Vì sao không giữ vĩnh viễn?
DELETE FROM idem WHERE trang_thai = 'xong' AND tao_luc < now() - interval '24 hours';
-- Giải thích: Giới hạn kích thước bảng; 24 giờ là cửa sổ retry hợp lý.

-- Bài 3.6
-- Index hỗ trợ dọn dẹp khóa cũ: thêm index theo tao_luc và EXPLAIN.
CREATE INDEX idx_idem_tao_luc ON idem (tao_luc);
EXPLAIN SELECT * FROM idem WHERE tao_luc < now() - interval '24 hours';

-- Bài 3.7
-- Kết quả đúng với mọi lần gửi: dùng CTE trả về dòng mới hoặc dòng đã có (không bao giờ rỗng).
WITH ins AS (INSERT INTO don_hang (user_id, tong, ma_ngoai) VALUES (3, 5, 'INV-9') ON CONFLICT (user_id, ma_ngoai) WHERE ma_ngoai IS NOT NULL DO NOTHING RETURNING id)
SELECT id FROM ins UNION ALL SELECT id FROM don_hang WHERE user_id = 3 AND ma_ngoai = 'INV-9' AND NOT EXISTS (SELECT 1 FROM ins);

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Hai request cùng khóa đến cùng lúc: HAI PHIÊN, mô tả điều gì xảy ra với B.
-- A: BEGIN; INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (9,'dong-thoi','h');
-- B: INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (9,'dong-thoi','h') ON CONFLICT DO NOTHING;   -- chờ A
-- A: COMMIT;  -- B nhận DO NOTHING, hiểu là lần lặp
SELECT 'PK của bảng idem tuần tự hóa các request trùng khóa' AS ket_luan;

-- Bài 4.2
-- Đưa phần chiếm khóa và nghiệp vụ vào hàm tao_don(user, khoa, hash, tong) trả về phản hồi cuối cùng.
CREATE OR REPLACE FUNCTION tao_don(p_user int, p_khoa text, p_hash text, p_tong numeric) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; got int;
BEGIN
  INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (p_user, p_khoa, p_hash) ON CONFLICT DO NOTHING;
  GET DIAGNOSTICS got = ROW_COUNT;
  IF got = 0 THEN
    SELECT phan_hoi INTO r FROM idem WHERE user_id = p_user AND khoa = p_khoa AND hash_yeu_cau = p_hash AND trang_thai = 'xong';
    IF r IS NULL THEN RAISE EXCEPTION 'khoa dang xu ly hoac sai noi dung'; END IF;
    RETURN r;
  END IF;
  INSERT INTO don_hang (user_id, tong) VALUES (p_user, p_tong);
  r := jsonb_build_object('status', 201, 'tong', p_tong);
  UPDATE idem SET trang_thai = 'xong', phan_hoi = r WHERE user_id = p_user AND khoa = p_khoa;
  RETURN r;
END $$;
SELECT tao_don(5, 'f1', 'h1', 20);
SELECT tao_don(5, 'f1', 'h1', 20);
SELECT count(*) FROM don_hang WHERE user_id = 5;
-- Giải thích: Lần hai trả lại phản hồi cũ và không tạo đơn thứ hai.

-- Bài 4.3
-- Retry phía client: vẽ lịch backoff mũ có jitter cho 5 lần thử bằng SQL.
SELECT n, round((least(30, power(2, n)) * (0.5 + random() * 0.5))::numeric, 2) AS cho_giay FROM generate_series(0,4) n;
-- Giải thích: Giới hạn trần và thêm jitter để tránh bão retry.

-- Bài 4.4
-- Mô hình at-least-once + idempotent consumer: bảng đã xử lý sự kiện với PK (event_id), kiểm chứng xử lý hai lần chỉ có hiệu lực một.
CREATE TABLE da_xu_ly (event_id text PRIMARY KEY);
INSERT INTO da_xu_ly VALUES ('ev-1') ON CONFLICT DO NOTHING RETURNING event_id;
INSERT INTO da_xu_ly VALUES ('ev-1') ON CONFLICT DO NOTHING RETURNING event_id;

-- Bài 4.5
-- Thiết kế phản hồi cho từng tình huống: bảng quyết định (lần đầu, lặp xong, lặp đang xử lý, payload khác).
SELECT * FROM (VALUES ('Lần đầu','Xử lý, trả 201'),('Lặp, đã xong','Trả đúng phản hồi cũ (201 hoặc lỗi đã lưu)'),('Lặp, đang xử lý','409 + Retry-After'),('Cùng khóa khác nội dung','422')) t(tinh_huong, phan_ung);

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: kiểm tra khóa bằng SELECT rồi INSERT riêng có an toàn khi đồng thời không?
SELECT 'Không: hai request cùng thấy chưa có. Phải dùng INSERT ... ON CONFLICT trên ràng buộc UNIQUE' AS ket_luan;

-- Bài 5.2
-- Dự đoán: lưu khóa idempotency ngoài transaction nghiệp vụ gây hại gì?
SELECT 'Nếu commit khóa nhưng nghiệp vụ lỗi → khóa kẹt; nếu nghiệp vụ commit mà khóa không → trùng lặp. Phải cùng transaction' AS ket_luan;

-- Bài 5.3
-- Dự đoán: ON CONFLICT DO NOTHING với index unique partial cần mô tả điều kiện như thế nào?
INSERT INTO don_hang (user_id, tong, ma_ngoai) VALUES (7, 1, 'P-1') ON CONFLICT (user_id, ma_ngoai) WHERE ma_ngoai IS NOT NULL DO NOTHING;
-- Giải thích: Phải lặp lại mệnh đề WHERE của partial index trong ON CONFLICT.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: INSERT INTO idem ... ON CONFLICT (khoa) DO NOTHING (khoa không phải khóa duy nhất của bảng).
INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (1, 'sua-1', 'h') ON CONFLICT (user_id, khoa) DO NOTHING;
-- Giải thích: Mục tiêu conflict phải khớp đúng ràng buộc duy nhất (user_id, khoa).

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế endpoint POST /adoptions của CatHub: header Idempotency-Key, bảng, truy vấn xử lý, các mã HTTP, thời gian giữ khóa. Viết DDL + SQL chính.
CREATE TABLE adoption (id bigserial PRIMARY KEY, user_id int NOT NULL, cat_id int NOT NULL UNIQUE);
BEGIN;
WITH k AS (INSERT INTO idem (user_id, khoa, hash_yeu_cau) VALUES (11, 'adopt-1', 'h') ON CONFLICT DO NOTHING RETURNING 1)
INSERT INTO adoption (user_id, cat_id) SELECT 11, 1 FROM k RETURNING id;
UPDATE idem SET trang_thai = 'xong', phan_hoi = '{"status":201}' WHERE user_id = 11 AND khoa = 'adopt-1';
COMMIT;
SELECT * FROM idem WHERE user_id = 11;
-- Giải thích: UNIQUE(cat_id) là lưới an toàn nghiệp vụ; khóa idempotency chặn trùng do retry.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Idempotent API: khóa idempotency, trạng thái xử lý, retry và xung đột" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Thiết kế endpoint an toàn khi client retry.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Khóa nên có phạm vi theo người dùng để không đụng nhau giữa các client.
--   • Có dòng trả về: request này là lần đầu. Không có: đã gặp khóa này.
--   • Tất cả hoặc không gì cả: không có trạng thái nửa vời.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
