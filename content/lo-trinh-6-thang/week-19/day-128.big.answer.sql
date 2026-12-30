-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 128 — CASE DỊCH VỤ ẢNH: SCHEMA UPLOAD SESSION, METADATA, OWNERSHIP, STATUS VÀ INDEX
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: API contract + ERD.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Dựng schema thật cho dịch vụ ảnh (chỉ metadata, ảnh nằm ở S3) rồi viết các truy vấn chính. Làm trong schema lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS anh_the, the, anh, upload_session, album, nguoi_dung CASCADE;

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
-- Bảng nguoi_dung(id uuid PK, email duy nhất, tao_luc).
CREATE TABLE nguoi_dung (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), email text NOT NULL UNIQUE, tao_luc timestamptz NOT NULL DEFAULT now());

-- Ví dụ 2:
-- Bảng album(id, chu_id → nguoi_dung, ten, che_do chỉ nhận private/public).
CREATE TABLE album (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), chu_id uuid NOT NULL REFERENCES nguoi_dung(id) ON DELETE CASCADE, ten text NOT NULL, che_do text NOT NULL DEFAULT 'private' CHECK (che_do IN ('private','public')), tao_luc timestamptz NOT NULL DEFAULT now());


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Bảng upload_session: id, chu_id, ten_file, kich_thuoc tối đa 20 MB, trang_thai (khoi_tao, dang_tai, xong, huy, het_han), het_han_luc.
CREATE TABLE upload_session (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), chu_id uuid NOT NULL REFERENCES nguoi_dung(id), ten_file text NOT NULL, kich_thuoc bigint NOT NULL CHECK (kich_thuoc > 0 AND kich_thuoc <= 20*1024*1024), trang_thai text NOT NULL DEFAULT 'khoi_tao' CHECK (trang_thai IN ('khoi_tao','dang_tai','xong','huy','het_han')), het_han_luc timestamptz NOT NULL DEFAULT now() + interval '15 minutes', tao_luc timestamptz NOT NULL DEFAULT now());
-- Giải thích: Upload session cho phép client tải trực tiếp lên S3 bằng presigned URL.

-- Bài 2.2
-- Bảng anh: id, chu_id, album_id (nullable), session_id duy nhất, khoa_s3 duy nhất, mime, rong/cao > 0, trang_thai (cho_xu_ly, san_sang, loi), xoa_luc (soft delete).
CREATE TABLE anh (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), chu_id uuid NOT NULL REFERENCES nguoi_dung(id), album_id uuid REFERENCES album(id) ON DELETE SET NULL, session_id uuid NOT NULL UNIQUE REFERENCES upload_session(id), khoa_s3 text NOT NULL UNIQUE, mime text NOT NULL CHECK (mime IN ('image/jpeg','image/png','image/webp')), rong int CHECK (rong > 0), cao int CHECK (cao > 0), trang_thai text NOT NULL DEFAULT 'cho_xu_ly' CHECK (trang_thai IN ('cho_xu_ly','san_sang','loi')), xoa_luc timestamptz, tao_luc timestamptz NOT NULL DEFAULT now());
-- Giải thích: session_id UNIQUE chặn tạo hai ảnh từ cùng một lần upload (idempotent khi retry).

-- Bài 2.3
-- Bảng the và anh_the (nhiều-nhiều) với khóa chính ghép.
CREATE TABLE the (id serial PRIMARY KEY, ten text NOT NULL UNIQUE);
CREATE TABLE anh_the (anh_id uuid REFERENCES anh(id) ON DELETE CASCADE, the_id int REFERENCES the(id), PRIMARY KEY (anh_id, the_id));

-- Bài 2.4
-- Index cho khóa ngoại và truy vấn chính: anh theo (chu_id, tao_luc DESC) chỉ ảnh chưa xóa; anh theo album; anh_the theo the_id.
CREATE INDEX idx_anh_chu_moi ON anh (chu_id, tao_luc DESC, id DESC) WHERE xoa_luc IS NULL;
CREATE INDEX idx_anh_album ON anh (album_id) WHERE album_id IS NOT NULL;
CREATE INDEX idx_anh_the_the ON anh_the (the_id, anh_id);
CREATE INDEX idx_session_het_han ON upload_session (het_han_luc) WHERE trang_thai IN ('khoi_tao','dang_tai');

-- Bài 2.5
-- Dữ liệu mẫu: 3 người dùng, 2 album, 30 ảnh (qua upload_session).
INSERT INTO nguoi_dung (email) SELECT 'u' || g || '@x.com' FROM generate_series(1,3) g;
INSERT INTO album (chu_id, ten, che_do) SELECT id, 'Album cua ' || email, CASE WHEN email = 'u1@x.com' THEN 'public' ELSE 'private' END FROM nguoi_dung WHERE email IN ('u1@x.com','u2@x.com');
INSERT INTO upload_session (chu_id, ten_file, kich_thuoc, trang_thai) SELECT n.id, 'f' || g || '.jpg', 1000 + g, 'xong' FROM nguoi_dung n CROSS JOIN generate_series(1,10) g;
INSERT INTO anh (chu_id, session_id, khoa_s3, mime, rong, cao, trang_thai, album_id) SELECT s.chu_id, s.id, 'uploads/' || s.id || '.jpg', 'image/jpeg', 800, 600, 'san_sang', (SELECT a.id FROM album a WHERE a.chu_id = s.chu_id LIMIT 1) FROM upload_session s;
SELECT count(*) FROM anh;

-- Bài 2.6
-- Truy vấn chính 1: 20 ảnh mới nhất của một người dùng (keyset), chưa xóa. EXPLAIN dùng index nào?
EXPLAIN SELECT id, khoa_s3, tao_luc FROM anh WHERE chu_id = (SELECT id FROM nguoi_dung WHERE email = 'u1@x.com') AND xoa_luc IS NULL ORDER BY tao_luc DESC, id DESC LIMIT 20;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Truy vấn chính 2: liệt kê ảnh của album, chỉ khi album public hoặc người xem là chủ.
SELECT a.id, a.khoa_s3 FROM anh a JOIN album al ON al.id = a.album_id WHERE al.id = (SELECT id FROM album LIMIT 1) AND a.xoa_luc IS NULL AND (al.che_do = 'public' OR al.chu_id = (SELECT id FROM nguoi_dung WHERE email = 'u1@x.com'));
-- Giải thích: Kiểm tra quyền (ownership) nằm trong cùng truy vấn.

-- Bài 3.2
-- Truy vấn chính 3: tìm ảnh theo thẻ của chính chủ.
INSERT INTO the (ten) VALUES ('meo'), ('bien') ON CONFLICT DO NOTHING;
INSERT INTO anh_the SELECT (SELECT id FROM anh LIMIT 1), id FROM the ON CONFLICT DO NOTHING;
SELECT a.id FROM anh a JOIN anh_the at ON at.anh_id = a.id JOIN the t ON t.id = at.the_id WHERE t.ten = 'meo' AND a.chu_id = (SELECT chu_id FROM anh LIMIT 1) AND a.xoa_luc IS NULL;

-- Bài 3.3
-- Bước hoàn tất upload: cập nhật session → xong và tạo anh trong một transaction, idempotent khi gọi lại.
INSERT INTO upload_session (id, chu_id, ten_file, kich_thuoc) SELECT '00000000-0000-0000-0000-000000000001', id, 'moi.jpg', 5000 FROM nguoi_dung WHERE email = 'u1@x.com';  -- session đang chờ
BEGIN;
UPDATE upload_session SET trang_thai = 'xong' WHERE id = '00000000-0000-0000-0000-000000000001' AND trang_thai IN ('khoi_tao','dang_tai');
INSERT INTO anh (chu_id, session_id, khoa_s3, mime, trang_thai) SELECT chu_id, id, 'uploads/' || id || '.jpg', 'image/jpeg', 'cho_xu_ly' FROM upload_session WHERE id = '00000000-0000-0000-0000-000000000001' AND trang_thai = 'xong' ON CONFLICT (session_id) DO NOTHING RETURNING id, trang_thai;
COMMIT;
-- Chạy lại khối BEGIN...COMMIT: UPDATE và INSERT đều ảnh hưởng 0 dòng.

-- Bài 3.4
-- Hàng đợi xử lý ảnh (tạo thumbnail): worker lấy ảnh cho_xu_ly bằng SKIP LOCKED và đánh dấu san_sang.
UPDATE anh SET trang_thai = 'san_sang', rong = 800, cao = 600 WHERE id IN (SELECT id FROM anh WHERE trang_thai = 'cho_xu_ly' ORDER BY tao_luc LIMIT 5 FOR UPDATE SKIP LOCKED) RETURNING id;

-- Bài 3.5
-- Dọn session hết hạn: chuyển các session chưa xong quá hạn thành het_han.
UPDATE upload_session SET trang_thai = 'het_han' WHERE trang_thai IN ('khoi_tao','dang_tai') AND het_han_luc < now() RETURNING id;

-- Bài 3.6
-- Soft delete: đánh dấu xóa và đảm bảo truy vấn danh sách không còn thấy. Dùng view cho tiện.
CREATE VIEW anh_con AS SELECT * FROM anh WHERE xoa_luc IS NULL;
UPDATE anh SET xoa_luc = now() WHERE id = (SELECT id FROM anh LIMIT 1);
SELECT count(*) AS con, (SELECT count(*) FROM anh) AS tong FROM anh_con;

-- Bài 3.7
-- Thống kê dung lượng mỗi người dùng (tổng kich_thuoc ảnh chưa xóa) để áp hạn mức.
SELECT n.email, coalesce(sum(s.kich_thuoc), 0) AS tong_byte FROM nguoi_dung n LEFT JOIN anh a ON a.chu_id = n.id AND a.xoa_luc IS NULL LEFT JOIN upload_session s ON s.id = a.session_id GROUP BY n.email ORDER BY 1;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Chặn vượt hạn mức dung lượng: kiểm tra trong cùng transaction với khóa người dùng (FOR UPDATE) trước khi tạo session.
BEGIN;
SELECT id FROM nguoi_dung WHERE email = 'u3@x.com' FOR UPDATE;
SELECT coalesce(sum(kich_thuoc), 0) + 1000 <= 100000 AS con_cho FROM upload_session WHERE chu_id = (SELECT id FROM nguoi_dung WHERE email = 'u3@x.com') AND trang_thai IN ('khoi_tao','dang_tai','xong');
COMMIT;
-- Giải thích: Khóa dòng người dùng tuần tự hóa các upload đồng thời của cùng một người.

-- Bài 4.2
-- Ảnh trùng (cùng nội dung): thêm cột sha256 và UNIQUE (chu_id, sha256) để khử trùng lặp.
ALTER TABLE anh ADD COLUMN sha256 text;
CREATE UNIQUE INDEX ux_anh_chu_sha ON anh (chu_id, sha256) WHERE sha256 IS NOT NULL AND xoa_luc IS NULL;

-- Bài 4.3
-- Phân vùng theo thời gian cho bảng lớn: tạo bảng anh_log phân vùng theo tháng (RANGE) và một phân vùng.
CREATE TABLE anh_log (id bigserial, tao_luc timestamptz NOT NULL, noi_dung text, PRIMARY KEY (id, tao_luc)) PARTITION BY RANGE (tao_luc);
CREATE TABLE anh_log_2026_11 PARTITION OF anh_log FOR VALUES FROM ('2026-11-01') TO ('2026-12-01');
INSERT INTO anh_log (tao_luc, noi_dung) VALUES ('2026-11-07', 'x');
EXPLAIN SELECT * FROM anh_log WHERE tao_luc >= '2026-11-05' AND tao_luc < '2026-11-08';
-- Giải thích: Khóa chính phân vùng phải chứa cột phân vùng; xóa dữ liệu cũ bằng DROP PARTITION.

-- Bài 4.4
-- Ước lượng kích thước: 10 triệu ảnh x dòng trung bình bao nhiêu byte? Tính từ pg_column_size.
SELECT avg(pg_column_size(a.*))::int AS byte_moi_dong, (avg(pg_column_size(a.*)) * 10000000 / 1024 / 1024 / 1024)::numeric(10,2) AS gb_10_trieu_dong FROM anh a;
-- Giải thích: Cộng thêm index: thường tương đương hoặc lớn hơn bảng.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: lưu chính ảnh (bytea) trong PostgreSQL có hợp lý không? So sánh với lưu khoa_s3.
SELECT 'Lưu file lớn trong DB làm phình bảng, backup chậm, tốn bộ nhớ đệm; nên lưu ở S3 và giữ metadata trong DB' AS ket_luan;

-- Bài 5.2
-- Dự đoán: xóa người dùng khi còn ảnh có bị chặn không (anh.chu_id không CASCADE)?
-- LỖI MONG ĐỢI: vi phạm khóa ngoại (upload_session và anh đều trỏ tới nguoi_dung)
DELETE FROM nguoi_dung WHERE id = (SELECT chu_id FROM anh LIMIT 1);
-- Giải thích: Chủ ý chặn: xóa tài khoản cần quy trình dọn ảnh ở S3 trước.

-- Bài 5.3
-- Dự đoán: chèn ảnh với mime = 'image/gif' hoặc kích thước session 30 MB sẽ bị gì?
-- LỖI MONG ĐỢI: vi phạm CHECK kich_thuoc
INSERT INTO upload_session (chu_id, ten_file, kich_thuoc) SELECT id, 'lon.jpg', 30*1024*1024 FROM nguoi_dung LIMIT 1;

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE INDEX trên anh(xoa_luc IS NULL) bị sai cú pháp. Viết partial index đúng.
CREATE INDEX idx_anh_con ON anh (tao_luc) WHERE xoa_luc IS NULL;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết API contract cho 4 endpoint (tạo session, lấy presigned URL, hoàn tất upload, liệt kê ảnh) kèm bảng ánh xạ mỗi endpoint → câu SQL chính → index sử dụng.
SELECT * FROM (VALUES ('POST /uploads','INSERT upload_session','PK'),('POST /uploads/{id}/complete','INSERT anh ON CONFLICT (session_id) DO NOTHING','ux session_id'),('GET /photos?cursor','keyset theo (tao_luc,id)','idx_anh_chu_moi'),('GET /albums/{id}/photos','JOIN album + quyền','idx_anh_album')) t(endpoint, sql_chinh, index_dung);
-- Giải thích: Phần ERD vẽ ở công cụ của bạn (dbdiagram.io hoặc draw.io) dựa trên DDL trên.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Case dịch vụ ảnh: schema upload session, metadata, ownership, status và index" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → API contract + ERD.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Upload session cho phép client tải trực tiếp lên S3 bằng presigned URL.
--   • session_id UNIQUE chặn tạo hai ảnh từ cùng một lần upload (idempotent khi retry).
--   • Kiểm tra quyền (ownership) nằm trong cùng truy vấn.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
