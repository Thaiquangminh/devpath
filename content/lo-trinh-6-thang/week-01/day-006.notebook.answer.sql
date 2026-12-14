-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 006 + 007 — POSTGRESQL
-- File chạy tuần tự được từ đầu đến cuối (các câu cố ý lỗi sẽ báo lỗi — đó là đáp án).
-- Đã kiểm tra trên PostgreSQL 16. Thông báo lỗi trên máy bạn có thể khác chút xíu
-- tùy phiên bản và ngôn ngữ, nhưng TÊN CONSTRAINT và LOẠI LỖI sẽ giống.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — DỰNG MÔI TRƯỜNG
-- =====================================================================
DROP SCHEMA IF EXISTS lab6 CASCADE;
CREATE SCHEMA lab6;
SET search_path = lab6;

CREATE TABLE users (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email         TEXT        NOT NULL UNIQUE,
    display_name  VARCHAR(50) NOT NULL,
    phone         VARCHAR(20) UNIQUE,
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
INSERT INTO users (email, display_name, phone) VALUES
  ('an@mail.com', 'An', '0901111111'), ('binh@mail.com', 'Bình', NULL);
INSERT INTO posts (author_id, caption, status) VALUES
  (1, 'Mướp ngủ', 'published'), (1, 'Mun nghịch nước', 'draft');
INSERT INTO post_likes (user_id, post_id) VALUES (2, 1);

-- Tên constraint Postgres tự đặt:  <bảng>_<cột>_<loại>
--   users      : users_pkey (PK), users_email_key (UNIQUE), users_phone_key (UNIQUE)
--   posts      : posts_pkey, posts_author_id_fkey (FK), posts_status_check (CHECK),
--                posts_like_count_check (CHECK)
--   post_likes : post_likes_pkey (PK ghép), post_likes_user_id_fkey, post_likes_post_id_fkey
-- NOT NULL không có tên (nằm trong định nghĩa cột).
-- Mẹo: nên tự đặt tên (CONSTRAINT ten ...) để thông báo lỗi dễ đọc — xem Phần 6.


-- =====================================================================
-- PHẦN 1 — NOT NULL VÀ DEFAULT
-- =====================================================================
-- 1.1  LỖI: null value in column "display_name" of relation "users" violates not-null constraint
--      (cột email có giá trị nhưng display_name thì thiếu, không có DEFAULT → NULL → bị chặn)
INSERT INTO users (email) VALUES ('c@mail.com');

-- 1.2  status = 'draft', like_count = 0 (DEFAULT được dùng khi không ghi cột đó)
INSERT INTO posts (author_id, caption) VALUES (2, 'Bài không ghi status');
SELECT id, status, like_count FROM posts ORDER BY id DESC LIMIT 1;

-- 1.3  KHÔNG lỗi: '' là một chuỗi rỗng, KHÔNG phải NULL.
INSERT INTO users (email, display_name) VALUES ('', '');
-- Rút ra: NOT NULL chỉ chặn NULL. Muốn chặn chuỗi rỗng/toàn khoảng trắng cần CHECK
-- (ví dụ CHECK (length(trim(display_name)) > 0) — xem Bài D).
DELETE FROM users WHERE email = '';


-- =====================================================================
-- PHẦN 2 — PRIMARY KEY VÀ UNIQUE
-- =====================================================================
-- 2.1  LỖI: duplicate key value violates unique constraint "users_email_key"
--           Key (email)=(an@mail.com) already exists.
INSERT INTO users (email, display_name) VALUES ('an@mail.com', 'An 2');

-- 2.2  KHÔNG lỗi: UNIQUE so sánh CHÍNH XÁC từng ký tự, phân biệt hoa/thường
--      → 'AN@mail.com' và 'an@mail.com' là hai email khác nhau. Hậu quả: một người đăng ký
--      hai lần. Cách xử lý: chuẩn hóa chữ thường khi lưu, hoặc UNIQUE INDEX trên lower(email)
--      (Bài C).
INSERT INTO users (email, display_name) VALUES ('AN@mail.com', 'An viết hoa');
DELETE FROM users WHERE email = 'AN@mail.com';

-- 2.3  Thêm user phone NULL thứ hai: KHÔNG lỗi.
--      Hai user cùng phone '0902222222': LỖI duplicate key ... "users_phone_key".
--      Rút ra: UNIQUE xem mỗi NULL là một giá trị "chưa biết" khác nhau → cho phép NHIỀU NULL.
--      (PostgreSQL 15+ có UNIQUE NULLS NOT DISTINCT nếu muốn chỉ cho 1 NULL.)
INSERT INTO users (email, display_name, phone) VALUES ('d@mail.com', 'Dung', NULL);
INSERT INTO users (email, display_name, phone) VALUES ('e@mail.com', 'Em', '0902222222');
INSERT INTO users (email, display_name, phone) VALUES ('g@mail.com', 'Giang', '0902222222');

-- 2.4  LỖI: duplicate key value violates unique constraint "post_likes_pkey"
--      Khóa chính ghép (user_id, post_id) bảo đảm: mỗi người thích một bài TỐI ĐA MỘT LẦN
--      (nhưng một người vẫn thích được nhiều bài, một bài vẫn có nhiều người thích).
INSERT INTO post_likes (user_id, post_id) VALUES (2, 1);

-- 2.5  LỖI: cannot insert a non-DEFAULT value into column "id"
--           (GENERATED ALWAYS không cho tự gán). Muốn cho phép: GENERATED BY DEFAULT,
--           hoặc chèn kèm OVERRIDING SYSTEM VALUE (dùng khi nạp dữ liệu cũ).
INSERT INTO users (id, email, display_name) VALUES (999, 'z@mail.com', 'Z');

-- 2.6  KHOẢNG TRỐNG ID: user 'Hà' KHÔNG có id liền sau id lớn nhất trước đó (nhảy ít nhất 1
--      số). Câu (a) bị lỗi trùng email nhưng sequence ĐÃ cấp phát một số rồi và không hoàn lại.
--      Sequence không nằm trong transaction → ROLLBACK/lỗi cũng không trả số.
--      Kết luận: id chỉ là định danh duy nhất, KHÔNG phải số thứ tự → không dùng max(id) hay
--      id để đếm số bản ghi; dùng COUNT(*).
SELECT max(id) AS id_lon_nhat_truoc FROM users;
INSERT INTO users (email, display_name) VALUES ('an@mail.com', 'trùng, sẽ lỗi');
INSERT INTO users (email, display_name) VALUES ('h@mail.com', 'Hà');
SELECT id, email FROM users ORDER BY id DESC LIMIT 3;


-- =====================================================================
-- PHẦN 3 — FOREIGN KEY
-- =====================================================================
-- 3.1  LỖI: insert or update on table "posts" violates foreign key constraint "posts_author_id_fkey"
--           Key (author_id)=(999) is not present in table "users".
INSERT INTO posts (author_id, caption) VALUES (999, 'bài ma');

-- 3.2  LỖI: update or delete on table "users" violates foreign key constraint
--           "posts_author_id_fkey" on table "posts"
--           Key (id)=(1) is still referenced from table "posts".
DELETE FROM users WHERE id = 1;

-- 3.3  KHÔNG lỗi: FK nullable chấp nhận NULL (nghĩa là "không có cha").
--      NOT NULL trên cột FK mới bắt buộc phải có cha.
CREATE TABLE cats (
    id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(50) NOT NULL,
    owner_id  BIGINT REFERENCES users(id)
);
INSERT INTO cats (name, owner_id) VALUES ('Mướp', 1), ('Mèo hoang', NULL);
SELECT * FROM cats;

-- 3.4  Với ON DELETE SET NULL: xóa user 'Tạm' → owner_id của 'Mèo của Tạm' thành NULL
--      (mèo vẫn còn, chỉ mất chủ).
ALTER TABLE cats DROP CONSTRAINT cats_owner_id_fkey;
ALTER TABLE cats ADD CONSTRAINT cats_owner_id_fkey
      FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE SET NULL;
INSERT INTO users (email, display_name) VALUES ('tam@mail.com', 'Tạm');
INSERT INTO cats (name, owner_id)
    VALUES ('Mèo của Tạm', (SELECT id FROM users WHERE email = 'tam@mail.com'));
DELETE FROM users WHERE email = 'tam@mail.com';
SELECT * FROM cats;

-- 3.5  BÀI A — đáp án
--      Trước khi sửa: xóa bài 1 (có like của Bình) sẽ LỖI vì post_likes tham chiếu tới nó.
ALTER TABLE post_likes DROP CONSTRAINT post_likes_post_id_fkey;
ALTER TABLE post_likes ADD CONSTRAINT post_likes_post_id_fkey
      FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE;

-- Kiểm chứng: xóa bài 1 thành công và like biến mất.
SELECT count(*) AS like_truoc FROM post_likes WHERE post_id = 1;     -- 1
DELETE FROM posts WHERE id = 1;
SELECT count(*) AS like_sau   FROM post_likes WHERE post_id = 1;     -- 0
-- (khôi phục bài 1 cho các phần sau)
INSERT INTO posts (author_id, caption, status) VALUES (1, 'Mướp ngủ (khôi phục)', 'published');

-- 3.6  Gợi ý trả lời (đây là QUYẾT ĐỊNH NGHIỆP VỤ, không có đáp án duy nhất):
--      • Xóa user → bài viết: thường CASCADE nếu là "xóa tài khoản vĩnh viễn" (GDPR); nhưng
--        hệ thống thật hay dùng SOFT DELETE (cột deleted_at) nên ít khi xóa thật.
--      • Xóa user → like của họ: CASCADE (like của người không còn tồn tại vô nghĩa).
--      • Xóa bài viết → like: CASCADE (như Bài A).
--      • Xóa user → mèo: tùy; nếu mèo còn chủ khác hoặc còn dùng thì SET NULL / RESTRICT.
--      Nguyên tắc: CASCADE cho dữ liệu "thuộc về" cha; RESTRICT cho dữ liệu có giá trị
--      độc lập (đơn hàng, hóa đơn — không bao giờ nên tự xóa theo).


-- =====================================================================
-- PHẦN 4 — CHECK
-- =====================================================================
-- 4.1  (1) LỖI: new row for relation "posts" violates check constraint "posts_status_check"
--      (2) LỖI: ... violates check constraint "posts_like_count_check"
--      (3) LỖI: tương tự — UPDATE cũng bị kiểm tra, không chỉ INSERT.
INSERT INTO posts (author_id, caption, status) VALUES (1, 'x', 'publised');
INSERT INTO posts (author_id, caption, like_count) VALUES (1, 'x', -5);
UPDATE posts SET like_count = like_count - 100 WHERE id = (SELECT max(id) FROM posts);

-- 4.2  UPDATE ... rating = NULL: KHÔNG lỗi. rating = 9: LỖI (posts_rating_check).
--      CHECK chỉ chặn khi điều kiện cho ra FALSE. NULL BETWEEN 1 AND 5 cho ra NULL
--      (không phải FALSE) nên được chấp nhận. Muốn cấm NULL: thêm NOT NULL.
ALTER TABLE posts ADD COLUMN rating INTEGER CHECK (rating BETWEEN 1 AND 5);
UPDATE posts SET rating = NULL WHERE id = (SELECT max(id) FROM posts);
UPDATE posts SET rating = 9    WHERE id = (SELECT max(id) FROM posts);

-- 4.3  BÀI B — đáp án
ALTER TABLE posts ADD COLUMN published_at TIMESTAMPTZ;
-- BẪY: bảng đã có sẵn bài 'published' mà published_at vừa thêm đang NULL. Thêm CHECK ngay sẽ
-- LỖI "check constraint ... is violated by some row" vì dữ liệu cũ vi phạm.
-- Phải vá dữ liệu cũ TRƯỚC (ở đây lấy tạm ngày tạo bài), rồi mới thêm constraint:
UPDATE posts SET published_at = created_at WHERE status = 'published' AND published_at IS NULL;
ALTER TABLE posts ADD CONSTRAINT ck_posts_published_has_date
      CHECK (status <> 'published' OR published_at IS NOT NULL);
-- Kiểm chứng:
INSERT INTO posts (author_id, caption, status, published_at)
       VALUES (1, 'hợp lệ: có ngày đăng', 'published', now());                 -- OK
INSERT INTO posts (author_id, caption, status)
       VALUES (1, 'vi phạm: published mà không có ngày', 'published');          -- LỖI ck_posts_published_has_date
INSERT INTO posts (author_id, caption, status)
       VALUES (1, 'hợp lệ: draft không cần ngày', 'draft');                     -- OK


-- =====================================================================
-- PHẦN 5 — BA BÀI NÂNG CAO
-- =====================================================================
-- Bài C: email không phân biệt hoa thường
CREATE UNIQUE INDEX uq_users_email_lower ON users (lower(email));
INSERT INTO users (email, display_name) VALUES ('AN@mail.com', 'viết hoa');
--   → LỖI: duplicate key value violates unique constraint "uq_users_email_lower"
-- Ghi chú: UNIQUE INDEX trên biểu thức không phải "constraint" theo nghĩa chặt, nhưng có tác
-- dụng y hệt và nhanh khi tìm WHERE lower(email) = lower($1). Phương án khác: kiểu CITEXT
-- (extension) hoặc luôn lower() ở tầng ứng dụng trước khi lưu.

-- Bài D: chặn tên rỗng / toàn khoảng trắng
ALTER TABLE users ADD CONSTRAINT ck_users_display_name_not_blank
      CHECK (length(trim(display_name)) > 0);
INSERT INTO users (email, display_name) VALUES ('khoangtrang@mail.com', '   ');
--   → LỖI: violates check constraint "ck_users_display_name_not_blank"

-- Bài E: thêm constraint lên dữ liệu đã có
UPDATE posts SET like_count = 10 WHERE id = (SELECT max(id) FROM posts);
ALTER TABLE posts ADD CONSTRAINT posts_like_count_lt5 CHECK (like_count < 5);
--   → LỖI: check constraint "posts_like_count_lt5" of relation "posts" is violated by some row
ALTER TABLE posts ADD CONSTRAINT posts_like_count_lt5 CHECK (like_count < 5) NOT VALID;
--   → THÀNH CÔNG. NOT VALID: chỉ kiểm dữ liệu MỚI/được sửa, bỏ qua dữ liệu cũ. Dùng khi bảng
--     rất lớn đang chạy production: thêm constraint ngay, sửa dữ liệu cũ dần, rồi
--     ALTER TABLE ... VALIDATE CONSTRAINT ... (kiểm tra mà không khóa ghi cả bảng lâu).
ALTER TABLE posts DROP CONSTRAINT posts_like_count_lt5;
UPDATE posts SET like_count = 0 WHERE like_count = 10;


-- =====================================================================
-- PHẦN 6 — MIGRATION CATHUB (mẫu)
-- =====================================================================
DROP SCHEMA IF EXISTS cathub CASCADE;

-- ====== UP ======
CREATE SCHEMA cathub;
SET search_path = cathub;

CREATE TABLE users (
    id                    BIGINT GENERATED ALWAYS AS IDENTITY,
    email                 TEXT        NOT NULL,
    display_name          VARCHAR(50) NOT NULL,
    bio                   TEXT,
    email_verified        BOOLEAN     NOT NULL DEFAULT false,
    notification_settings JSONB       NOT NULL DEFAULT '{}',
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT ck_users_display_name_not_blank CHECK (length(trim(display_name)) > 0),
    CONSTRAINT ck_users_email_has_at CHECK (position('@' IN email) > 1)
);
CREATE UNIQUE INDEX uq_users_email_lower ON users (lower(email));

CREATE TABLE cats (
    id          BIGINT GENERATED ALWAYS AS IDENTITY,
    owner_id    BIGINT       NOT NULL,
    name        VARCHAR(50)  NOT NULL,
    breed       VARCHAR(50),
    birth_date  DATE,
    weight_kg   NUMERIC(4,2),
    attributes  JSONB        NOT NULL DEFAULT '{}',
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT pk_cats PRIMARY KEY (id),
    -- Xóa tài khoản → xóa mèo của họ (mèo thuộc về chủ).
    CONSTRAINT fk_cats_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT ck_cats_weight_positive CHECK (weight_kg > 0),
    -- Cảnh báo: CHECK dùng CURRENT_DATE là "không bất biến" — khi khôi phục (restore) dữ liệu
    -- cũ vẫn bị kiểm lại theo ngày hiện tại; dữ liệu hợp lệ lúc nhập vẫn qua vì ngày chỉ tăng.
    -- Cách chuẩn hơn là trigger. Chấp nhận được cho bài tập.
    CONSTRAINT ck_cats_birth_not_future CHECK (birth_date <= CURRENT_DATE)
);

CREATE TABLE posts (
    id            BIGINT GENERATED ALWAYS AS IDENTITY,
    author_id     BIGINT       NOT NULL,
    cat_id        BIGINT,
    caption       TEXT,
    status        VARCHAR(20)  NOT NULL DEFAULT 'draft',
    like_count    INTEGER      NOT NULL DEFAULT 0,
    published_at  TIMESTAMPTZ,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT pk_posts PRIMARY KEY (id),
    CONSTRAINT fk_posts_author FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE,
    -- Mèo bị xóa → bài viết vẫn giữ, chỉ mất liên kết tới mèo.
    CONSTRAINT fk_posts_cat FOREIGN KEY (cat_id) REFERENCES cats(id) ON DELETE SET NULL,
    CONSTRAINT ck_posts_status CHECK (status IN ('draft', 'published', 'hidden')),
    CONSTRAINT ck_posts_like_count_nonneg CHECK (like_count >= 0),
    CONSTRAINT ck_posts_published_has_date CHECK (status <> 'published' OR published_at IS NOT NULL)
);

CREATE TABLE post_images (
    id         BIGINT GENERATED ALWAYS AS IDENTITY,
    post_id    BIGINT      NOT NULL,
    s3_key     TEXT        NOT NULL,
    position   SMALLINT    NOT NULL,
    width_px   INTEGER,
    height_px  INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT pk_post_images PRIMARY KEY (id),
    CONSTRAINT fk_post_images_post FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    CONSTRAINT uq_post_images_post_position UNIQUE (post_id, position),
    CONSTRAINT ck_post_images_position CHECK (position >= 1),
    CONSTRAINT ck_post_images_size CHECK (width_px > 0 AND height_px > 0)
);

CREATE TABLE post_likes (
    user_id     BIGINT      NOT NULL,
    post_id     BIGINT      NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT pk_post_likes PRIMARY KEY (user_id, post_id),
    CONSTRAINT fk_post_likes_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_post_likes_post FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
);

-- Chỉ mục cho cột FK (Postgres KHÔNG tự tạo index cho cột FK; học kỹ ở Tuần 2):
CREATE INDEX ix_cats_owner        ON cats(owner_id);
CREATE INDEX ix_posts_author      ON posts(author_id);
CREATE INDEX ix_posts_cat         ON posts(cat_id);
CREATE INDEX ix_post_likes_post   ON post_likes(post_id);

-- ====== KIỂM THỬ: 6 hợp lệ ======
INSERT INTO users (email, display_name) VALUES ('an@mail.com', 'An'), ('binh@mail.com', 'Bình');   -- (1)
INSERT INTO cats (owner_id, name, breed, birth_date, weight_kg)
       VALUES (1, 'Mướp', 'Anh lông ngắn', '2023-03-10', 4.20);                                    -- (2)
INSERT INTO cats (owner_id, name) VALUES (2, 'Mèo chưa rõ thông tin');                               -- (3) các cột tùy chọn để NULL
INSERT INTO posts (author_id, cat_id, caption, status, published_at)
       VALUES (1, 1, 'Mướp ngủ', 'published', now());                                              -- (4)
INSERT INTO post_images (post_id, s3_key, position, width_px, height_px)
       VALUES (1, 'cats/1/a.jpg', 1, 1080, 720), (1, 'cats/1/b.jpg', 2, 1080, 720);                -- (5)
INSERT INTO post_likes (user_id, post_id) VALUES (2, 1);                                           -- (6)

-- ====== KIỂM THỬ: 6 không hợp lệ (mỗi câu phải LỖI) ======
-- (1) uq_users_email_lower         — email trùng, khác hoa thường
INSERT INTO users (email, display_name) VALUES ('AN@mail.com', 'An 2');
-- (2) ck_users_email_has_at        — email thiếu '@'
INSERT INTO users (email, display_name) VALUES ('khong-co-a-cong', 'X');
-- (3) ck_cats_weight_positive      — cân nặng bằng 0
INSERT INTO cats (owner_id, name, weight_kg) VALUES (1, 'Nhẹ quá', 0);
-- (4) ck_posts_published_has_date  — published mà thiếu published_at
INSERT INTO posts (author_id, caption, status) VALUES (1, 'x', 'published');
-- (5) uq_post_images_post_position — trùng vị trí ảnh trong cùng bài
INSERT INTO post_images (post_id, s3_key, position) VALUES (1, 'cats/1/c.jpg', 1);
-- (6) fk_posts_author              — tác giả không tồn tại
INSERT INTO posts (author_id, caption) VALUES (999, 'bài ma');
-- Thêm các ca bổ sung:
--   ck_cats_birth_not_future : birth_date năm 2999
--   pk_post_likes            : like hai lần
INSERT INTO cats (owner_id, name, birth_date) VALUES (1, 'Mèo tương lai', '2999-01-01');
INSERT INTO post_likes (user_id, post_id) VALUES (2, 1);

-- Kiểm chứng ON DELETE: xóa user 1 → mèo, bài viết, ảnh, like của họ đều biến mất
SELECT (SELECT count(*) FROM cats) AS cats, (SELECT count(*) FROM posts) AS posts,
       (SELECT count(*) FROM post_images) AS images, (SELECT count(*) FROM post_likes) AS likes;
DELETE FROM users WHERE id = 1;
SELECT (SELECT count(*) FROM cats) AS cats, (SELECT count(*) FROM posts) AS posts,
       (SELECT count(*) FROM post_images) AS images, (SELECT count(*) FROM post_likes) AS likes;

-- ====== DOWN ======
DROP TABLE IF EXISTS post_likes, post_images, posts, cats, users;
DROP SCHEMA IF EXISTS cathub CASCADE;
