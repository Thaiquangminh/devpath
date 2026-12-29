-- =====================================================================
-- LAB NGÀY 019 — IDEMPOTENCY: INSERT ON CONFLICT, KHÓA IDEMPOTENCY, RETRY AN TOÀN
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết flow chống tạo dữ liệu trùng khi client retry.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Làm trong schema lab. Mục tiêu: một yêu cầu gửi lại nhiều lần chỉ được áp dụng một lần.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS thanh_toan, khoa_idem, so_du, su_kien, dem_luot;
CREATE TABLE so_du (id int PRIMARY KEY, tien numeric NOT NULL DEFAULT 0);
INSERT INTO so_du VALUES (1, 0);
CREATE TABLE thanh_toan (id serial PRIMARY KEY, request_id text UNIQUE, so_tien numeric NOT NULL, tao_luc timestamptz DEFAULT now());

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
-- Chèn hai lần cùng một thanh toán (request_id = 'r1') bằng INSERT thường. Lần hai thế nào?
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r1', 100);
-- LỖI MONG ĐỢI: trùng request_id
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r1', 100);
-- Giải thích: Ràng buộc UNIQUE là nền tảng của idempotency.

-- Ví dụ 2:
-- Lặp lại với ON CONFLICT DO NOTHING và kiểm tra số dòng.
INSERT INTO thanh_toan (request_id, so_tien) VALUES ('r1', 100) ON CONFLICT (request_id) DO NOTHING;
SELECT count(*) FROM thanh_toan WHERE request_id = 'r1';
-- Giải thích: Không lỗi, không chèn thêm.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- ON CONFLICT DO NOTHING RETURNING: làm sao biết lần chèn này mới hay đã tồn tại?
-- TODO


-- Bài 2.2
-- Đảm bảo luôn trả về kết quả dù là mới hay cũ: dùng CTE kết hợp UNION ALL.
-- TODO


-- Bài 2.3
-- ON CONFLICT DO UPDATE: đếm lượt xem trang, tăng bộ đếm nếu đã có.
-- TODO


-- Bài 2.4
-- EXCLUDED là gì? Viết UPSERT dùng EXCLUDED.luot.
-- TODO


-- Bài 2.5
-- Idempotent tự nhiên: UPDATE so_du SET tien = 100 (đặt giá trị) và UPDATE so_du SET tien = tien + 100. Cái nào idempotent?
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Bảng khoa_idem(khoa PK, phan_hoi jsonb, tao_luc): lưu phản hồi lần đầu để trả lại khi client gửi lại.
-- TODO


-- Bài 3.2
-- Thanh toán + idempotency trong cùng transaction: chèn khóa, nếu mới thì cộng tiền, nếu đã có thì bỏ qua.
-- TODO


-- Bài 3.3
-- Hết hạn khóa idempotency: xóa các khóa cũ hơn 24 giờ (viết câu DELETE).
-- TODO


-- Bài 3.4
-- Phát hiện cùng khóa nhưng payload khác: lưu hash của nội dung và so sánh.
-- TODO


-- Bài 3.5
-- Xử lý sự kiện (consumer) idempotent: bảng su_kien_da_xu_ly(event_id PK), chỉ xử lý nếu chèn mới thành công.
-- TODO


-- Bài 3.6
-- Số dòng bị ảnh hưởng của upsert: dùng GET DIAGNOSTICS hoặc RETURNING (xmax = 0) để phân biệt INSERT và UPDATE.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- MERGE (PG 15+): đồng bộ bảng dem_luot từ nguồn tạm, cập nhật nếu có, chèn nếu chưa.
-- TODO


-- Bài 4.2
-- Retry an toàn với backoff: viết truy vấn sinh lịch chờ 1s, 2s, 4s, 8s có jitter ngẫu nhiên ±20%.
-- TODO


-- Bài 4.3
-- Outbox pattern: ghi thay đổi và sự kiện cần gửi trong CÙNG một transaction vào bảng outbox.
-- TODO


-- Bài 4.4
-- Worker đọc outbox bằng SKIP LOCKED và đánh dấu da_gui sau khi gửi.
-- TODO


-- Bài 4.5
-- Xử lý đồng thời: hai request cùng khóa đến cùng lúc thì UNIQUE xử lý ra sao? Mô tả HAI PHIÊN bằng comment.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: kiểu "SELECT kiểm tra rồi INSERT" có an toàn khi hai request đồng thời không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: ON CONFLICT DO NOTHING làm tăng sequence không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: ON CONFLICT DO UPDATE cập nhật hai lần cùng một dòng trong một câu lệnh có lỗi không?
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
-- Sửa: INSERT ... ON CONFLICT DO NOTHING không có UNIQUE/PK trên cột đang kiểm tra.
-- TODO


-- Bài 6.2
-- Sửa: cộng tiền hai lần do client retry — thêm khóa idempotency để chặn.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế API POST /adoptions của CatHub với header Idempotency-Key: viết DDL (bảng khóa + bảng đơn), câu lệnh xử lý trong một transaction, và quy tắc khi khóa đã tồn tại.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Idempotency: INSERT ON CONFLICT, khóa idempotency, retry an toàn" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết flow chống tạo dữ liệu trùng khi client retry.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
