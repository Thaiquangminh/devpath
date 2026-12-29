-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 005 — THIẾT KẾ BẢNG VÀ KIỂU DỮ LIỆU
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đề xuất schema cho 1 tính năng và giải thích lựa chọn.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Làm việc trong schema lab riêng để không động tới dữ liệu TPC-H. Cuối bài chạy phần dọn dẹp.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;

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
-- Xem kiểu dữ liệu từng cột của bảng orders bằng information_schema.columns.
SELECT column_name, data_type, numeric_precision, numeric_scale FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'orders' ORDER BY ordinal_position;

-- Ví dụ 2:
-- Dùng pg_typeof để in kiểu của: 1, 1.5, 1e3, 'a', true, now(), DATE '2020-01-01'.
SELECT pg_typeof(1), pg_typeof(1.5), pg_typeof(1e3), pg_typeof('a'), pg_typeof(true), pg_typeof(now()), pg_typeof(DATE '2020-01-01');


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Ép kiểu bằng CAST và toán tử ::: biến chuỗi '123' thành int, '2024-03-05' thành date, 12.7 thành int.
SELECT CAST('123' AS int), '2024-03-05'::date, 12.7::int;
-- Giải thích: Ép số thập phân sang int là làm tròn (12.7 -> 13), không phải cắt.

-- Bài 2.2
-- Chứng minh số thực không chính xác: so sánh 0.1::float8 + 0.2::float8 = 0.3 và 0.1::numeric + 0.2::numeric = 0.3.
SELECT (0.1::float8 + 0.2::float8 = 0.3::float8) AS float_bang, (0.1::numeric + 0.2::numeric = 0.3::numeric) AS numeric_bang;
-- Giải thích: float: false, numeric: true. Dùng numeric cho tiền.

-- Bài 2.3
-- Làm tròn numeric: ROUND(123.456, 1), ROUND(123.456, -1), TRUNC(123.456, 2), CEIL, FLOOR.
SELECT round(123.456, 1), round(123.456, -1), trunc(123.456, 2), ceil(123.456), floor(123.456);

-- Bài 2.4
-- Hiển thị 5 giá o_totalprice định dạng chuỗi có dấu phẩy ngăn cách nghìn bằng to_char.
SELECT o_totalprice, to_char(o_totalprice, 'FM999,999,999.00') FROM orders LIMIT 5;

-- Bài 2.5
-- Phép tính ngày: ngày đặt cộng 30 ngày, và số ngày giữa o_orderdate và 1998-12-31 cho 5 đơn.
SELECT o_orderdate, o_orderdate + 30 AS het_han, DATE '1998-12-31' - o_orderdate AS so_ngay FROM orders LIMIT 5;

-- Bài 2.6
-- date_trunc: nhóm đơn theo tháng (date_trunc('month', ...)), 5 tháng đầu theo thời gian.
SELECT date_trunc('month', o_orderdate)::date AS thang, count(*) FROM orders GROUP BY 1 ORDER BY 1 LIMIT 5;

-- Bài 2.7
-- Chuỗi: ghép c_name và c_mktsegment bằng ||, định dạng '<name> (<segment>)'; lấy độ dài; thay 'Customer#' bằng 'KH-' bằng replace.
SELECT c_name || ' (' || c_mktsegment || ')' AS nhan, length(c_name), replace(c_name, 'Customer#', 'KH-') FROM customer LIMIT 5;

-- Bài 2.8
-- So sánh text và varchar(n): tạo bảng lab.t_kieu(a text, b varchar(5)) rồi INSERT chuỗi 6 ký tự vào b. Quan sát lỗi.
CREATE TABLE t_kieu (a text, b varchar(5));
INSERT INTO t_kieu VALUES ('abcdef', 'abc');;
-- Dòng sau sẽ lỗi (value too long):
-- INSERT INTO t_kieu VALUES ('abc', 'abcdef');
-- Giải thích: varchar(n) chặn quá dài; text không giới hạn. PostgreSQL không nhanh hơn khi dùng varchar(n).

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Tạo bảng lab.meo gồm: id (identity PK), ten (text không NULL), tuoi_thang (int), gia (numeric(12,2)), da_tiem (boolean mặc định false), tao_luc (timestamptz mặc định now()). Chèn 3 dòng.
CREATE TABLE meo (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ten text NOT NULL,
  tuoi_thang int,
  gia numeric(12,2),
  da_tiem boolean NOT NULL DEFAULT false,
  tao_luc timestamptz NOT NULL DEFAULT now()
);
INSERT INTO meo (ten, tuoi_thang, gia) VALUES ('Mimi', 24, 1500000.50), ('Tom', 36, 800000), ('Luna', 12, NULL);
SELECT * FROM meo;

-- Bài 3.2
-- Cố tình INSERT vào cột identity (id) một giá trị cụ thể. Quan sát lỗi, rồi dùng OVERRIDING SYSTEM VALUE.
-- Lỗi: cannot insert a non-DEFAULT value into column id
-- INSERT INTO meo (id, ten) VALUES (100, 'X');
INSERT INTO meo (id, ten) OVERRIDING SYSTEM VALUE VALUES (100, 'X');
SELECT id, ten FROM meo ORDER BY id;
-- Giải thích: GENERATED ALWAYS chặn ghi tay trừ khi OVERRIDING; GENERATED BY DEFAULT thì cho phép.

-- Bài 3.3
-- timestamptz vs timestamp: SET TIME ZONE; chèn '2024-06-01 12:00+07' vào cột timestamptz và timestamp; đổi múi giờ phiên làm việc rồi SELECT hai cột. Nhận xét.
CREATE TABLE t_tg (tz timestamptz, ntz timestamp);
SET TIME ZONE 'Asia/Ho_Chi_Minh';
INSERT INTO t_tg VALUES ('2024-06-01 12:00:00+07', '2024-06-01 12:00:00+07');
SELECT * FROM t_tg;
SET TIME ZONE 'UTC';
SELECT * FROM t_tg;
RESET TIME ZONE;
-- Giải thích: timestamptz đổi hiển thị theo múi giờ phiên (cùng một thời điểm), timestamp giữ nguyên chữ số.

-- Bài 3.4
-- Chọn kiểu cho từng cột (viết DDL một bảng lab.don_nhan_nuoi): id, user_id, cat_id, trang_thai (pending/approved/rejected), loi_nhan (có thể dài), thong_tin_them (cấu trúc tự do), tao_luc, duyet_luc (có thể chưa có).
CREATE TABLE don_nhan_nuoi (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  cat_id bigint NOT NULL,
  trang_thai text NOT NULL DEFAULT 'pending' CHECK (trang_thai IN ('pending','approved','rejected')),
  loi_nhan text,
  thong_tin_them jsonb NOT NULL DEFAULT '{}',
  tao_luc timestamptz NOT NULL DEFAULT now(),
  duyet_luc timestamptz
);
-- Giải thích: duyet_luc cho phép NULL vì chưa duyệt là trạng thái hợp lệ.

-- Bài 3.5
-- jsonb: tạo bảng lab.thuoc_tinh(id, data jsonb), chèn 2 dòng: {"mau":"den","tinh_cach":["hien","nghich"]} và {"mau":"trang"}. Truy vấn dùng ->, ->>, @>, và ? (ở dạng khoá).
CREATE TABLE thuoc_tinh (id serial PRIMARY KEY, data jsonb);
INSERT INTO thuoc_tinh (data) VALUES ('{"mau":"den","tinh_cach":["hien","nghich"]}'), ('{"mau":"trang"}');
SELECT data->'mau' AS mau_json, data->>'mau' AS mau_text FROM thuoc_tinh;
SELECT * FROM thuoc_tinh WHERE data @> '{"mau":"den"}';
SELECT * FROM thuoc_tinh WHERE data ? 'tinh_cach';
-- Giải thích: -> trả jsonb, ->> trả text; @> kiểm tra chứa; ? kiểm tra tồn tại khóa.

-- Bài 3.6
-- Tạo index GIN cho cột data của bài trước và giải thích khi nào nên dùng.
CREATE INDEX idx_thuoc_tinh_data ON thuoc_tinh USING gin (data);
-- Giải thích: GIN tăng tốc @>, ?, tìm trong jsonb/mảng; không giúp so sánh = trên một khóa đã trích bằng ->>.

-- Bài 3.7
-- Mảng: chèn cột tags text[]; tìm dòng có tag 'cute' bằng ANY và bằng @>.
CREATE TABLE gan_the (id serial PRIMARY KEY, tags text[]);
INSERT INTO gan_the (tags) VALUES (ARRAY['cute','persian']), (ARRAY['grumpy']);
SELECT * FROM gan_the WHERE 'cute' = ANY (tags);
SELECT * FROM gan_the WHERE tags @> ARRAY['cute'];

-- Bài 3.8
-- uuid: tạo bảng có id uuid DEFAULT gen_random_uuid() và chèn 2 dòng. So sánh ưu/nhược so với identity.
CREATE TABLE token_moi (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), ghi_chu text);
INSERT INTO token_moi (ghi_chu) VALUES ('a'), ('b');
SELECT * FROM token_moi;
-- Giải thích: uuid sinh được ở nhiều nơi không cần đồng bộ; to hơn (16 byte) và không tăng dần nên chèn vào index kém cục bộ hơn.

-- Bài 3.9
-- Enum: tạo kiểu ENUM trang_thai_meo ('available','adopted','sick') và dùng cho bảng. So sánh với text + CHECK.
CREATE TYPE trang_thai_meo AS ENUM ('available','adopted','sick');
CREATE TABLE meo2 (id serial PRIMARY KEY, ten text, tt trang_thai_meo NOT NULL DEFAULT 'available');
INSERT INTO meo2 (ten) VALUES ('Mimi');
SELECT * FROM meo2;
-- Giải thích: ENUM tiết kiệm và chặt, nhưng thêm/đổi giá trị phải ALTER TYPE; text + CHECK dễ sửa hơn.

-- Bài 3.10
-- Dùng ALTER TABLE: thêm cột mau text vào meo, đổi tên cột ten thành ten_meo, đổi kiểu tuoi_thang sang smallint, đặt NOT NULL cho gia nếu không có NULL (xử lý NULL trước).
ALTER TABLE meo ADD COLUMN mau text;
ALTER TABLE meo RENAME COLUMN ten TO ten_meo;
ALTER TABLE meo ALTER COLUMN tuoi_thang TYPE smallint;
UPDATE meo SET gia = 0 WHERE gia IS NULL;
ALTER TABLE meo ALTER COLUMN gia SET NOT NULL;
SELECT * FROM meo;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (15 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Tạo bảng tiền tệ an toàn: gia_trị lưu bằng bigint (đơn vị nhỏ nhất, vd. xu) so với numeric(12,2). Viết ví dụ cộng 0.1 + 0.2 ở mỗi cách và nêu lựa chọn của bạn.
SELECT (10 + 20) AS bigint_xu, 0.10::numeric + 0.20::numeric AS numeric_tien;
-- Giải thích: bigint (xu) tránh hoàn toàn sai số làm tròn nhưng phải tự chuyển đổi khi hiển thị; numeric(12,2) tiện và vẫn chính xác.

-- Bài 4.2
-- Bảng sự kiện: tạo bảng nhat_ky(id, xay_ra_luc timestamptz, du_lieu jsonb). Viết truy vấn đếm số sự kiện mỗi giờ trong 24 giờ gần nhất (không có dữ liệu cũng chạy được).
CREATE TABLE nhat_ky (id bigserial PRIMARY KEY, xay_ra_luc timestamptz NOT NULL DEFAULT now(), du_lieu jsonb);
SELECT date_trunc('hour', xay_ra_luc) AS gio, count(*) FROM nhat_ky WHERE xay_ra_luc >= now() - interval '24 hours' GROUP BY 1 ORDER BY 1;

-- Bài 4.3
-- Kiểu khoảng (range): tạo bảng dat_cho(phong int, thoi_gian tstzrange) rồi chèn 2 khoảng giao nhau và tìm cặp giao nhau bằng &&.
CREATE TABLE dat_cho (id serial PRIMARY KEY, phong int, thoi_gian tstzrange);
INSERT INTO dat_cho (phong, thoi_gian) VALUES (1, '[2024-06-01 08:00+07,2024-06-01 10:00+07)'), (1, '[2024-06-01 09:00+07,2024-06-01 11:00+07)');
SELECT a.id, b.id FROM dat_cho a JOIN dat_cho b ON a.id < b.id AND a.phong = b.phong AND a.thoi_gian && b.thoi_gian;
-- Giải thích: Range type cùng exclusion constraint chặn đặt trùng giờ rất gọn (xem ngày 6).

-- Bài 4.4
-- Thiết kế schema (DDL) cho tính năng "đánh giá mèo" gồm: ai đánh giá, mèo nào, số sao 1-5, nhận xét, thời điểm. Chọn kiểu và ràng buộc phù hợp.
CREATE TABLE danh_gia (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  cat_id bigint NOT NULL,
  so_sao smallint NOT NULL CHECK (so_sao BETWEEN 1 AND 5),
  nhan_xet text,
  tao_luc timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, cat_id)
);
-- Giải thích: UNIQUE (user_id, cat_id) để mỗi người đánh giá một mèo một lần.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (20 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: SELECT '10' < '9', 10 < 9, '10'::int < '9'::int.
SELECT '10' < '9' AS chuoi, 10 < 9 AS so, '10'::int < '9'::int AS ep_so;
-- Giải thích: So sánh chuỗi theo từng ký tự: "10" < "9" là true; số thì false. Lưu số vào cột số.

-- Bài 5.2
-- Dự đoán: SELECT 0.1::real + 0.2::real, 0.1::float8 + 0.2::float8, 0.1::numeric + 0.2::numeric (chú ý hiển thị).
SELECT 0.1::real + 0.2::real AS r, 0.1::float8 + 0.2::float8 AS f, 0.1::numeric + 0.2::numeric AS n;
-- Giải thích: real/float8 là nhị phân gần đúng; numeric là thập phân chính xác.

-- Bài 5.3
-- NULL trong boolean: dự đoán SELECT true AND NULL, false AND NULL, true OR NULL, NOT NULL::boolean.
SELECT (true AND NULL) AS a, (false AND NULL) AS b, (true OR NULL) AS c, NOT NULL::boolean AS d;
-- Giải thích: a = NULL, b = false, c = true, d = NULL (logic ba giá trị).

-- Bài 5.4
-- Chuỗi rỗng khác NULL: SELECT '' = '', '' IS NULL, length(''), length(NULL).
SELECT '' = '' AS a, '' IS NULL AS b, length('') AS c, length(NULL) AS d;
-- Giải thích: PostgreSQL phân biệt '' và NULL (khác Oracle).

-- Bài 5.5
-- Tràn số: SELECT 2147483647 + 1 (int) và 2147483647::bigint + 1.
SELECT 2147483647::bigint + 1 AS bigint_ok;;
-- Dòng sau gây lỗi integer out of range:
-- SELECT 2147483647::int + 1
-- Giải thích: Khóa chính bảng lớn nên dùng bigint.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE TABLE x (id int PRIMARY KEY, gia money_type)
CREATE TABLE x (id int PRIMARY KEY, gia numeric(12,2));
-- Giải thích: Không có kiểu money_type; dùng numeric cho tiền.

-- Bài 6.2
-- Sửa: INSERT INTO meo (ten_meo, gia) VALUES ('Kitty', 'abc') (gia là numeric).
INSERT INTO meo (ten_meo, gia) VALUES ('Kitty', 1200000);
-- Giải thích: Chuỗi không phải số không ép được sang numeric.

-- Bài 6.3
-- Sửa: SELECT * FROM don_nhan_nuoi WHERE tao_luc = '2024-06-01' (muốn lấy cả ngày 1/6).
SELECT * FROM don_nhan_nuoi WHERE tao_luc >= '2024-06-01' AND tao_luc < '2024-06-02';
-- Giải thích: Cột timestamptz có giờ, so = với ngày chỉ khớp đúng 00:00.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế kiểu dữ liệu cho bảng người dùng (users): email, mật khẩu băm, tên hiển thị, số điện thoại, ngày sinh (tùy chọn), múi giờ ưa thích, tạo lúc. Viết DDL, giải thích 4 lựa chọn.
CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL UNIQUE,
  mat_khau_bam text NOT NULL,
  ten_hien_thi text NOT NULL,
  so_dien_thoai text,
  ngay_sinh date,
  mui_gio text NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
  tao_luc timestamptz NOT NULL DEFAULT now()
);
-- Giải thích: Điện thoại là text (số 0 đầu, dấu +); email UNIQUE; ngày sinh là date, cho NULL; thời điểm dùng timestamptz; mật khẩu chỉ lưu bản băm.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Thiết kế bảng và kiểu dữ liệu" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Đề xuất schema cho 1 tính năng và giải thích lựa chọn.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Ép số thập phân sang int là làm tròn (12.7 -> 13), không phải cắt.
--   • float: false, numeric: true. Dùng numeric cho tiền.
--   • varchar(n) chặn quá dài; text không giới hạn. PostgreSQL không nhanh hơn khi dùng varchar(n).


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
