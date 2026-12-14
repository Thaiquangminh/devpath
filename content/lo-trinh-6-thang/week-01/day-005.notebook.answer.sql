-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 005 — THIẾT KẾ BẢNG VÀ KIỂU DỮ LIỆU
-- Phần 1: kết quả dự kiến khi chạy trên DuckDB.
-- Phần 4: schema theo cú pháp PostgreSQL (dành cho CatHub).
-- =====================================================================


-- =====================================================================
-- PHẦN 1 — THÍ NGHIỆM
-- =====================================================================

-- TN1. DOUBLE vs DECIMAL ------------------------------------------------
-- tong_double       = 0.30000000000000004
-- double_bang_0_3   = false
-- tong_decimal      = 0.30
-- decimal_bang_0_3  = true
-- Rút ra: DOUBLE lưu số ở hệ nhị phân nên 0.1, 0.2 chỉ là GẦN ĐÚNG → cộng dồn ra sai số
-- và phép so sánh "=" không tin được. DECIMAL lưu chính xác từng chữ số thập phân.
-- → Tiền, số lượng, tỉ lệ cần chính xác: DECIMAL/NUMERIC.
-- → Đo đạc khoa học, tọa độ, điểm số ML (chấp nhận sai số nhỏ): DOUBLE.

-- 999.99::DECIMAL(5,2)  → 999.99  (lớn nhất có thể)
-- 12.345::DECIMAL(5,2)  → 12.35   (bị làm tròn về 2 chữ số thập phân, không báo lỗi)
-- 1234.5::DECIMAL(5,2)  → LỖI chuyển đổi (phần nguyên chỉ được 3 chữ số)
-- Rút ra: DECIMAL(p,s): p = tổng số chữ số, s = số chữ số sau dấu phẩy
--         → phần nguyên tối đa p − s chữ số.
-- Bẫy: dữ liệu thừa chữ số thập phân bị LÀM TRÒN ÂM THẦM → chọn s đủ dùng.

-- TN2. Tràn số -----------------------------------------------------------
-- 32767::SMALLINT                  → 32767
-- 32767::SMALLINT + 1::SMALLINT    → LỖI tràn số (Overflow)
-- 2147483647::INTEGER + 1::INTEGER → LỖI tràn số
-- 2147483647::BIGINT + 1           → 2147483648
-- Trả lời: id bảng "lượt thích" nên là BIGINT. Bảng sự kiện (like, view, log) tăng rất
-- nhanh; INTEGER tối đa ~2,1 tỷ — chạm trần thì INSERT lỗi toàn hệ thống và phải đổi
-- kiểu cột trên bảng khổng lồ (rất tốn kém). BIGINT chỉ tốn thêm 4 byte mỗi dòng.
-- Quy tắc an toàn: khóa chính mặc định BIGINT.

-- TN3. VARCHAR(n) --------------------------------------------------------
-- DuckDB: INSERT THÀNH CÔNG, LENGTH(ma) = 9 → DuckDB bỏ qua giới hạn n.
-- PostgreSQL: LỖI "value too long for type character varying(3)".
-- Trong PostgreSQL, TEXT và VARCHAR(n) lưu trữ và tốc độ NHƯ NHAU. VARCHAR(n) chỉ có
-- tác dụng là một ràng buộc độ dài. Dùng VARCHAR(n) khi giới hạn đó có ý nghĩa nghiệp vụ
-- (tên hiển thị ≤ 50); không thì dùng TEXT. Tránh thói quen VARCHAR(255) không lý do.

-- TN4. TIMESTAMP vs TIMESTAMPTZ -----------------------------------------
-- Múi giờ phiên Asia/Ho_Chi_Minh:
--   khong_tz = 2026-10-25 08:00:00
--   co_tz    = 2026-10-25 08:00:00+07
-- Múi giờ phiên UTC:
--   khong_tz = 2026-10-25 08:00:00       (không đổi — nó không biết múi giờ)
--   co_tz    = 2026-10-25 01:00:00+00    (CÙNG một thời điểm, hiển thị theo UTC)
-- Rút ra: TIMESTAMPTZ là một thời điểm tuyệt đối; TIMESTAMP chỉ là con số trên đồng hồ,
-- nếu không ghi kèm múi giờ thì không biết 08:00 là giờ Hà Nội hay giờ Tokyo.
-- Trả lời:
--   "Thời điểm đăng bài" → TIMESTAMPTZ (sự kiện xảy ra tại một khoảnh khắc thật,
--     người ở Nhật và Việt Nam xem phải thấy đúng theo giờ địa phương của họ).
--   "Ngày sinh của mèo"  → DATE (chỉ cần ngày, không có giờ, không có múi giờ).
--   Mặc định cho mọi cột created_at/updated_at: TIMESTAMPTZ.

-- TN5. BOOLEAN và NULL ---------------------------------------------------
-- WHERE da_tiem_phong              → 1 dòng: Mướp
-- WHERE NOT da_tiem_phong          → 1 dòng: Mun
-- WHERE da_tiem_phong IS NOT TRUE  → 2 dòng: Mun, Bông
-- Rút ra: Bông (NULL) không xuất hiện ở cả hai câu đầu — NOT NULL vẫn là NULL.
-- Một cột BOOLEAN cho phép NULL thực chất có 3 trạng thái: có / không / chưa biết.
-- Nếu nghiệp vụ chỉ có có/không → khai báo BOOLEAN NOT NULL DEFAULT false.
-- Nếu "chưa biết" thật sự có ý nghĩa → cho NULL, nhưng mọi câu lọc phải xử lý NULL.

-- TN6. JSON --------------------------------------------------------------
-- 6a. Mèo nặng hơn 4 kg (kết quả: meo_id 1)
SELECT meo_id, thuoc_tinh->>'giong' AS giong
FROM lab5_ho_so
WHERE (thuoc_tinh->>'can_nang_kg')::DOUBLE > 4;
-- ->> trả về CHUỖI, phải ép kiểu sang số; nếu không sẽ so sánh chuỗi ('10' < '4' !).
-- Mèo 2 không có khóa can_nang_kg → NULL → tự bị loại.

-- 6b. Đếm theo giống (3 giống, mỗi giống 1 con)
SELECT thuoc_tinh->>'giong' AS giong, COUNT(*) AS so_meo
FROM lab5_ho_so
GROUP BY thuoc_tinh->>'giong';

-- Trả lời: "giống mèo" nên là CỘT RIÊNG — mọi con mèo đều có, hay dùng để lọc/thống kê,
-- cần kiểu dữ liệu và ràng buộc rõ ràng. Cách truy vấn qua JSON dài hơn, dễ gõ sai tên
-- khóa mà không ai báo lỗi, và khó tối ưu.
-- Dùng JSON(B) khi: thuộc tính thay đổi theo từng bản ghi, ít khi lọc theo, schema chưa
-- ổn định (ví dụ: thuộc tính phụ của mèo, cài đặt người dùng, payload từ hệ thống ngoài).
-- PostgreSQL: dùng JSONB (dạng nhị phân, truy vấn nhanh, đánh index GIN được) thay JSON.


-- =====================================================================
-- PHẦN 2 — CHỌN KIỂU CHO TỪNG CỘT (PostgreSQL)
-- =====================================================================
--  #  | Cột                     | Kiểu                       | Lý do
--  1  | id người dùng           | BIGINT IDENTITY (hoặc UUID)| không lo tràn; UUID nếu cần sinh id ở client / không lộ số lượng user
--  2  | email                   | TEXT (+ UNIQUE)            | độ dài không cố định; chuẩn hóa chữ thường khi lưu
--  3  | tên hiển thị            | VARCHAR(50)                | giới hạn 50 là quy tắc nghiệp vụ → để DB kiểm
--  4  | giới thiệu bản thân     | TEXT                       | độ dài tùy ý
--  5  | giá gói dịch vụ         | NUMERIC(14,2)              | tiền phải chính xác (VND không lẻ thì NUMERIC(14,0) hoặc BIGINT)
--  6  | tỉ lệ giảm giá          | NUMERIC(3,2)               | chính xác, phạm vi 0.00–9.99 (kèm CHECK 0–1 ở Ngày 006)
--  7  | vĩ độ / kinh độ         | DOUBLE PRECISION (hoặc NUMERIC(9,6)) | sai số cực nhỏ chấp nhận được; nâng cao: PostGIS
--  8  | thời điểm tạo tài khoản | TIMESTAMPTZ DEFAULT now()  | thời điểm tuyệt đối
--  9  | ngày sinh của mèo       | DATE                       | chỉ cần ngày
--  10 | đã xác thực email       | BOOLEAN NOT NULL DEFAULT false | chỉ có 2 trạng thái
--  11 | số lượt thích           | INTEGER NOT NULL DEFAULT 0 | một bài khó vượt 2,1 tỷ like; BIGINT cũng được
--  12 | số điện thoại           | VARCHAR(20)                | giữ số 0 đầu, dấu +84; không bao giờ làm phép tính
--  13 | cài đặt thông báo       | JSONB NOT NULL DEFAULT '{}'| nhiều tùy chọn, hay thay đổi, ít khi lọc
--  14 | trạng thái bài viết     | VARCHAR(20) + CHECK (hoặc ENUM) | tập giá trị cố định; CHECK dễ thêm giá trị mới hơn ENUM
--  15 | đường dẫn ảnh S3        | TEXT                       | lưu object key, không lưu cả URL (đổi bucket/CDN không phải sửa dữ liệu)


-- =====================================================================
-- PHẦN 3 — TÌM LỖI THIẾT KẾ
-- =====================================================================
-- Lỗi 1: id INTEGER, không PRIMARY KEY
--   Hậu quả: trùng id, không có khóa để FK tham chiếu; có thể tràn 2,1 tỷ.
--   Sửa: id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
--
-- Lỗi 2: ma_khach VARCHAR(255)
--   Hậu quả: không khớp kiểu với customers.id (số) → không tạo FK được, JOIN phải ép kiểu,
--   có thể lưu mã khách không tồn tại.
--   Sửa: customer_id BIGINT NOT NULL REFERENCES customers(id)
--
-- Lỗi 3: tong_tien FLOAT
--   Hậu quả: sai số làm tròn khi cộng dồn doanh thu, đối soát lệch vài đồng.
--   Sửa: tong_tien NUMERIC(14,2) NOT NULL
--
-- Lỗi 4: so_dien_thoai BIGINT
--   Hậu quả: mất số 0 đầu (0912… → 912…), không lưu được +84, phần mở rộng.
--   Sửa: so_dien_thoai VARCHAR(20)
--
-- Lỗi 5: ngay_dat VARCHAR(20) dạng '25/10/2026 08:00'
--   Hậu quả: sắp xếp sai (so chuỗi: '01/11' < '25/10'), không lọc theo khoảng ngày được,
--   lưu được ngày vô lý '31/02', không biết múi giờ.
--   Sửa: ngay_dat TIMESTAMPTZ NOT NULL DEFAULT now()
--
-- Lỗi 6: da_thanh_toan VARCHAR(5) với nhiều kiểu giá trị
--   Hậu quả: mỗi câu lọc phải liệt kê 'true','yes','1'…; dễ bỏ sót; lưu được 'abc'.
--   Sửa: da_thanh_toan BOOLEAN NOT NULL DEFAULT false
--
-- Lỗi 7: ghi_chu VARCHAR(10)
--   Hậu quả: giới hạn quá ngắn, không có lý do nghiệp vụ → INSERT lỗi khi khách ghi chú dài.
--   Sửa: ghi_chu TEXT
--
-- Lỗi 8: chi_tiet TEXT chứa chuỗi JSON
--   Hậu quả: DB không kiểm JSON hợp lệ, truy vấn phải parse mỗi lần, không index được.
--   Sửa tối thiểu: JSONB. Sửa tốt hơn: chi tiết đơn là dữ liệu có cấu trúc rõ ràng →
--   tách bảng order_items(order_id, product_id, quantity, unit_price) như TPC-H lineitem.
--
-- Lỗi chung: hầu hết cột thiếu NOT NULL.


-- =====================================================================
-- PHẦN 4 — SCHEMA MẪU: TÍNH NĂNG "ĐĂNG BÀI ẢNH MÈO" (PostgreSQL)
-- Không chạy được nguyên văn trên DuckDB (IDENTITY, JSONB, now() khác cú pháp).
-- =====================================================================

CREATE TABLE users (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- không lo tràn
    email           TEXT        NOT NULL UNIQUE,      -- lưu dạng chữ thường
    display_name    VARCHAR(50) NOT NULL,             -- giới hạn là quy tắc UI
    bio             TEXT,                             -- tùy chọn, dài tùy ý
    email_verified  BOOLEAN     NOT NULL DEFAULT false,
    notification_settings JSONB NOT NULL DEFAULT '{}', -- nhiều tùy chọn, hay đổi
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE cats (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id    BIGINT       NOT NULL REFERENCES users(id),
    name        VARCHAR(50)  NOT NULL,
    breed       VARCHAR(50),                 -- cột riêng: hay lọc/thống kê
    birth_date  DATE,                        -- có thể không biết → NULL
    weight_kg   NUMERIC(4,2),                -- 0.00–99.99 kg, chính xác 2 chữ số
    attributes  JSONB        NOT NULL DEFAULT '{}', -- màu lông, sở thích… mỗi con một kiểu
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE posts (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    author_id     BIGINT       NOT NULL REFERENCES users(id),
    cat_id        BIGINT       REFERENCES cats(id),       -- bài có thể không gắn mèo nào
    caption       TEXT,
    status        VARCHAR(20)  NOT NULL DEFAULT 'draft',  -- draft/published/hidden (CHECK: Ngày 006)
    like_count    INTEGER      NOT NULL DEFAULT 0,        -- đếm sẵn (xem trade-off 2)
    published_at  TIMESTAMPTZ,                            -- NULL khi còn là nháp
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE post_images (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    post_id     BIGINT      NOT NULL REFERENCES posts(id),
    s3_key      TEXT        NOT NULL,        -- chỉ lưu key, URL ghép lúc trả về
    position    SMALLINT    NOT NULL,        -- thứ tự ảnh trong bài (vài chục là cùng)
    width_px    INTEGER,
    height_px   INTEGER,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE post_likes (
    user_id     BIGINT      NOT NULL REFERENCES users(id),
    post_id     BIGINT      NOT NULL REFERENCES posts(id),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, post_id)           -- mỗi người thích 1 bài tối đa 1 lần
);

-- Quan hệ: users 1–n cats, users 1–n posts, posts 1–n post_images,
--          users n–n posts (qua post_likes).

-- TRADE-OFF (mẫu):
-- 1. id BIGINT hay UUID?
--    BIGINT: nhỏ (8 byte), index gọn, dễ đọc khi debug.
--    UUID: sinh ở client/nhiều server không đụng nhau, không lộ "có bao nhiêu user"
--    qua URL /users/1234. Chọn BIGINT cho nội bộ; nếu id xuất hiện trên URL công khai
--    có thể thêm cột public_id UUID.
-- 2. like_count lưu sẵn hay COUNT(*) khi cần?
--    Lưu sẵn: đọc nhanh (trang feed hiện hàng trăm bài), nhưng phải cập nhật đồng bộ khi
--    like/unlike — dễ lệch nếu có lỗi hoặc ghi đồng thời (Tuần 3 sẽ học transaction).
--    Đếm khi cần: luôn đúng, nhưng chậm khi bảng like lớn.
--    → Bắt đầu bằng đếm khi cần; đo; chỉ thêm cột đếm sẵn khi số liệu cho thấy chậm.
-- 3. status: VARCHAR + CHECK hay ENUM?
--    ENUM gọn nhưng thêm/bớt giá trị cần migration đặc biệt; VARCHAR + CHECK linh hoạt hơn.


-- =====================================================================
-- PHẦN 5 — TỰ KIỂM TRA
-- =====================================================================
-- 1. FLOAT/DOUBLE lưu gần đúng ở hệ nhị phân → cộng dồn sai số, so sánh "=" sai.
--    Tiền dùng NUMERIC/DECIMAL (hoặc BIGINT lưu đơn vị nhỏ nhất).
-- 2. TIMESTAMP: giờ đồng hồ không kèm múi giờ. TIMESTAMPTZ: thời điểm tuyệt đối,
--    lưu UTC, hiển thị theo múi giờ phiên. Mặc định chọn TIMESTAMPTZ.
-- 3. JSONB khi thuộc tính linh hoạt, khác nhau giữa các bản ghi, ít lọc theo.
--    Tách cột khi mọi bản ghi đều có, hay lọc/JOIN/thống kê, cần ràng buộc.
-- 4. Không làm phép tính với số điện thoại; kiểu số làm mất số 0 đầu và dấu +.
-- 5. Không. Trong PostgreSQL hai kiểu như nhau về lưu trữ và tốc độ;
--    VARCHAR(n) chỉ thêm kiểm tra độ dài.
-- =====================================================================
