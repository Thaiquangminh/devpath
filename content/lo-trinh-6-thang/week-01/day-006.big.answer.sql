-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 006 — CONSTRAINT VÀ QUAN HỆ: PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Migration/schema có constraint cần thiết.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Mỗi bài "LỖI MONG ĐỢI" sẽ báo lỗi khi chạy, đó là điều bạn cần quan sát và ghi lại. Làm trong schema lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
CREATE EXTENSION IF NOT EXISTS btree_gist;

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
-- Tạo bảng chu (id serial PRIMARY KEY, ten text NOT NULL, email text UNIQUE) và bảng meo (id serial PRIMARY KEY, ten text NOT NULL, tuoi_thang int CHECK (tuoi_thang >= 0), chu_id int REFERENCES chu(id)).
CREATE TABLE chu (id serial PRIMARY KEY, ten text NOT NULL, email text UNIQUE);
CREATE TABLE meo (id serial PRIMARY KEY, ten text NOT NULL, tuoi_thang int CHECK (tuoi_thang >= 0), chu_id int REFERENCES chu(id));

-- Ví dụ 2:
-- Chèn hợp lệ: 2 chủ (An, Bình) và 2 mèo (Mimi của An, Luna chưa có chủ).
INSERT INTO chu (ten, email) VALUES ('An','an@x.com'), ('Bình','binh@x.com');
INSERT INTO meo (ten, tuoi_thang, chu_id) VALUES ('Mimi', 24, 1), ('Luna', 12, NULL);
SELECT * FROM chu;
SELECT * FROM meo;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- LỖI MONG ĐỢI: chèn chủ thứ ba có email trùng 'an@x.com'. Ghi lại thông báo lỗi.
INSERT INTO chu (ten, email) VALUES ('Chi','an@x.com');
-- Giải thích: duplicate key value violates unique constraint "chu_email_key".

-- Bài 2.2
-- LỖI MONG ĐỢI: chèn chủ không có tên.
INSERT INTO chu (email) VALUES ('c@x.com');
-- Giải thích: null value in column "ten" violates not-null constraint.

-- Bài 2.3
-- LỖI MONG ĐỢI: chèn mèo có tuoi_thang = -3.
INSERT INTO meo (ten, tuoi_thang) VALUES ('Tom', -3);
-- Giải thích: violates check constraint "meo_tuoi_thang_check".

-- Bài 2.4
-- LỖI MONG ĐỢI: chèn mèo thuộc chu_id = 99 (không tồn tại).
INSERT INTO meo (ten, tuoi_thang, chu_id) VALUES ('Tom', 12, 99);
-- Giải thích: violates foreign key constraint "meo_chu_id_fkey".

-- Bài 2.5
-- LỖI MONG ĐỢI: xóa chủ An (id = 1) khi Mimi còn tham chiếu.
DELETE FROM chu WHERE id = 1;
-- Giải thích: Mặc định ON DELETE NO ACTION nên bị chặn.

-- Bài 2.6
-- Chèn hợp lệ hai chủ có email NULL. Có vi phạm UNIQUE không?
INSERT INTO chu (ten, email) VALUES ('Dũng', NULL), ('Em', NULL);
SELECT * FROM chu ORDER BY id;
-- Giải thích: PostgreSQL cho nhiều NULL trong cột UNIQUE (NULL không bằng NULL).

-- Bài 2.7
-- Xem các constraint đã tạo của bảng meo qua pg_constraint hoặc information_schema.table_constraints.
SELECT conname, contype, pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid = 'lab.meo'::regclass ORDER BY conname;
-- Giải thích: contype: p = PK, f = FK, u = UNIQUE, c = CHECK.

-- Bài 2.8
-- Thử cập nhật gây vi phạm: UPDATE meo SET chu_id = 99.
UPDATE meo SET chu_id = 99;
-- Giải thích: Constraint chạy cả khi UPDATE, không chỉ INSERT.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Đặt tên constraint tường minh khi tạo bảng don (id, meo_id FK, so_tien numeric CHECK > 0). Tên: fk_don_meo, ck_don_so_tien_duong.
CREATE TABLE don (
  id serial PRIMARY KEY,
  meo_id int NOT NULL,
  so_tien numeric(12,2) NOT NULL,
  CONSTRAINT fk_don_meo FOREIGN KEY (meo_id) REFERENCES meo(id),
  CONSTRAINT ck_don_so_tien_duong CHECK (so_tien > 0)
);
-- Giải thích: Đặt tên giúp thông báo lỗi dễ đọc và dễ DROP/đổi sau này.

-- Bài 3.2
-- Tạo lại FK với ON DELETE CASCADE giữa don và meo. Xóa một mèo và quan sát don.
ALTER TABLE don DROP CONSTRAINT fk_don_meo;
ALTER TABLE don ADD CONSTRAINT fk_don_meo FOREIGN KEY (meo_id) REFERENCES meo(id) ON DELETE CASCADE;
INSERT INTO don (meo_id, so_tien) VALUES (1, 100000), (1, 250000);
DELETE FROM meo WHERE id = 1;
SELECT * FROM don;
-- Giải thích: CASCADE xóa các dòng con theo. Dùng cẩn thận với dữ liệu quan trọng.

-- Bài 3.3
-- Dùng ON DELETE SET NULL: sửa FK meo.chu_id để khi xóa chủ thì meo.chu_id = NULL. Kiểm chứng.
ALTER TABLE meo DROP CONSTRAINT meo_chu_id_fkey;
ALTER TABLE meo ADD CONSTRAINT meo_chu_id_fkey FOREIGN KEY (chu_id) REFERENCES chu(id) ON DELETE SET NULL;
INSERT INTO meo (ten, tuoi_thang, chu_id) VALUES ('Kitty', 30, 2);
DELETE FROM chu WHERE id = 2;
SELECT * FROM meo;

-- Bài 3.4
-- ON DELETE RESTRICT khác NO ACTION chỗ nào? Tạo hai bảng thử và nêu khác biệt khi dùng DEFERRABLE.
CREATE TABLE cha (id int PRIMARY KEY);
CREATE TABLE con_restrict (id int, cha_id int REFERENCES cha(id) ON DELETE RESTRICT);
CREATE TABLE con_noaction (id int, cha_id int REFERENCES cha(id) ON DELETE NO ACTION DEFERRABLE INITIALLY DEFERRED);
INSERT INTO cha VALUES (1);
INSERT INTO con_restrict VALUES (1, 1);
INSERT INTO con_noaction VALUES (1, 1);
-- Giải thích: RESTRICT kiểm tra ngay lập tức; NO ACTION có thể hoãn tới cuối transaction nếu DEFERRABLE.

-- Bài 3.5
-- Khóa chính ghép: bảng meo_the (meo_id, the text) PRIMARY KEY (meo_id, the). Chèn cùng cặp hai lần (lỗi), và cùng meo với the khác (ổn).
CREATE TABLE meo_the (meo_id int, the text, PRIMARY KEY (meo_id, the));
INSERT INTO meo_the VALUES (1, 'cute'), (1, 'hien');
-- LỖI MONG ĐỢI: trùng khóa ghép
INSERT INTO meo_the VALUES (1, 'cute');

-- Bài 3.6
-- UNIQUE nhiều cột: bảng danh_gia(user_id, meo_id, so_sao) với UNIQUE (user_id, meo_id) và CHECK 1..5. Thử chèn hai đánh giá cùng cặp.
CREATE TABLE danh_gia (id serial PRIMARY KEY, user_id int NOT NULL, meo_id int NOT NULL, so_sao int NOT NULL CHECK (so_sao BETWEEN 1 AND 5), UNIQUE (user_id, meo_id));
INSERT INTO danh_gia (user_id, meo_id, so_sao) VALUES (1, 1, 5);
-- LỖI MONG ĐỢI: trùng (user_id, meo_id)
INSERT INTO danh_gia (user_id, meo_id, so_sao) VALUES (1, 1, 3);
-- LỖI MONG ĐỢI: so_sao = 6
INSERT INTO danh_gia (user_id, meo_id, so_sao) VALUES (2, 1, 6);

-- Bài 3.7
-- CHECK nhiều cột: bảng khuyen_mai(tu_ngay, den_ngay, giam_pct) với den_ngay >= tu_ngay và giam_pct trong (0, 100].
CREATE TABLE khuyen_mai (id serial PRIMARY KEY, tu_ngay date NOT NULL, den_ngay date NOT NULL, giam_pct numeric(5,2) NOT NULL, CHECK (den_ngay >= tu_ngay), CHECK (giam_pct > 0 AND giam_pct <= 100));
INSERT INTO khuyen_mai (tu_ngay, den_ngay, giam_pct) VALUES ('2024-01-01', '2024-01-31', 10);
-- LỖI MONG ĐỢI: ngày đảo
INSERT INTO khuyen_mai (tu_ngay, den_ngay, giam_pct) VALUES ('2024-02-01', '2024-01-01', 10);

-- Bài 3.8
-- DEFAULT và GENERATED: cột tong = so_luong * don_gia GENERATED ALWAYS AS (...) STORED. Chèn và đọc.
CREATE TABLE dong_don (id serial PRIMARY KEY, so_luong int NOT NULL CHECK (so_luong > 0), don_gia numeric(12,2) NOT NULL, tong numeric(14,2) GENERATED ALWAYS AS (so_luong * don_gia) STORED);
INSERT INTO dong_don (so_luong, don_gia) VALUES (3, 19.99);
SELECT * FROM dong_don;

-- Bài 3.9
-- Thêm constraint vào bảng đã có dữ liệu: ADD CONSTRAINT ... CHECK (...) NOT VALID rồi VALIDATE CONSTRAINT. Mô tả lợi ích.
INSERT INTO dong_don (so_luong, don_gia) VALUES (2, 5);
ALTER TABLE dong_don ADD CONSTRAINT ck_gia_duong CHECK (don_gia > 0) NOT VALID;
ALTER TABLE dong_don VALIDATE CONSTRAINT ck_gia_duong;
-- Giải thích: NOT VALID chỉ kiểm tra dòng mới, tránh khóa lâu; VALIDATE quét dữ liệu cũ với khóa nhẹ hơn.

-- Bài 3.10
-- Thêm NOT NULL cho cột đã có NULL: dự đoán lỗi, rồi xử lý dữ liệu và thêm lại.
CREATE TABLE tam (id int, ten text);
INSERT INTO tam VALUES (1, 'a'), (2, NULL);
-- LỖI MONG ĐỢI: có NULL
ALTER TABLE tam ALTER COLUMN ten SET NOT NULL;
UPDATE tam SET ten = 'khong ten' WHERE ten IS NULL;
ALTER TABLE tam ALTER COLUMN ten SET NOT NULL;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Partial unique index: mỗi (user, mèo) chỉ được có MỘT đơn đang pending (nhưng nhiều đơn đã approved/rejected).
CREATE TABLE don_xin (id serial PRIMARY KEY, user_id int NOT NULL, meo_id int NOT NULL, tt text NOT NULL CHECK (tt IN ('pending','approved','rejected')));
CREATE UNIQUE INDEX ux_don_xin_pending ON don_xin (user_id, meo_id) WHERE tt = 'pending';
INSERT INTO don_xin (user_id, meo_id, tt) VALUES (1, 1, 'rejected'), (1, 1, 'pending');
-- LỖI MONG ĐỢI: pending thứ hai
INSERT INTO don_xin (user_id, meo_id, tt) VALUES (1, 1, 'pending');
-- Giải thích: Đây là ràng buộc nghiệp vụ chống trùng do race condition mà code không đảm bảo được.

-- Bài 4.2
-- Exclusion constraint: không cho đặt phòng trùng khoảng thời gian trong cùng một phòng (cần btree_gist).
CREATE TABLE dat_phong (id serial PRIMARY KEY, phong int NOT NULL, khoang tstzrange NOT NULL, EXCLUDE USING gist (phong WITH =, khoang WITH &&));
INSERT INTO dat_phong (phong, khoang) VALUES (1, '[2024-06-01 08:00+07,2024-06-01 10:00+07)');
-- LỖI MONG ĐỢI: giao nhau
INSERT INTO dat_phong (phong, khoang) VALUES (1, '[2024-06-01 09:00+07,2024-06-01 11:00+07)');
-- Hợp lệ: nối tiếp
INSERT INTO dat_phong (phong, khoang) VALUES (1, '[2024-06-01 10:00+07,2024-06-01 11:00+07)');

-- Bài 4.3
-- DEFERRABLE: tạo hai bảng tham chiếu vòng nhau và chèn trong một transaction nhờ DEFERRABLE INITIALLY DEFERRED.
CREATE TABLE a (id int PRIMARY KEY, b_id int);
CREATE TABLE b (id int PRIMARY KEY, a_id int REFERENCES a(id) DEFERRABLE INITIALLY DEFERRED);
ALTER TABLE a ADD CONSTRAINT a_b_fk FOREIGN KEY (b_id) REFERENCES b(id) DEFERRABLE INITIALLY DEFERRED;
BEGIN;
INSERT INTO a VALUES (1, 1);
INSERT INTO b VALUES (1, 1);
COMMIT;
-- Giải thích: Kiểm tra FK được hoãn tới COMMIT nên chèn vòng được.

-- Bài 4.4
-- Khóa ngoại trỏ tới UNIQUE (không phải PK): bảng quoc_gia(ma text UNIQUE) và thanh_pho(ma_qg text REFERENCES quoc_gia(ma)).
CREATE TABLE quoc_gia (id serial PRIMARY KEY, ma text NOT NULL UNIQUE);
CREATE TABLE thanh_pho (id serial PRIMARY KEY, ten text, ma_qg text REFERENCES quoc_gia(ma));
INSERT INTO quoc_gia (ma) VALUES ('VN');
INSERT INTO thanh_pho (ten, ma_qg) VALUES ('Ha Noi', 'VN');

-- Bài 4.5
-- Index cho khóa ngoại: PostgreSQL không tự tạo index cho cột FK. Tạo index cho meo(chu_id) và giải thích tại sao quan trọng khi DELETE chủ / JOIN.
CREATE INDEX idx_meo_chu_id ON meo (chu_id);
-- Giải thích: Không có index, xóa/sửa dòng cha phải quét toàn bảng con và JOIN theo FK chậm.

-- Bài 4.6
-- Soft delete + UNIQUE: email phải duy nhất chỉ giữa các tài khoản chưa bị xóa. Viết partial unique index.
CREATE TABLE tai_khoan (id serial PRIMARY KEY, email text NOT NULL, xoa_luc timestamptz);
CREATE UNIQUE INDEX ux_tai_khoan_email_song ON tai_khoan (lower(email)) WHERE xoa_luc IS NULL;
INSERT INTO tai_khoan (email) VALUES ('A@x.com');
-- LỖI MONG ĐỢI: trùng không phân biệt hoa thường
INSERT INTO tai_khoan (email) VALUES ('a@x.com');

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sau khi chèn (NULL, 'x') hai lần vào bảng có UNIQUE (a, b) có lỗi không? Thử và giải thích.
CREATE TABLE u2 (a int, b text, UNIQUE (a, b));
INSERT INTO u2 VALUES (NULL, 'x');
INSERT INTO u2 VALUES (NULL, 'x');
SELECT count(*) FROM u2;
-- Giải thích: Không lỗi: NULL khác NULL. PG15+ có UNIQUE NULLS NOT DISTINCT để đổi hành vi.

-- Bài 5.2
-- CHECK với NULL: CHECK (tuoi_thang >= 0) có chặn NULL không?
INSERT INTO meo (ten, tuoi_thang) VALUES ('Khong biet tuoi', NULL);
SELECT * FROM meo WHERE ten = 'Khong biet tuoi';
-- Giải thích: CHECK chỉ chặn khi biểu thức FALSE; NULL cho kết quả không biết nên CHECK vẫn qua. Cần NOT NULL nếu không muốn NULL.

-- Bài 5.3
-- Hai FK bảng con cùng trỏ vào cùng bảng cha với CASCADE: xóa cha xóa bao nhiêu dòng? Dự đoán rồi thử.
CREATE TABLE ch (id int PRIMARY KEY);
CREATE TABLE c1 (id int, ch_id int REFERENCES ch(id) ON DELETE CASCADE);
CREATE TABLE c2 (id int, ch_id int REFERENCES ch(id) ON DELETE CASCADE);
INSERT INTO ch VALUES (1);
INSERT INTO c1 VALUES (1,1),(2,1);
INSERT INTO c2 VALUES (1,1);
DELETE FROM ch WHERE id = 1;
SELECT (SELECT count(*) FROM c1) AS c1, (SELECT count(*) FROM c2) AS c2;

-- Bài 5.4
-- DROP TABLE cha khi con còn FK: dự đoán lỗi; cách xử lý đúng.
-- LỖI MONG ĐỢI: cannot drop table because other objects depend on it
DROP TABLE cha;
DROP TABLE con_restrict;
DROP TABLE con_noaction;
DROP TABLE cha;
-- Giải thích: Xóa bảng con trước hoặc dùng DROP ... CASCADE (cẩn thận).

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE TABLE x (id int PRIMARY KEY, id2 int PRIMARY KEY)
CREATE TABLE x (id int, id2 int, PRIMARY KEY (id, id2));
-- Giải thích: Một bảng chỉ có một PK; muốn nhiều cột dùng khóa ghép.

-- Bài 6.2
-- Sửa: CREATE TABLE y (id int PRIMARY KEY, z_id int REFERENCES z(id)) khi bảng z chưa tồn tại.
CREATE TABLE z (id int PRIMARY KEY);
CREATE TABLE y (id int PRIMARY KEY, z_id int REFERENCES z(id));
-- Giải thích: Bảng tham chiếu phải tồn tại trước (hoặc thêm FK sau bằng ALTER).

-- Bài 6.3
-- Sửa: ALTER TABLE meo ADD CONSTRAINT ck CHECK (tuoi_thang > 0) mà bảng có dòng tuoi_thang = 0.
ALTER TABLE meo ADD CONSTRAINT ck_tuoi_khong_am CHECK (tuoi_thang >= 0);
-- Giải thích: Điều kiện mới phải đúng với dữ liệu hiện có; sửa điều kiện hoặc sửa dữ liệu.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế đầy đủ schema "nhận nuôi" (users, cats, adoption_requests) với mọi constraint cần thiết: PK, FK, NOT NULL, UNIQUE email, CHECK status, partial unique chống trùng đơn pending, index FK. Viết migration hoàn chỉnh.
CREATE TABLE users (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, email text NOT NULL UNIQUE, ten text NOT NULL);
CREATE TABLE cats (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ten text NOT NULL, tuoi_thang int CHECK (tuoi_thang >= 0), tt text NOT NULL DEFAULT 'available' CHECK (tt IN ('available','adopted','sick')));
CREATE TABLE adoption_requests (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES users(id),
  cat_id bigint NOT NULL REFERENCES cats(id),
  tt text NOT NULL DEFAULT 'pending' CHECK (tt IN ('pending','approved','rejected')),
  tao_luc timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX ux_ar_pending ON adoption_requests (user_id, cat_id) WHERE tt = 'pending';
CREATE INDEX idx_ar_cat ON adoption_requests (cat_id);
CREATE INDEX idx_ar_user ON adoption_requests (user_id);
-- Giải thích: Có thể thêm UNIQUE một đơn approved cho mỗi mèo: CREATE UNIQUE INDEX ... (cat_id) WHERE tt = 'approved'.

-- Bài 7.2
-- Viết thêm constraint đảm bảo mỗi mèo chỉ có tối đa MỘT đơn approved, và kiểm chứng bằng hai INSERT.
CREATE UNIQUE INDEX ux_ar_approved ON adoption_requests (cat_id) WHERE tt = 'approved';
INSERT INTO users (email, ten) VALUES ('u1@x.com','U1'), ('u2@x.com','U2');
INSERT INTO cats (ten, tuoi_thang) VALUES ('Mimi', 10);
INSERT INTO adoption_requests (user_id, cat_id, tt) VALUES (1, 1, 'approved');
-- LỖI MONG ĐỢI: mèo đã có đơn approved
INSERT INTO adoption_requests (user_id, cat_id, tt) VALUES (2, 1, 'approved');

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Constraint và quan hệ: PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Migration/schema có constraint cần thiết.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • duplicate key value violates unique constraint "chu_email_key".
--   • null value in column "ten" violates not-null constraint.
--   • violates check constraint "meo_tuoi_thang_check".


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
