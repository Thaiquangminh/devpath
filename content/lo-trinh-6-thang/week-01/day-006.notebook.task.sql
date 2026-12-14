-- =====================================================================
-- PHẦN 0 — DỰNG MÔI TRƯỜNG (5 phút)
-- =====================================================================
DROP SCHEMA IF EXISTS lab6 CASCADE;
CREATE SCHEMA lab6;
SET search_path = lab6;          -- từ đây mọi bảng tạo trong schema lab6
-- (Nếu DBeaver mở tab mới, nhớ chạy lại dòng SET search_path = lab6; )

CREATE TABLE users (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email         TEXT        NOT NULL UNIQUE,
    display_name  VARCHAR(50) NOT NULL,
    phone         VARCHAR(20) UNIQUE,                  -- tùy chọn nhưng nếu có thì không được trùng
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE posts (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    author_id   BIGINT      NOT NULL REFERENCES users(id),
    caption     TEXT,
    status      VARCHAR(20) NOT NULL DEFAULT 'draft'
                CHECK (status IN ('draft', 'published', 'hidden')),
    like_count  INTEGER     NOT NULL DEFAULT 0 CHECK (like_count >= 0),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE post_likes (
    user_id     BIGINT      NOT NULL REFERENCES users(id),
    post_id     BIGINT      NOT NULL REFERENCES posts(id),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, post_id)
);

-- Dữ liệu hợp lệ ban đầu
INSERT INTO users (email, display_name, phone) VALUES
  ('an@mail.com',   'An',   '0901111111'),
  ('binh@mail.com', 'Bình', NULL);
INSERT INTO posts (author_id, caption, status) VALUES
  (1, 'Mướp ngủ', 'published'),
  (1, 'Mun nghịch nước', 'draft');
INSERT INTO post_likes (user_id, post_id) VALUES (2, 1);

SELECT * FROM users;
SELECT * FROM posts;
-- Câu hỏi: mỗi bảng dưới đây dùng constraint nào? (liệt kê ở \d lab6.posts hoặc tab
-- "Properties → Constraints" trong DBeaver). Ghi lại tên constraint Postgres tự đặt:
-- Trả lời: ...


-- =====================================================================
-- PHẦN 1 — NOT NULL VÀ DEFAULT (10 phút)
-- =====================================================================

-- 1.1  DỰ ĐOÁN: câu nào lỗi? Lỗi ở cột nào?     >>> SẼ LỖI?
INSERT INTO users (email) VALUES ('c@mail.com');

-- 1.2  DỰ ĐOÁN: status và like_count của bài mới sẽ là gì?
INSERT INTO posts (author_id, caption) VALUES (2, 'Bài không ghi status');
SELECT id, status, like_count FROM posts ORDER BY id DESC LIMIT 1;

-- 1.3  Chuỗi rỗng '' có bị NOT NULL chặn không?  DỰ ĐOÁN rồi chạy:
INSERT INTO users (email, display_name) VALUES ('', '');
-- Rút ra: NOT NULL chỉ chặn ...; muốn chặn chuỗi rỗng cần constraint nào?
-- Trả lời: ...
DELETE FROM users WHERE email = '';


-- =====================================================================
-- PHẦN 2 — PRIMARY KEY VÀ UNIQUE (20 phút)
-- =====================================================================

-- 2.1  DỰ ĐOÁN: lỗi gì? Tên constraint trong thông báo lỗi là gì?     >>> SẼ LỖI?
INSERT INTO users (email, display_name) VALUES ('an@mail.com', 'An 2');

-- 2.2  DỰ ĐOÁN: 'AN@mail.com' có bị coi là trùng 'an@mail.com' không?
INSERT INTO users (email, display_name) VALUES ('AN@mail.com', 'An viết hoa');
-- Rút ra: UNIQUE so sánh ...  → email nên được xử lý thế nào? (xem Bài C ở Phần 5)
DELETE FROM users WHERE email = 'AN@mail.com';

-- 2.3  DỰ ĐOÁN: UNIQUE + NULL. phone của Bình đang NULL. Chèn thêm 1 user phone NULL nữa
--      có lỗi không? Chèn 2 user cùng phone '0902222222' thì sao?
INSERT INTO users (email, display_name, phone) VALUES ('d@mail.com', 'Dung', NULL);
INSERT INTO users (email, display_name, phone) VALUES ('e@mail.com', 'Em', '0902222222');
INSERT INTO users (email, display_name, phone) VALUES ('g@mail.com', 'Giang', '0902222222');   -- >>> SẼ LỖI?
-- Rút ra: UNIQUE xem NULL là ...

-- 2.4  Khóa chính ghép: người dùng 2 thích bài 1 lần nữa.             >>> SẼ LỖI?
INSERT INTO post_likes (user_id, post_id) VALUES (2, 1);
-- Rút ra: khóa chính (user_id, post_id) bảo đảm điều gì về nghiệp vụ?

-- 2.5  GENERATED ALWAYS: tự gán id.                                   >>> SẼ LỖI?
INSERT INTO users (id, email, display_name) VALUES (999, 'z@mail.com', 'Z');

-- 2.6  KHOẢNG TRỐNG ID. Chạy cả 3 câu rồi so sánh id:
--      DỰ ĐOÁN: user tạo ở câu (c) có id liền sau user cuối cùng trước đó không?
SELECT max(id) AS id_lon_nhat_truoc FROM users;
INSERT INTO users (email, display_name) VALUES ('an@mail.com', 'trùng, sẽ lỗi');   -- (a) >>> SẼ LỖI?
INSERT INTO users (email, display_name) VALUES ('h@mail.com', 'Hà');                -- (c)
SELECT id, email FROM users ORDER BY id DESC LIMIT 3;
-- Rút ra: id bị "nhảy cóc" vì ...  → có nên dựa vào id liên tục để đếm số bản ghi không?


-- =====================================================================
-- PHẦN 3 — FOREIGN KEY (25 phút)
-- =====================================================================

-- 3.1  Bài viết của tác giả không tồn tại.                            >>> SẼ LỖI?
INSERT INTO posts (author_id, caption) VALUES (999, 'bài ma');

-- 3.2  Xóa user đang có bài viết.                                      >>> SẼ LỖI?
DELETE FROM users WHERE id = 1;

-- 3.3  NULL trong FK: cột author_id đang NOT NULL. Còn cột nullable thì sao?
--      Tạo bảng tạm để thử: FK nullable cho phép NULL (= "không có cha").
CREATE TABLE cats (
    id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(50) NOT NULL,
    owner_id  BIGINT REFERENCES users(id)          -- nullable: mèo chưa có chủ
);
INSERT INTO cats (name, owner_id) VALUES ('Mướp', 1), ('Mèo hoang', NULL);   -- DỰ ĐOÁN: lỗi không?
SELECT * FROM cats;

-- 3.4  ON DELETE. Mặc định (NO ACTION) là CHẶN xóa. Ba lựa chọn khác:
--        ON DELETE CASCADE   : xóa cha → xóa luôn con
--        ON DELETE SET NULL  : xóa cha → con.cột_fk = NULL (cột phải cho phép NULL)
--        ON DELETE RESTRICT  : như mặc định, nhưng kiểm tra ngay lập tức
--      Hãy thử SET NULL trên bảng cats:
ALTER TABLE cats DROP CONSTRAINT cats_owner_id_fkey;
ALTER TABLE cats ADD CONSTRAINT cats_owner_id_fkey
      FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE SET NULL;
-- DỰ ĐOÁN: xóa user 2 (Bình, không có bài viết) thì mèo của họ ra sao? Thử với user có
-- mèo: tạo user tạm rồi gán mèo, xóa user đó, xem owner_id.
INSERT INTO users (email, display_name) VALUES ('tam@mail.com', 'Tạm');
INSERT INTO cats (name, owner_id)
    VALUES ('Mèo của Tạm', (SELECT id FROM users WHERE email = 'tam@mail.com'));
DELETE FROM users WHERE email = 'tam@mail.com';
SELECT * FROM cats;
-- Rút ra: ...

-- 3.5  TODO (Bài A): bảng post_likes.post_id hiện KHÔNG có ON DELETE. Xóa bài viết đã có
--      like sẽ lỗi. Sửa để xóa bài viết thì xóa luôn like của nó (CASCADE).
--      Gợi ý: tên constraint cũ là post_likes_post_id_fkey. Phải DROP rồi ADD.
-- TODO

-- Kiểm chứng Bài A: xóa bài 1 (đang có 1 like của Bình) phải thành công, và like biến mất.
-- TODO

-- 3.6  Câu hỏi thiết kế: khi xóa user, bài viết của họ nên CASCADE, SET NULL hay chặn?
--      Còn khi xóa user thì lượt like của họ? Chọn và giải thích 1 câu cho mỗi trường hợp.
-- Trả lời: ...


-- =====================================================================
-- PHẦN 4 — CHECK (15 phút)
-- =====================================================================

-- 4.1  DỰ ĐOÁN lỗi gì? Tên constraint là gì?   (cả ba câu)          >>> SẼ LỖI?
INSERT INTO posts (author_id, caption, status) VALUES (1, 'x', 'publised');   -- gõ sai
INSERT INTO posts (author_id, caption, like_count) VALUES (1, 'x', -5);
UPDATE posts SET like_count = like_count - 100 WHERE id = 1;
-- Rút ra: CHECK áp dụng cả với INSERT lẫn ...

-- 4.2  CHECK và NULL. Thêm cột rồi thử:
ALTER TABLE posts ADD COLUMN rating INTEGER CHECK (rating BETWEEN 1 AND 5);
-- DỰ ĐOÁN: UPDATE posts SET rating = NULL ... có lỗi không? Vì sao?
UPDATE posts SET rating = NULL WHERE id = 1;
UPDATE posts SET rating = 9    WHERE id = 1;       -- >>> SẼ LỖI?
-- Rút ra: CHECK chỉ chặn khi điều kiện là ... ; NULL cho kết quả ... nên được chấp nhận.
--         Muốn cấm NULL thì cần thêm ...

-- 4.3  TODO (Bài B): thêm cột published_at TIMESTAMPTZ vào posts và một CHECK bảo đảm:
--      bài có status = 'published' thì BẮT BUỘC có published_at (không NULL).
--      Bài draft thì published_at được phép NULL.
--      Gợi ý: dùng logic "A ⇒ B" viết thành  NOT A OR B  →  status <> 'published' OR ...
--      CHÚ Ý: bảng posts đang có sẵn bài 'published'. Cột mới thêm sẽ NULL ở các dòng cũ.
--      Nếu thêm CHECK ngay thì sao? DỰ ĐOÁN, thử, rồi tự tìm cách xử lý.
-- TODO

-- Kiểm chứng Bài B: viết 2 câu INSERT — một hợp lệ, một vi phạm.
-- TODO


-- =====================================================================
-- PHẦN 5 — BA BÀI THỰC HÀNH CONSTRAINT NÂNG CAO (20 phút)
-- =====================================================================

-- Bài C: email không phân biệt hoa thường. Hiện 'AN@mail.com' và 'an@mail.com' là 2 email.
--        Thêm ràng buộc để không thể có 2 email chỉ khác hoa/thường.
--        Gợi ý: UNIQUE INDEX trên biểu thức lower(email).
-- TODO
-- Kiểm chứng: INSERT 'AN@mail.com' phải lỗi.
-- TODO

-- Bài D: chặn chuỗi rỗng / toàn khoảng trắng ở display_name.
--        Gợi ý: CHECK (length(trim(display_name)) > 0)
-- TODO
-- Kiểm chứng: INSERT display_name = '   ' phải lỗi.
-- TODO

-- Bài E: thêm constraint vào dữ liệu ĐÃ CÓ. Thử thêm CHECK (like_count < 5) vào posts khi
--        có bài like_count = 10. DỰ ĐOÁN: ALTER có thành công không?
UPDATE posts SET like_count = 10 WHERE id = 1;
ALTER TABLE posts ADD CONSTRAINT posts_like_count_lt5 CHECK (like_count < 5);    -- >>> SẼ LỖI?
-- Cách xử lý: (1) sửa dữ liệu cũ trước, hoặc (2) ADD CONSTRAINT ... NOT VALID (chỉ kiểm
-- dữ liệu mới) rồi VALIDATE CONSTRAINT sau. Thử cách (2):
ALTER TABLE posts ADD CONSTRAINT posts_like_count_lt5 CHECK (like_count < 5) NOT VALID;
-- Rút ra: NOT VALID dùng khi nào? (gợi ý: bảng rất lớn, đang chạy production)
ALTER TABLE posts DROP CONSTRAINT posts_like_count_lt5;
UPDATE posts SET like_count = 0 WHERE id = 1;


-- =====================================================================
-- PHẦN 6 — ĐẦU RA NGÀY 006: MIGRATION CHO CATHUB (40 phút)
--
-- Lấy schema bạn đề xuất ở Ngày 005 (users, cats, posts, post_images, post_likes)
-- và viết thành MIGRATION HOÀN CHỈNH, có đủ constraint cần thiết.
--
-- Yêu cầu:
--   a) Mỗi bảng có PRIMARY KEY. post_likes dùng khóa chính ghép.
--   b) FOREIGN KEY cho mọi quan hệ, KÈM ON DELETE có chủ ý (ghi lý do ở comment).
--   c) NOT NULL cho mọi cột bắt buộc; DEFAULT hợp lý.
--   d) UNIQUE: email (không phân biệt hoa thường); (post_id, position) của post_images.
--   e) CHECK: status bài viết, like_count >= 0, weight_kg > 0, birth_date không ở tương lai,
--      published_at bắt buộc khi published.
--   f) Đặt TÊN rõ ràng cho constraint (CONSTRAINT ten_constraint ...) thay vì để Postgres
--      tự sinh → thông báo lỗi dễ hiểu hơn.
--   g) File migration chạy được từ đầu đến cuối trên DB trống VÀ có đoạn DOWN (DROP) để hoàn tác.
--
-- Kèm "bộ kiểm thử" gồm 6 INSERT HỢP LỆ + 6 INSERT KHÔNG HỢP LỆ (mỗi câu vi phạm 1 constraint
-- khác nhau, ghi chú tên constraint dự kiến báo lỗi).
-- =====================================================================

-- ====== UP ======
-- TODO


-- ====== KIỂM THỬ: hợp lệ ======
-- TODO

-- ====== KIỂM THỬ: không hợp lệ (mỗi câu phải lỗi) ======
-- TODO

-- ====== DOWN ======
-- TODO
