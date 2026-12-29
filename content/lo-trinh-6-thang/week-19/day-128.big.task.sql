-- =====================================================================
-- LAB NGÀY 128 — CASE DỊCH VỤ ẢNH: SCHEMA UPLOAD SESSION, METADATA, OWNERSHIP, STATUS VÀ INDEX
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: API contract + ERD.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Bảng anh: id, chu_id, album_id (nullable), session_id duy nhất, khoa_s3 duy nhất, mime, rong/cao > 0, trang_thai (cho_xu_ly, san_sang, loi), xoa_luc (soft delete).
-- TODO


-- Bài 2.3
-- Bảng the và anh_the (nhiều-nhiều) với khóa chính ghép.
-- TODO


-- Bài 2.4
-- Index cho khóa ngoại và truy vấn chính: anh theo (chu_id, tao_luc DESC) chỉ ảnh chưa xóa; anh theo album; anh_the theo the_id.
-- TODO


-- Bài 2.5
-- Dữ liệu mẫu: 3 người dùng, 2 album, 30 ảnh (qua upload_session).
-- TODO


-- Bài 2.6
-- Truy vấn chính 1: 20 ảnh mới nhất của một người dùng (keyset), chưa xóa. EXPLAIN dùng index nào?
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Truy vấn chính 2: liệt kê ảnh của album, chỉ khi album public hoặc người xem là chủ.
-- TODO


-- Bài 3.2
-- Truy vấn chính 3: tìm ảnh theo thẻ của chính chủ.
-- TODO


-- Bài 3.3
-- Bước hoàn tất upload: cập nhật session → xong và tạo anh trong một transaction, idempotent khi gọi lại.
-- TODO


-- Bài 3.4
-- Hàng đợi xử lý ảnh (tạo thumbnail): worker lấy ảnh cho_xu_ly bằng SKIP LOCKED và đánh dấu san_sang.
-- TODO


-- Bài 3.5
-- Dọn session hết hạn: chuyển các session chưa xong quá hạn thành het_han.
-- TODO


-- Bài 3.6
-- Soft delete: đánh dấu xóa và đảm bảo truy vấn danh sách không còn thấy. Dùng view cho tiện.
-- TODO


-- Bài 3.7
-- Thống kê dung lượng mỗi người dùng (tổng kich_thuoc ảnh chưa xóa) để áp hạn mức.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Chặn vượt hạn mức dung lượng: kiểm tra trong cùng transaction với khóa người dùng (FOR UPDATE) trước khi tạo session.
-- TODO


-- Bài 4.2
-- Ảnh trùng (cùng nội dung): thêm cột sha256 và UNIQUE (chu_id, sha256) để khử trùng lặp.
-- TODO


-- Bài 4.3
-- Phân vùng theo thời gian cho bảng lớn: tạo bảng anh_log phân vùng theo tháng (RANGE) và một phân vùng.
-- TODO


-- Bài 4.4
-- Ước lượng kích thước: 10 triệu ảnh x dòng trung bình bao nhiêu byte? Tính từ pg_column_size.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: lưu chính ảnh (bytea) trong PostgreSQL có hợp lý không? So sánh với lưu khoa_s3.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: xóa người dùng khi còn ảnh có bị chặn không (anh.chu_id không CASCADE)?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: chèn ảnh với mime = 'image/gif' hoặc kích thước session 30 MB sẽ bị gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: CREATE INDEX trên anh(xoa_luc IS NULL) bị sai cú pháp. Viết partial index đúng.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết API contract cho 4 endpoint (tạo session, lấy presigned URL, hoàn tất upload, liệt kê ảnh) kèm bảng ánh xạ mỗi endpoint → câu SQL chính → index sử dụng.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
