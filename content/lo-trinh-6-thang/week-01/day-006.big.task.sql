-- =====================================================================
-- LAB NGÀY 006 — CONSTRAINT VÀ QUAN HỆ: PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Migration/schema có constraint cần thiết.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- LỖI MONG ĐỢI: chèn chủ không có tên.
-- TODO


-- Bài 2.3
-- LỖI MONG ĐỢI: chèn mèo có tuoi_thang = -3.
-- TODO


-- Bài 2.4
-- LỖI MONG ĐỢI: chèn mèo thuộc chu_id = 99 (không tồn tại).
-- TODO


-- Bài 2.5
-- LỖI MONG ĐỢI: xóa chủ An (id = 1) khi Mimi còn tham chiếu.
-- TODO


-- Bài 2.6
-- Chèn hợp lệ hai chủ có email NULL. Có vi phạm UNIQUE không?
-- TODO


-- Bài 2.7
-- Xem các constraint đã tạo của bảng meo qua pg_constraint hoặc information_schema.table_constraints.
-- TODO


-- Bài 2.8
-- Thử cập nhật gây vi phạm: UPDATE meo SET chu_id = 99.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Đặt tên constraint tường minh khi tạo bảng don (id, meo_id FK, so_tien numeric CHECK > 0). Tên: fk_don_meo, ck_don_so_tien_duong.
-- TODO


-- Bài 3.2
-- Tạo lại FK với ON DELETE CASCADE giữa don và meo. Xóa một mèo và quan sát don.
-- TODO


-- Bài 3.3
-- Dùng ON DELETE SET NULL: sửa FK meo.chu_id để khi xóa chủ thì meo.chu_id = NULL. Kiểm chứng.
-- TODO


-- Bài 3.4
-- ON DELETE RESTRICT khác NO ACTION chỗ nào? Tạo hai bảng thử và nêu khác biệt khi dùng DEFERRABLE.
-- TODO


-- Bài 3.5
-- Khóa chính ghép: bảng meo_the (meo_id, the text) PRIMARY KEY (meo_id, the). Chèn cùng cặp hai lần (lỗi), và cùng meo với the khác (ổn).
-- TODO


-- Bài 3.6
-- UNIQUE nhiều cột: bảng danh_gia(user_id, meo_id, so_sao) với UNIQUE (user_id, meo_id) và CHECK 1..5. Thử chèn hai đánh giá cùng cặp.
-- TODO


-- Bài 3.7
-- CHECK nhiều cột: bảng khuyen_mai(tu_ngay, den_ngay, giam_pct) với den_ngay >= tu_ngay và giam_pct trong (0, 100].
-- TODO


-- Bài 3.8
-- DEFAULT và GENERATED: cột tong = so_luong * don_gia GENERATED ALWAYS AS (...) STORED. Chèn và đọc.
-- TODO


-- Bài 3.9
-- Thêm constraint vào bảng đã có dữ liệu: ADD CONSTRAINT ... CHECK (...) NOT VALID rồi VALIDATE CONSTRAINT. Mô tả lợi ích.
-- TODO


-- Bài 3.10
-- Thêm NOT NULL cho cột đã có NULL: dự đoán lỗi, rồi xử lý dữ liệu và thêm lại.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Partial unique index: mỗi (user, mèo) chỉ được có MỘT đơn đang pending (nhưng nhiều đơn đã approved/rejected).
-- TODO


-- Bài 4.2
-- Exclusion constraint: không cho đặt phòng trùng khoảng thời gian trong cùng một phòng (cần btree_gist).
-- TODO


-- Bài 4.3
-- DEFERRABLE: tạo hai bảng tham chiếu vòng nhau và chèn trong một transaction nhờ DEFERRABLE INITIALLY DEFERRED.
-- TODO


-- Bài 4.4
-- Khóa ngoại trỏ tới UNIQUE (không phải PK): bảng quoc_gia(ma text UNIQUE) và thanh_pho(ma_qg text REFERENCES quoc_gia(ma)).
-- TODO


-- Bài 4.5
-- Index cho khóa ngoại: PostgreSQL không tự tạo index cho cột FK. Tạo index cho meo(chu_id) và giải thích tại sao quan trọng khi DELETE chủ / JOIN.
-- TODO


-- Bài 4.6
-- Soft delete + UNIQUE: email phải duy nhất chỉ giữa các tài khoản chưa bị xóa. Viết partial unique index.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sau khi chèn (NULL, 'x') hai lần vào bảng có UNIQUE (a, b) có lỗi không? Thử và giải thích.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- CHECK với NULL: CHECK (tuoi_thang >= 0) có chặn NULL không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Hai FK bảng con cùng trỏ vào cùng bảng cha với CASCADE: xóa cha xóa bao nhiêu dòng? Dự đoán rồi thử.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.4
-- DROP TABLE cha khi con còn FK: dự đoán lỗi; cách xử lý đúng.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE TABLE x (id int PRIMARY KEY, id2 int PRIMARY KEY)
-- TODO


-- Bài 6.2
-- Sửa: CREATE TABLE y (id int PRIMARY KEY, z_id int REFERENCES z(id)) khi bảng z chưa tồn tại.
-- TODO


-- Bài 6.3
-- Sửa: ALTER TABLE meo ADD CONSTRAINT ck CHECK (tuoi_thang > 0) mà bảng có dòng tuoi_thang = 0.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế đầy đủ schema "nhận nuôi" (users, cats, adoption_requests) với mọi constraint cần thiết: PK, FK, NOT NULL, UNIQUE email, CHECK status, partial unique chống trùng đơn pending, index FK. Viết migration hoàn chỉnh.
-- TODO


-- Bài 7.2
-- Viết thêm constraint đảm bảo mỗi mèo chỉ có tối đa MỘT đơn approved, và kiểm chứng bằng hai INSERT.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
