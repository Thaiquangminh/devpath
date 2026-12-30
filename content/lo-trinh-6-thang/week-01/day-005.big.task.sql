-- =====================================================================
-- LAB NGÀY 005 — THIẾT KẾ BẢNG VÀ KIỂU DỮ LIỆU
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đề xuất schema cho 1 tính năng và giải thích lựa chọn.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Chứng minh số thực không chính xác: so sánh 0.1::float8 + 0.2::float8 = 0.3 và 0.1::numeric + 0.2::numeric = 0.3.
-- TODO


-- Bài 2.3
-- Làm tròn numeric: ROUND(123.456, 1), ROUND(123.456, -1), TRUNC(123.456, 2), CEIL, FLOOR.
-- TODO


-- Bài 2.4
-- Hiển thị 5 giá o_totalprice định dạng chuỗi có dấu phẩy ngăn cách nghìn bằng to_char.
-- TODO


-- Bài 2.5
-- Phép tính ngày: ngày đặt cộng 30 ngày, và số ngày giữa o_orderdate và 1998-12-31 cho 5 đơn.
-- TODO


-- Bài 2.6
-- date_trunc: nhóm đơn theo tháng (date_trunc('month', ...)), 5 tháng đầu theo thời gian.
-- TODO


-- Bài 2.7
-- Chuỗi: ghép c_name và c_mktsegment bằng ||, định dạng '<name> (<segment>)'; lấy độ dài; thay 'Customer#' bằng 'KH-' bằng replace.
-- TODO


-- Bài 2.8
-- So sánh text và varchar(n): tạo bảng lab.t_kieu(a text, b varchar(5)) rồi INSERT chuỗi 6 ký tự vào b. Quan sát lỗi.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Tạo bảng lab.meo gồm: id (identity PK), ten (text không NULL), tuoi_thang (int), gia (numeric(12,2)), da_tiem (boolean mặc định false), tao_luc (timestamptz mặc định now()). Chèn 3 dòng.
-- TODO


-- Bài 3.2
-- Cố tình INSERT vào cột identity (id) một giá trị cụ thể. Quan sát lỗi, rồi dùng OVERRIDING SYSTEM VALUE.
-- TODO


-- Bài 3.3
-- timestamptz vs timestamp: SET TIME ZONE; chèn '2024-06-01 12:00+07' vào cột timestamptz và timestamp; đổi múi giờ phiên làm việc rồi SELECT hai cột. Nhận xét.
-- TODO


-- Bài 3.4
-- Chọn kiểu cho từng cột (viết DDL một bảng lab.don_nhan_nuoi): id, user_id, cat_id, trang_thai (pending/approved/rejected), loi_nhan (có thể dài), thong_tin_them (cấu trúc tự do), tao_luc, duyet_luc (có thể chưa có).
-- TODO


-- Bài 3.5
-- jsonb: tạo bảng lab.thuoc_tinh(id, data jsonb), chèn 2 dòng: {"mau":"den","tinh_cach":["hien","nghich"]} và {"mau":"trang"}. Truy vấn dùng ->, ->>, @>, và ? (ở dạng khoá).
-- TODO


-- Bài 3.6
-- Tạo index GIN cho cột data của bài trước và giải thích khi nào nên dùng.
-- TODO


-- Bài 3.7
-- Mảng: chèn cột tags text[]; tìm dòng có tag 'cute' bằng ANY và bằng @>.
-- TODO


-- Bài 3.8
-- uuid: tạo bảng có id uuid DEFAULT gen_random_uuid() và chèn 2 dòng. So sánh ưu/nhược so với identity.
-- TODO


-- Bài 3.9
-- Enum: tạo kiểu ENUM trang_thai_meo ('available','adopted','sick') và dùng cho bảng. So sánh với text + CHECK.
-- TODO


-- Bài 3.10
-- Dùng ALTER TABLE: thêm cột mau text vào meo, đổi tên cột ten thành ten_meo, đổi kiểu tuoi_thang sang smallint, đặt NOT NULL cho gia nếu không có NULL (xử lý NULL trước).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (15 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Tạo bảng tiền tệ an toàn: gia_trị lưu bằng bigint (đơn vị nhỏ nhất, vd. xu) so với numeric(12,2). Viết ví dụ cộng 0.1 + 0.2 ở mỗi cách và nêu lựa chọn của bạn.
-- TODO


-- Bài 4.2
-- Bảng sự kiện: tạo bảng nhat_ky(id, xay_ra_luc timestamptz, du_lieu jsonb). Viết truy vấn đếm số sự kiện mỗi giờ trong 24 giờ gần nhất (không có dữ liệu cũng chạy được).
-- TODO


-- Bài 4.3
-- Kiểu khoảng (range): tạo bảng dat_cho(phong int, thoi_gian tstzrange) rồi chèn 2 khoảng giao nhau và tìm cặp giao nhau bằng &&.
-- TODO


-- Bài 4.4
-- Thiết kế schema (DDL) cho tính năng "đánh giá mèo" gồm: ai đánh giá, mèo nào, số sao 1-5, nhận xét, thời điểm. Chọn kiểu và ràng buộc phù hợp.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (20 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: SELECT '10' < '9', 10 < 9, '10'::int < '9'::int.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: SELECT 0.1::real + 0.2::real, 0.1::float8 + 0.2::float8, 0.1::numeric + 0.2::numeric (chú ý hiển thị).
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- NULL trong boolean: dự đoán SELECT true AND NULL, false AND NULL, true OR NULL, NOT NULL::boolean.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.4
-- Chuỗi rỗng khác NULL: SELECT '' = '', '' IS NULL, length(''), length(NULL).
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.5
-- Tràn số: SELECT 2147483647 + 1 (int) và 2147483647::bigint + 1.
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
-- Sửa: CREATE TABLE x (id int PRIMARY KEY, gia money_type)
-- TODO


-- Bài 6.2
-- Sửa: INSERT INTO meo (ten_meo, gia) VALUES ('Kitty', 'abc') (gia là numeric).
-- TODO


-- Bài 6.3
-- Sửa: SELECT * FROM don_nhan_nuoi WHERE tao_luc = '2024-06-01' (muốn lấy cả ngày 1/6).
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế kiểu dữ liệu cho bảng người dùng (users): email, mật khẩu băm, tên hiển thị, số điện thoại, ngày sinh (tùy chọn), múi giờ ưa thích, tạo lúc. Viết DDL, giải thích 4 lựa chọn.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
