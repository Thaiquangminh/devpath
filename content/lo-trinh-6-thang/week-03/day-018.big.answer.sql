-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 018 — OPTIMISTIC CONCURRENCY: CỘT VERSION VÀ KIỂM TRA LÚC UPDATE
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đề xuất API response khi dữ liệu đã bị người khác cập nhật.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Làm trong schema lab. Mô phỏng hai người cùng sửa một hồ sơ mèo bằng cột version.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS meo, ton_kho;
CREATE TABLE meo (id int PRIMARY KEY, ten text NOT NULL, mo_ta text, version int NOT NULL DEFAULT 1, cap_nhat timestamptz NOT NULL DEFAULT now());
INSERT INTO meo (id, ten, mo_ta) VALUES (1,'Mimi','hien'),(2,'Luna','nghich');
CREATE TABLE ton_kho (id int PRIMARY KEY, sl int NOT NULL CHECK (sl >= 0));
INSERT INTO ton_kho VALUES (1, 5);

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
-- Đọc hồ sơ mèo id = 1, ghi nhớ version.
SELECT id, ten, mo_ta, version FROM meo WHERE id = 1;

-- Ví dụ 2:
-- Cập nhật mô tả chỉ khi version vẫn = 1, đồng thời tăng version. Xem số dòng bị ảnh hưởng.
UPDATE meo SET mo_ta = 'rat hien', version = version + 1, cap_nhat = now() WHERE id = 1 AND version = 1;
SELECT id, mo_ta, version FROM meo WHERE id = 1;
-- Giải thích: Câu lệnh trả "UPDATE 1" khi thành công.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (20 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Mô phỏng người dùng B giữ version cũ (1) và sửa sau đó. Chuyện gì xảy ra?
UPDATE meo SET mo_ta = 'de thuong', version = version + 1 WHERE id = 1 AND version = 1;
SELECT id, mo_ta, version FROM meo WHERE id = 1;
-- Giải thích: Trả "UPDATE 0": ứng dụng hiểu là xung đột và báo 409 Conflict.

-- Bài 2.2
-- Dùng RETURNING để lấy version mới sau khi cập nhật thành công.
UPDATE meo SET mo_ta = 'hien lanh', version = version + 1 WHERE id = 1 AND version = 2 RETURNING id, version;

-- Bài 2.3
-- Phân biệt "không tìm thấy" và "xung đột version" bằng một truy vấn kiểm tra sau khi UPDATE trả 0 dòng.
WITH u AS (UPDATE meo SET mo_ta = 'xx', version = version + 1 WHERE id = 1 AND version = 1 RETURNING 1)
SELECT CASE WHEN EXISTS (SELECT 1 FROM u) THEN 'thanh cong' WHEN EXISTS (SELECT 1 FROM meo WHERE id = 1) THEN 'xung dot version' ELSE 'khong ton tai' END AS ket_qua;

-- Bài 2.4
-- Dùng cột cap_nhat (timestamp) làm token thay cho version. Nêu nhược điểm.
UPDATE meo SET mo_ta = 'dung timestamp', cap_nhat = now() WHERE id = 2 AND cap_nhat = (SELECT cap_nhat FROM meo WHERE id = 2);
-- Giải thích: Độ phân giải thời gian có thể trùng; version số nguyên an toàn hơn.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Dùng xmin (cột hệ thống) làm version miễn phí: SELECT xmin, * và so sánh.
SELECT xmin::text AS phien_ban, * FROM meo WHERE id = 2;
UPDATE meo SET mo_ta = 'doi' WHERE id = 2 AND xmin = (SELECT xmin FROM meo WHERE id = 2);
SELECT xmin::text, mo_ta FROM meo WHERE id = 2;
-- Giải thích: xmin đổi mỗi lần UPDATE, nhưng không ổn định qua dump/restore.

-- Bài 3.2
-- Trigger tự tăng version trên mọi UPDATE để ứng dụng không quên.
CREATE OR REPLACE FUNCTION tg_tang_version() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.version := OLD.version + 1; NEW.cap_nhat := now(); RETURN NEW; END $$;
CREATE TRIGGER trg_meo_version BEFORE UPDATE ON meo FOR EACH ROW EXECUTE FUNCTION tg_tang_version();
UPDATE meo SET ten = 'Luna2' WHERE id = 2;
SELECT id, ten, version FROM meo WHERE id = 2;
-- Giải thích: Ứng dụng vẫn phải gửi version cũ trong điều kiện WHERE.

-- Bài 3.3
-- Hàm cap_nhat_meo(id, ten_moi, ver) trả về true/false theo version.
CREATE OR REPLACE FUNCTION cap_nhat_meo(p_id int, p_ten text, p_ver int) RETURNS boolean LANGUAGE plpgsql AS $$
DECLARE n int;
BEGIN
  UPDATE meo SET ten = p_ten WHERE id = p_id AND version = p_ver;
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n = 1;
END $$;
SELECT cap_nhat_meo(2, 'Luna3', (SELECT version FROM meo WHERE id = 2));
SELECT cap_nhat_meo(2, 'Luna4', 1);

-- Bài 3.4
-- Giảm tồn kho an toàn: UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0, kiểm tra số dòng.
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0 RETURNING sl;
-- Giải thích: Điều kiện nằm trong WHERE nên nguyên tử, không cần version.

-- Bài 3.5
-- Giảm tồn kho 6 lần liên tiếp: lần cuối trả gì? Thử.
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0;
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0;
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0;
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0;
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0;
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0 RETURNING sl;
-- Giải thích: Lần thứ 6 trả 0 dòng (hết hàng).

-- Bài 3.6
-- Pessimistic vs optimistic: so sánh bằng bảng ưu/nhược trong một truy vấn VALUES.
SELECT * FROM (VALUES
 ('Optimistic','Không giữ khóa, hợp khi ít xung đột, cần retry khi xung đột'),
 ('Pessimistic (FOR UPDATE)','Giữ khóa, hợp khi xung đột nhiều/chi phí retry cao, nguy cơ chờ và deadlock')
) t(kieu, nhan_xet);

-- Bài 3.7
-- ETag HTTP: sinh ETag từ id và version để trả về client, kiểm tra If-Match.
SELECT id, md5(id::text || ':' || version::text) AS etag FROM meo ORDER BY id;
-- Giải thích: Client gửi If-Match: etag; server so khớp trước khi UPDATE.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Hợp nhất xung đột: khi version lệch, trả cả bản mới nhất để người dùng chọn. Viết truy vấn lấy bản hiện tại.
SELECT id, ten, mo_ta, version FROM meo WHERE id = 1;
-- Giải thích: Trả 409 kèm dữ liệu hiện tại để giao diện hiển thị khác biệt.

-- Bài 4.2
-- Optimistic với nhiều cột: chỉ cập nhật cột thay đổi, version là của cả dòng. Viết UPDATE động (COALESCE) giữ nguyên cột NULL.
UPDATE meo SET ten = COALESCE(NULL, ten), mo_ta = COALESCE('moi', mo_ta), version = version + 1 WHERE id = 1 AND version = (SELECT version FROM meo WHERE id = 1) RETURNING *;

-- Bài 4.3
-- Đo xung đột: mô phỏng 1000 lần cập nhật ngẫu nhiên với 5% dùng version cũ, đếm số thất bại.
WITH t AS (SELECT g, CASE WHEN random() < 0.05 THEN 0 ELSE (SELECT version FROM meo WHERE id = 1) END AS ver FROM generate_series(1,1000) g)
SELECT count(*) FILTER (WHERE ver = 0) AS xung_dot, count(*) AS tong FROM t;
-- Giải thích: Tỉ lệ xung đột thấp thì optimistic hiệu quả hơn khóa.

-- Bài 4.4
-- Idempotent + optimistic: kết hợp UNIQUE (request_id) để một yêu cầu chỉ áp dụng một lần.
CREATE TABLE yeu_cau_da_xu_ly (request_id uuid PRIMARY KEY, luc timestamptz DEFAULT now());
INSERT INTO yeu_cau_da_xu_ly (request_id) VALUES ('11111111-1111-1111-1111-111111111111') ON CONFLICT DO NOTHING;
INSERT INTO yeu_cau_da_xu_ly (request_id) VALUES ('11111111-1111-1111-1111-111111111111') ON CONFLICT DO NOTHING;
SELECT count(*) FROM yeu_cau_da_xu_ly;

-- Bài 4.5
-- UPSERT với version: INSERT ... ON CONFLICT (id) DO UPDATE ... WHERE meo.version = EXCLUDED.version.
INSERT INTO meo (id, ten, mo_ta, version) VALUES (2, 'Luna5', 'upsert', (SELECT version FROM meo WHERE id = 2)) ON CONFLICT (id) DO UPDATE SET ten = EXCLUDED.ten, mo_ta = EXCLUDED.mo_ta, version = meo.version + 1 WHERE meo.version = EXCLUDED.version RETURNING id, version;
-- Giải thích: Điều kiện WHERE của DO UPDATE là chỗ kiểm tra version.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: nếu ứng dụng quên tăng version thì lần sau chuyện gì xảy ra?
UPDATE meo SET mo_ta = 'quen tang' WHERE id = 1;
SELECT version FROM meo WHERE id = 1;
-- Giải thích: Version không đổi nên hai người sửa liên tiếp không bị phát hiện (mất ý nghĩa). Dùng trigger để chắc chắn.

-- Bài 5.2
-- Dự đoán: version int tràn sau bao nhiêu lần update? Kiểu dữ liệu nên dùng?
SELECT 2147483647 AS max_int, 9223372036854775807 AS max_bigint;
-- Giải thích: Với hồ sơ cập nhật cực nhiều có thể dùng bigint.

-- Bài 5.3
-- Dự đoán: SELECT rồi UPDATE theo version trong READ COMMITTED có an toàn không nếu quên điều kiện version?
SELECT 'Phải đặt version trong WHERE của UPDATE; nếu chỉ SELECT kiểm tra rồi UPDATE sau, vẫn có khoảng hở (race)' AS ket_luan;

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: UPDATE meo SET version = version + 1 WHERE id = 1 AND version = '1' (so sánh sai kiểu).
UPDATE meo SET version = version + 1 WHERE id = 1 AND version = (SELECT version FROM meo WHERE id = 1);
-- Giải thích: Version là số nguyên; giữ đúng kiểu. Lưu ý: PostgreSQL tự hiểu hằng '1' là số nên câu gốc vẫn chạy;
--   lỗi chỉ lộ ra khi ứng dụng gửi tham số kiểu text (operator does not exist: integer = text).

-- Bài 6.2
-- Sửa: UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 khi sl = 0 gây lỗi CHECK. Viết lại để trả 0 dòng thay vì lỗi.
UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0;
-- Giải thích: Điều kiện sl > 0 chặn trước, tránh lỗi CHECK.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế PUT /cats/{id} cho CatHub: bắt buộc header If-Match: version. Viết câu SQL UPDATE có kiểm tra version, trả version mới hoặc 0 dòng, và mô tả mã HTTP 200/404/409/412.
UPDATE meo SET ten = 'Mimi moi', mo_ta = 'cap nhat', version = version + 1, cap_nhat = now() WHERE id = 1 AND version = (SELECT version FROM meo WHERE id = 1) RETURNING id, version;
-- Giải thích: 0 dòng + dòng không tồn tại → 404; 0 dòng + còn tồn tại → 412 (precondition failed) hoặc 409; thiếu If-Match → 428.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Optimistic concurrency: cột version và kiểm tra lúc UPDATE" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Đề xuất API response khi dữ liệu đã bị người khác cập nhật.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Câu lệnh trả "UPDATE 1" khi thành công.
--   • Trả "UPDATE 0": ứng dụng hiểu là xung đột và báo 409 Conflict.
--   • Độ phân giải thời gian có thể trùng; version số nguyên an toàn hơn.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
