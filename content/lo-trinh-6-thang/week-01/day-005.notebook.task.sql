-- =====================================================================
-- PHẦN 1 — THÍ NGHIỆM VỚI KIỂU DỮ LIỆU (50 phút)
-- Mỗi thí nghiệm: DỰ ĐOÁN kết quả → chạy → ghi lại điều rút ra.
-- =====================================================================

-- ---------------------------------------------------------------------
-- TN1. SỐ THỰC (DOUBLE) vs SỐ THẬP PHÂN (DECIMAL) — vì sao tiền không dùng FLOAT
-- ---------------------------------------------------------------------
-- DỰ ĐOÁN: hai cột dưới ra TRUE hay FALSE?
SELECT 0.1::DOUBLE + 0.2::DOUBLE                  AS tong_double,
       0.1::DOUBLE + 0.2::DOUBLE = 0.3::DOUBLE    AS double_bang_0_3,
       0.1::DECIMAL(10,2) + 0.2::DECIMAL(10,2)    AS tong_decimal,
       0.1::DECIMAL(10,2) + 0.2::DECIMAL(10,2) = 0.3 AS decimal_bang_0_3;
-- Rút ra: ...

-- DỰ ĐOÁN: DECIMAL(5,2) chứa được số lớn nhất là bao nhiêu? Câu nào lỗi?
SELECT 999.99::DECIMAL(5,2);
SELECT 12.345::DECIMAL(5,2);      -- có 3 chữ số thập phân
SELECT 1234.5::DECIMAL(5,2);      -- có 4 chữ số phần nguyên
-- Rút ra: DECIMAL(p,s): p = ..., s = ...

-- ---------------------------------------------------------------------
-- TN2. SỐ NGUYÊN — tràn số
-- ---------------------------------------------------------------------
-- SMALLINT: 2 byte | INTEGER: 4 byte (~2,1 tỷ) | BIGINT: 8 byte (~9,2 tỷ tỷ)
-- DỰ ĐOÁN: câu nào lỗi?
SELECT 32767::SMALLINT;
SELECT 32767::SMALLINT + 1::SMALLINT;
SELECT 2147483647::INTEGER + 1::INTEGER;
SELECT 2147483647::BIGINT + 1;
-- Câu hỏi: khóa chính (id) của bảng "lượt thích" trên một mạng xã hội nên là INTEGER
-- hay BIGINT? Vì sao?
-- Trả lời: ...

-- ---------------------------------------------------------------------
-- TN3. CHUỖI — VARCHAR(n) và TEXT
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE lab5_chuoi (ma VARCHAR(3), ghi_chu TEXT);

-- DỰ ĐOÁN: câu INSERT này có lỗi không (chuỗi dài 9 ký tự vào VARCHAR(3))?
INSERT INTO lab5_chuoi VALUES ('ABCDEFGHI', 'bất kỳ độ dài');
SELECT ma, LENGTH(ma) AS do_dai FROM lab5_chuoi;
-- Rút ra: DuckDB ... ; còn PostgreSQL sẽ ...
-- (Tra cứu: trong PostgreSQL, TEXT và VARCHAR khác nhau về tốc độ không?)

-- ---------------------------------------------------------------------
-- TN4. TIMESTAMP vs TIMESTAMPTZ — múi giờ
-- ---------------------------------------------------------------------
-- TIMESTAMP   = "giờ trên đồng hồ", KHÔNG biết múi giờ
-- TIMESTAMPTZ = một THỜI ĐIỂM tuyệt đối (lưu dạng UTC), hiển thị theo múi giờ phiên
-- Mẹo: CAST(... AS VARCHAR) để thấy đúng giá trị DuckDB trả về
--      (DBeaver đôi khi tự định dạng lại theo múi giờ của nó).

SET TimeZone = 'Asia/Ho_Chi_Minh';
SELECT CAST(TIMESTAMP   '2026-10-25 08:00:00'    AS VARCHAR) AS khong_tz,
       CAST(TIMESTAMPTZ '2026-10-25 08:00:00+07' AS VARCHAR) AS co_tz;

-- DỰ ĐOÁN: đổi múi giờ phiên sang UTC, hai cột thay đổi thế nào?
SET TimeZone = 'UTC';
SELECT CAST(TIMESTAMP   '2026-10-25 08:00:00'    AS VARCHAR) AS khong_tz,
       CAST(TIMESTAMPTZ '2026-10-25 08:00:00+07' AS VARCHAR) AS co_tz;

SET TimeZone = 'Asia/Ho_Chi_Minh';   -- trả lại múi giờ
-- Rút ra: ...
-- Câu hỏi: CatHub có người dùng ở Việt Nam và Nhật Bản. Cột "thời điểm đăng bài"
-- nên là TIMESTAMP hay TIMESTAMPTZ? Còn cột "ngày sinh của mèo"?
-- Trả lời: ...

-- ---------------------------------------------------------------------
-- TN5. BOOLEAN và NULL
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE lab5_meo (ten VARCHAR, da_tiem_phong BOOLEAN);
INSERT INTO lab5_meo VALUES ('Mướp', TRUE), ('Mun', FALSE), ('Bông', NULL);

-- DỰ ĐOÁN: mỗi câu ra mấy dòng?
SELECT * FROM lab5_meo WHERE da_tiem_phong;
SELECT * FROM lab5_meo WHERE NOT da_tiem_phong;
SELECT * FROM lab5_meo WHERE da_tiem_phong IS NOT TRUE;
-- Rút ra: Bông ở đâu? Có nên cho cột BOOLEAN được NULL không?
-- Trả lời: ...

-- ---------------------------------------------------------------------
-- TN6. JSON — dữ liệu "linh hoạt"
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE lab5_ho_so (meo_id INTEGER, thuoc_tinh JSON);
INSERT INTO lab5_ho_so VALUES
  (1, '{"giong": "Anh lông ngắn", "can_nang_kg": 4.2, "so_thich": ["ngủ", "cá"]}'),
  (2, '{"giong": "Ta", "mau_long": "vàng"}'),
  (3, '{"giong": "Ba Tư", "can_nang_kg": 3.8}');

-- Lấy 1 trường ra dạng chuỗi:
SELECT meo_id,
       thuoc_tinh->>'giong'       AS giong,
       thuoc_tinh->>'can_nang_kg' AS can_nang
FROM lab5_ho_so;

-- TODO 6a: tìm mèo có cân nặng > 4 kg (gợi ý: phải ép kiểu ->> về DOUBLE trước khi so sánh)

-- TODO 6b: đếm số mèo theo giống

-- Câu hỏi: "giống mèo" nên là cột riêng hay nằm trong JSON? Khi nào nên dùng JSON?
-- Trả lời: ...


-- =====================================================================
-- PHẦN 2 — CHỌN KIỂU CHO TỪNG CỘT (25 phút)
-- Với mỗi cột dưới đây, chọn kiểu PostgreSQL và ghi lý do 1 dòng.
-- =====================================================================
--  #  | Cột                                   | Kiểu bạn chọn | Lý do
--  1  | id người dùng                         |               |
--  2  | email                                 |               |
--  3  | tên hiển thị (tối đa 50 ký tự)        |               |
--  4  | giới thiệu bản thân (có thể rất dài)  |               |
--  5  | giá một gói dịch vụ (VND, có thể lẻ)  |               |
--  6  | tỉ lệ giảm giá (0.00 – 1.00)          |               |
--  7  | vĩ độ / kinh độ nơi chụp ảnh          |               |
--  8  | thời điểm tạo tài khoản               |               |
--  9  | ngày sinh của mèo                     |               |
--  10 | tài khoản đã xác thực email chưa      |               |
--  11 | số lượt thích của 1 bài viết          |               |
--  12 | số điện thoại (có thể bắt đầu bằng 0) |               |
--  13 | cài đặt thông báo (nhiều tùy chọn, hay thay đổi) |    |
--  14 | trạng thái bài viết: draft/published/hidden |         |
--  15 | đường dẫn ảnh trên S3                 |               |


-- =====================================================================
-- PHẦN 3 — TÌM LỖI THIẾT KẾ (20 phút)
-- Bảng dưới đây có ÍT NHẤT 6 lựa chọn kiểu dữ liệu chưa tốt.
-- Liệt kê từng lỗi, hậu quả, và cách sửa.
-- =====================================================================
--
--   CREATE TABLE don_hang (
--       id            INTEGER,
--       ma_khach      VARCHAR(255),
--       tong_tien     FLOAT,
--       so_dien_thoai BIGINT,
--       ngay_dat      VARCHAR(20),      -- lưu dạng '25/10/2026 08:00'
--       da_thanh_toan VARCHAR(5),       -- 'true' / 'false' / 'yes' / '1'
--       ghi_chu       VARCHAR(10),
--       chi_tiet      TEXT              -- chuỗi JSON
--   );
--
-- Lỗi 1: ...
-- Lỗi 2: ...
-- ...


-- =====================================================================
-- PHẦN 4 — ĐẦU RA: ĐỀ XUẤT SCHEMA CHO 1 TÍNH NĂNG CATHUB (40 phút)
--
-- Tính năng gợi ý: "Đăng bài ảnh mèo"
--   - Người dùng có hồ sơ mèo (tên, giống, ngày sinh, cân nặng, thuộc tính khác).
--   - Người dùng đăng bài: chú thích, 1–nhiều ảnh, trạng thái (nháp/công khai/ẩn).
--   - Người dùng khác thích bài viết (mỗi người thích 1 bài tối đa 1 lần).
--   (Nếu CatHub thực tế của bạn có tính năng khác, làm cho tính năng đó.)
--
-- Yêu cầu:
--   a) Viết CREATE TABLE (cú pháp PostgreSQL) cho 4–5 bảng.
--   b) Có PRIMARY KEY, FOREIGN KEY, NOT NULL cơ bản (constraint chi tiết học Ngày 006).
--   c) Với mỗi cột, ghi chú ngắn vì sao chọn kiểu đó.
--   d) Ghi 2 quyết định bạn còn phân vân (trade-off) — ví dụ JSONB hay cột riêng,
--      BIGINT hay UUID cho id, lưu số lượt thích sẵn hay đếm khi cần.
-- =====================================================================

-- TODO


-- =====================================================================
-- PHẦN 5 — TỰ KIỂM TRA (5 phút)
-- 1. Vì sao không lưu tiền bằng FLOAT/DOUBLE?
-- 2. TIMESTAMP và TIMESTAMPTZ khác nhau thế nào? Mặc định nên chọn cái nào?
-- 3. Khi nào dùng JSONB, khi nào tách thành cột?
-- 4. Vì sao số điện thoại không lưu bằng kiểu số?
-- 5. Trong PostgreSQL, VARCHAR(n) có nhanh hơn TEXT không?
-- =====================================================================


-- DỌN DẸP: xóa các bảng thử nghiệm
DROP TABLE IF EXISTS lab5_chuoi;
DROP TABLE IF EXISTS lab5_meo;
DROP TABLE IF EXISTS lab5_ho_so;
