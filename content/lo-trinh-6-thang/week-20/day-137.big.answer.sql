-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 137 — CHAT: LƯU TIN NHẮN, XÁC NHẬN GỬI, RETRY VÀ CHỐNG TRÙNG
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Sequence diagram gửi/nhận message.
-- Thời lượng gợi ý: ~2 giờ 15 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Mô phỏng đường đi của một tin nhắn: client gửi → server ghi DB → xác nhận → broadcast. Làm trong schema lab; các bài hai phiên ghi bằng comment.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS tin_nhan, outbox, trang_thai_giao CASCADE;
CREATE TABLE tin_nhan (id bigserial PRIMARY KEY, hoi_thoai_id bigint NOT NULL, nguoi_gui_id bigint NOT NULL, ma_client uuid NOT NULL, noi_dung text NOT NULL, trang_thai text NOT NULL DEFAULT 'da_luu' CHECK (trang_thai IN ('da_luu','da_giao','da_doc')), tao_luc timestamptz NOT NULL DEFAULT now(), UNIQUE (nguoi_gui_id, ma_client));
CREATE TABLE outbox (id bigserial PRIMARY KEY, tin_id bigint NOT NULL, kenh text NOT NULL, da_gui boolean NOT NULL DEFAULT false, tao_luc timestamptz NOT NULL DEFAULT now());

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
-- Vẽ các trạng thái của tin nhắn từ góc nhìn người gửi: đang gửi → đã lưu → đã giao → đã đọc. Dựng thành truy vấn VALUES.
SELECT * FROM (VALUES (1,'dang_gui','Client chưa nhận ack (chỉ ở client)'),(2,'da_luu','Server đã ghi DB và trả ack'),(3,'da_giao','Thiết bị người nhận đã nhận'),(4,'da_doc','Người nhận đã mở')) t(thu_tu, trang_thai, y_nghia);

-- Ví dụ 2:
-- Gửi tin lần đầu và nhận id.
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '11111111-0000-0000-0000-000000000001', 'chao') RETURNING id, trang_thai;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (20 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Client không nhận được ack (mạng đứt) và gửi lại cùng ma_client: tránh lưu trùng, vẫn trả id cũ.
WITH ins AS (INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '11111111-0000-0000-0000-000000000001', 'chao') ON CONFLICT (nguoi_gui_id, ma_client) DO NOTHING RETURNING id)
SELECT id, 'moi' AS loai FROM ins UNION ALL SELECT id, 'da_co' FROM tin_nhan WHERE nguoi_gui_id = 1 AND ma_client = '11111111-0000-0000-0000-000000000001' AND NOT EXISTS (SELECT 1 FROM ins);
-- Giải thích: Client luôn nhận lại id, dù là lần đầu hay lần lặp.

-- Bài 2.2
-- Kiểm chứng không bị trùng sau 3 lần gửi.
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '11111111-0000-0000-0000-000000000001', 'chao') ON CONFLICT DO NOTHING;
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '11111111-0000-0000-0000-000000000001', 'chao') ON CONFLICT DO NOTHING;
SELECT count(*) FROM tin_nhan WHERE ma_client = '11111111-0000-0000-0000-000000000001';

-- Bài 2.3
-- Thứ tự tin nhắn trong hội thoại: dùng id (bigserial) hay thời gian client? Chạy ví dụ hai tin gửi lệch giờ.
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung, tao_luc) VALUES (2, 1, gen_random_uuid(), 'gui truoc nhung dong ho client lech', now() + interval '1 hour'), (2, 2, gen_random_uuid(), 'gui sau', now());
SELECT id, noi_dung FROM tin_nhan WHERE hoi_thoai_id = 2 ORDER BY id;
-- Giải thích: Thứ tự hội thoại theo id do server cấp; không tin đồng hồ client.

-- Bài 2.4
-- Đồng bộ lại khi mất kết nối: client gửi last_id đã nhận, server trả các tin có id > last_id.
SELECT id, noi_dung FROM tin_nhan WHERE hoi_thoai_id = 2 AND id > 0 ORDER BY id LIMIT 100;
-- Giải thích: Mẫu "catch-up" sau khi kết nối lại WebSocket.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Outbox: ghi tin nhắn và sự kiện cần broadcast trong CÙNG transaction.
BEGIN;
WITH t AS (INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (3, 1, gen_random_uuid(), 'qua outbox') RETURNING id)
INSERT INTO outbox (tin_id, kenh) SELECT id, 'hoi_thoai:3' FROM t;
COMMIT;
SELECT * FROM outbox;
-- Giải thích: Không bao giờ có tin đã lưu mà mất sự kiện (hoặc ngược lại).

-- Bài 3.2
-- Publisher đọc outbox bằng SKIP LOCKED, gửi đi rồi đánh dấu da_gui.
UPDATE outbox SET da_gui = true WHERE id IN (SELECT id FROM outbox WHERE NOT da_gui ORDER BY id LIMIT 100 FOR UPDATE SKIP LOCKED) RETURNING id, kenh;
-- Giải thích: Nếu publisher chết giữa chừng thì gửi lại: bên nhận phải idempotent (dedupe theo tin_id).

-- Bài 3.3
-- Bên nhận dedupe: bảng da_nhan(tin_id) để bỏ qua sự kiện lặp.
CREATE TABLE da_nhan (tin_id bigint PRIMARY KEY);
INSERT INTO da_nhan VALUES (1) ON CONFLICT DO NOTHING RETURNING tin_id;
INSERT INTO da_nhan VALUES (1) ON CONFLICT DO NOTHING RETURNING tin_id;

-- Bài 3.4
-- Xác nhận đã giao: cập nhật trạng thái chỉ tiến, không lùi (da_luu → da_giao → da_doc).
UPDATE tin_nhan SET trang_thai = 'da_giao' WHERE id = 1 AND trang_thai = 'da_luu' RETURNING id, trang_thai;
UPDATE tin_nhan SET trang_thai = 'da_luu' WHERE id = 1 AND trang_thai = 'da_luu' RETURNING id;
-- Giải thích: Điều kiện WHERE theo trạng thái cũ chặn ghi lùi khi ack đến muộn.

-- Bài 3.5
-- Ép trạng thái chỉ tiến bằng bảng thứ tự: viết UPDATE dùng CASE để so sánh mức.
UPDATE tin_nhan SET trang_thai = 'da_doc' WHERE id = 1 AND CASE trang_thai WHEN 'da_luu' THEN 1 WHEN 'da_giao' THEN 2 ELSE 3 END < 3 RETURNING id, trang_thai;

-- Bài 3.6
-- Độ trễ ghi: chèn 1000 tin trong 1 transaction và trong 1000 transaction. So sánh thời gian (clock_timestamp).
DO $$
DECLARE t0 timestamptz := clock_timestamp(); g int;
BEGIN
  INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) SELECT 9, 1, gen_random_uuid(), 'b' FROM generate_series(1,1000);
  RAISE NOTICE '1000 tin 1 lenh: % ms', round(extract(epoch FROM clock_timestamp() - t0) * 1000, 1);
END $$;
-- Cách 2: 1000 transaction (COMMIT sau mỗi tin; chạy khối này ngoài BEGIN...COMMIT).
DO $$
DECLARE t0 timestamptz := clock_timestamp(); g int;
BEGIN
  FOR g IN 1..1000 LOOP
    INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (9, 1, gen_random_uuid(), 'c');
    COMMIT;
  END LOOP;
  RAISE NOTICE '1000 transaction: % ms', round(extract(epoch FROM clock_timestamp() - t0) * 1000, 1);
END $$;
-- Giải thích: Gom nhiều tin thành một lô (group commit ở tầng app) giảm số fsync; nhưng đừng làm chậm tin đơn lẻ.

-- Bài 3.7
-- synchronous_commit: xem giá trị và nêu đánh đổi khi tắt cho tin nhắn ít quan trọng (typing indicator không lưu DB).
SHOW synchronous_commit;
-- Giải thích: Tin nhắn cần bền vững → giữ on; trạng thái tạm (đang gõ, online) đặt ở Redis, không ghi DB.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Tải đồng thời: hai thiết bị cùng người gửi gửi cùng ma_client (HAI PHIÊN). Kết quả?
-- A: BEGIN; INSERT INTO tin_nhan (...,'ma_client X'...);
-- B: INSERT INTO tin_nhan (...,'ma_client X'...) ON CONFLICT DO NOTHING;  -- chờ A commit
-- A: COMMIT;   -- B: không chèn, trả 0 dòng
SELECT 'UNIQUE tuần tự hóa các yêu cầu trùng' AS ket_luan;

-- Bài 4.2
-- Hạn chế tốc độ gửi (rate limit) bằng SQL: đếm tin của người gửi trong 10 giây gần nhất và từ chối nếu > 20.
SELECT count(*) > 20 AS vuot_nguong FROM tin_nhan WHERE nguoi_gui_id = 1 AND tao_luc > now() - interval '10 seconds';
-- Giải thích: Thực tế rate limit nên đặt ở Redis (INCR + EXPIRE) để không tốn DB.

-- Bài 4.3
-- Redis cho trạng thái tạm: liệt kê dữ liệu nên ở Redis và dữ liệu nên ở PostgreSQL (bảng VALUES).
SELECT * FROM (VALUES ('Tin nhắn','PostgreSQL','Bền vững, truy vấn lịch sử'),('Đã đọc đến','PostgreSQL','Cần bền vững nhưng ít thay đổi'),('Online / đang gõ','Redis (TTL)','Tạm thời, thay đổi liên tục'),('Rate limit','Redis','Đếm nhanh theo cửa sổ'),('Pub/Sub broadcast','Redis hoặc broker','Đẩy tới các node WebSocket')) t(du_lieu, noi_luu, ly_do);

-- Bài 4.4
-- LISTEN/NOTIFY của PostgreSQL: gửi thông báo khi có tin mới (mô tả và thử).
LISTEN kenh_tin;
SELECT pg_notify('kenh_tin', '{"hoi_thoai":1,"id":1}');
UNLISTEN kenh_tin;
-- Giải thích: Phù hợp quy mô nhỏ; quy mô lớn dùng Redis Pub/Sub, SNS/SQS hoặc Kafka.

-- Bài 4.5
-- Bảng đệm để gửi thông báo đẩy (push) cho người offline: viết truy vấn tìm tin chưa giao quá 30 giây.
SELECT id, hoi_thoai_id FROM tin_nhan WHERE trang_thai = 'da_luu' AND tao_luc < now() - interval '30 seconds' ORDER BY id LIMIT 100;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: gửi thành công nhưng ack bị mất rồi client hiển thị "gửi thất bại" và người dùng bấm gửi lại. Không có ma_client thì sao?
SELECT 'Không có khóa idempotency → tin bị lưu hai lần; ma_client sinh phía client cho mỗi tin chặn điều này' AS ket_luan;

-- Bài 5.2
-- Dự đoán: broadcast TRƯỚC khi commit DB gây gì?
SELECT 'Người nhận thấy tin chưa tồn tại nếu transaction rollback hoặc đọc lại thấy rỗng: luôn broadcast sau commit (outbox)' AS ket_luan;

-- Bài 5.3
-- Dự đoán: gửi tin 5000 ký tự có bị chặn không nếu có CHECK độ dài 4000?
-- LỖI MONG ĐỢI: vi phạm CHECK
CREATE TABLE tn_check (noi_dung text CHECK (length(noi_dung) <= 4000));
INSERT INTO tn_check VALUES (repeat('x', 5000));
-- Giải thích: Kiểm tra độ dài ở cả API và DB.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: INSERT thiếu cột bắt buộc ma_client.
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 3, gen_random_uuid(), 'da co ma client');

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Mô tả sequence gửi/nhận tin (client A → API → PostgreSQL → outbox → broker → WebSocket node → client B) thành bảng bước: ai làm gì, ghi vào đâu, nếu bước này lỗi thì sao.
SELECT * FROM (VALUES (1,'Client A','Sinh ma_client, gửi POST /messages','Retry cùng ma_client'),(2,'API','Kiểm tra quyền, INSERT tin_nhan + outbox trong 1 transaction','Lỗi DB → 5xx, client retry'),(3,'API','Trả ack với id','Mất ack → client retry, nhận id cũ'),(4,'Publisher','Đọc outbox (SKIP LOCKED), phát lên broker','Chết giữa chừng → phát lại, người nhận dedupe'),(5,'WebSocket node','Đẩy tới client B đang online','Offline → bỏ qua, dùng catch-up/push'),(6,'Client B','Gửi ack da_giao','Mất ack → gửi lại, UPDATE chỉ tiến')) t(buoc, thanh_phan, hanh_dong, khi_loi);
-- Giải thích: Sơ đồ sequence vẽ bằng Mermaid/PlantUML dựa trên bảng này.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Chat: lưu tin nhắn, xác nhận gửi, retry và chống trùng" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Sequence diagram gửi/nhận message.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Client luôn nhận lại id, dù là lần đầu hay lần lặp.
--   • Thứ tự hội thoại theo id do server cấp; không tin đồng hồ client.
--   • Mẫu "catch-up" sau khi kết nối lại WebSocket.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
