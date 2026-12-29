-- =====================================================================
-- LAB NGÀY 115 — IDEMPOTENT API: KHÓA IDEMPOTENCY, TRẠNG THÁI XỬ LÝ, RETRY VÀ XUNG ĐỘT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Thiết kế endpoint an toàn khi client retry.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Thiết kế tầng DB của endpoint tạo đơn an toàn khi client retry. Làm trong schema lab; bài hai phiên ghi bằng comment.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS idem, don_hang, kho;
CREATE TABLE don_hang (id bigserial PRIMARY KEY, user_id int NOT NULL, tong numeric(12,2) NOT NULL, tt text NOT NULL DEFAULT 'moi', tao_luc timestamptz NOT NULL DEFAULT now());
CREATE TABLE kho (sp int PRIMARY KEY, sl int NOT NULL CHECK (sl >= 0));
INSERT INTO kho VALUES (1, 3);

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
-- Phân loại: POST tạo đơn, PUT cập nhật toàn bộ, DELETE, PATCH tăng số lượng — cái nào idempotent tự nhiên?
SELECT * FROM (VALUES ('GET','có'),('PUT','có (đặt giá trị tuyệt đối)'),('DELETE','có (xóa lần hai vẫn kết quả "không còn")'),('POST tạo','KHÔNG: cần khóa idempotency'),('PATCH cộng dồn','KHÔNG')) t(phuong_thuc, idempotent);

-- Ví dụ 2:
-- Tạo bảng idem(khoa, user_id, hash_yeu_cau, trang_thai, phan_hoi, tao_luc) với PK (user_id, khoa).
CREATE TABLE idem (user_id int NOT NULL, khoa text NOT NULL, hash_yeu_cau text NOT NULL, trang_thai text NOT NULL DEFAULT 'dang_xu_ly' CHECK (trang_thai IN ('dang_xu_ly','xong')), phan_hoi jsonb, tao_luc timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (user_id, khoa));
-- Giải thích: Khóa nên có phạm vi theo người dùng để không đụng nhau giữa các client.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Bước 1 của request: cố chiếm khóa bằng INSERT ... ON CONFLICT DO NOTHING RETURNING.
-- TODO


-- Bài 2.2
-- Request lặp lại cùng khóa: không chiếm được, đọc trạng thái hiện có.
-- TODO


-- Bài 2.3
-- Bước 2: xử lý nghiệp vụ và lưu phản hồi, đánh dấu xong, trong CÙNG transaction.
-- TODO


-- Bài 2.4
-- Request lặp lại sau khi xong: trả lại đúng phản hồi đã lưu.
-- TODO


-- Bài 2.5
-- Cùng khóa nhưng payload khác: phát hiện bằng so sánh hash.
-- TODO


-- Bài 2.6
-- Request đang xử lý (chưa xong) mà client retry: trả 409 hay chờ? Viết truy vấn nhận biết.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Khóa mồ côi: request chết giữa chừng, khóa kẹt ở dang_xu_ly. Viết truy vấn tìm khóa kẹt quá 5 phút.
-- TODO


-- Bài 3.2
-- Chiếm lại khóa kẹt bằng UPDATE có điều kiện thời gian (lease).
-- TODO


-- Bài 3.3
-- Tính idempotent tự nhiên bằng business key: UNIQUE (user_id, ma_don_ngoai) để chống tạo trùng.
-- TODO


-- Bài 3.4
-- Trừ kho idempotent: đặt hàng có khóa → chỉ trừ một lần dù request lặp.
-- TODO


-- Bài 3.5
-- Hết hạn khóa: DELETE các khóa xong cũ hơn 24 giờ. Vì sao không giữ vĩnh viễn?
-- TODO


-- Bài 3.6
-- Index hỗ trợ dọn dẹp khóa cũ: thêm index theo tao_luc và EXPLAIN.
-- TODO


-- Bài 3.7
-- Kết quả đúng với mọi lần gửi: dùng CTE trả về dòng mới hoặc dòng đã có (không bao giờ rỗng).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Hai request cùng khóa đến cùng lúc: HAI PHIÊN, mô tả điều gì xảy ra với B.
-- TODO


-- Bài 4.2
-- Đưa phần chiếm khóa và nghiệp vụ vào hàm tao_don(user, khoa, hash, tong) trả về phản hồi cuối cùng.
-- TODO


-- Bài 4.3
-- Retry phía client: vẽ lịch backoff mũ có jitter cho 5 lần thử bằng SQL.
-- TODO


-- Bài 4.4
-- Mô hình at-least-once + idempotent consumer: bảng đã xử lý sự kiện với PK (event_id), kiểm chứng xử lý hai lần chỉ có hiệu lực một.
-- TODO


-- Bài 4.5
-- Thiết kế phản hồi cho từng tình huống: bảng quyết định (lần đầu, lặp xong, lặp đang xử lý, payload khác).
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: kiểm tra khóa bằng SELECT rồi INSERT riêng có an toàn khi đồng thời không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: lưu khóa idempotency ngoài transaction nghiệp vụ gây hại gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: ON CONFLICT DO NOTHING với index unique partial cần mô tả điều kiện như thế nào?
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
-- Sửa: INSERT INTO idem ... ON CONFLICT (khoa) DO NOTHING (khoa không phải khóa duy nhất của bảng).
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế endpoint POST /adoptions của CatHub: header Idempotency-Key, bảng, truy vấn xử lý, các mã HTTP, thời gian giữ khóa. Viết DDL + SQL chính.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Idempotent API: khóa idempotency, trạng thái xử lý, retry và xung đột" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Thiết kế endpoint an toàn khi client retry.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
