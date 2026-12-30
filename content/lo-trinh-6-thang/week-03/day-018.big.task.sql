-- =====================================================================
-- LAB NGÀY 018 — OPTIMISTIC CONCURRENCY: CỘT VERSION VÀ KIỂM TRA LÚC UPDATE
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đề xuất API response khi dữ liệu đã bị người khác cập nhật.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Làm trong schema lab. Mô phỏng hai người cùng sửa một hồ sơ mèo bằng cột version.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS meo, ton_kho;
CREATE TABLE meo (id int PRIMARY KEY, ten text NOT NULL, mo_ta text, version int NOT NULL DEFAULT 1, cap_nhat timestamptz NOT NULL DEFAULT now());
INSERT INTO meo (id, ten, mo_ta) VALUES (1,'Mimi','hien'),(2,'Luna','nghich');
CREATE TABLE ton_kho (id int PRIMARY KEY, sl int NOT NULL CHECK (sl >= 0));
INSERT INTO ton_kho VALUES (1, 5);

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
-- Đọc hồ sơ mèo id = 1, ghi nhớ version.
SELECT id, ten, mo_ta, version FROM meo WHERE id = 1;

-- Ví dụ 2:
-- Cập nhật mô tả chỉ khi version vẫn = 1, đồng thời tăng version. Xem số dòng bị ảnh hưởng.
UPDATE meo SET mo_ta = 'rat hien', version = version + 1, cap_nhat = now() WHERE id = 1 AND version = 1;
SELECT id, mo_ta, version FROM meo WHERE id = 1;
-- Giải thích: Câu lệnh trả "UPDATE 1" khi thành công.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (20 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Mô phỏng người dùng B giữ version cũ (1) và sửa sau đó. Chuyện gì xảy ra?
-- TODO


-- Bài 2.2
-- Dùng RETURNING để lấy version mới sau khi cập nhật thành công.
-- TODO


-- Bài 2.3
-- Phân biệt "không tìm thấy" và "xung đột version" bằng một truy vấn kiểm tra sau khi UPDATE trả 0 dòng.
-- TODO


-- Bài 2.4
-- Dùng cột cap_nhat (timestamp) làm token thay cho version. Nêu nhược điểm.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Dùng xmin (cột hệ thống) làm version miễn phí: SELECT xmin, * và so sánh.
-- TODO


-- Bài 3.2
-- Trigger tự tăng version trên mọi UPDATE để ứng dụng không quên.
-- TODO


-- Bài 3.3
-- Hàm cap_nhat_meo(id, ten_moi, ver) trả về true/false theo version.
-- TODO


-- Bài 3.4
-- Giảm tồn kho an toàn: UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 AND sl > 0, kiểm tra số dòng.
-- TODO


-- Bài 3.5
-- Giảm tồn kho 6 lần liên tiếp: lần cuối trả gì? Thử.
-- TODO


-- Bài 3.6
-- Pessimistic vs optimistic: so sánh bằng bảng ưu/nhược trong một truy vấn VALUES.
-- TODO


-- Bài 3.7
-- ETag HTTP: sinh ETag từ id và version để trả về client, kiểm tra If-Match.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Hợp nhất xung đột: khi version lệch, trả cả bản mới nhất để người dùng chọn. Viết truy vấn lấy bản hiện tại.
-- TODO


-- Bài 4.2
-- Optimistic với nhiều cột: chỉ cập nhật cột thay đổi, version là của cả dòng. Viết UPDATE động (COALESCE) giữ nguyên cột NULL.
-- TODO


-- Bài 4.3
-- Đo xung đột: mô phỏng 1000 lần cập nhật ngẫu nhiên với 5% dùng version cũ, đếm số thất bại.
-- TODO


-- Bài 4.4
-- Idempotent + optimistic: kết hợp UNIQUE (request_id) để một yêu cầu chỉ áp dụng một lần.
-- TODO


-- Bài 4.5
-- UPSERT với version: INSERT ... ON CONFLICT (id) DO UPDATE ... WHERE meo.version = EXCLUDED.version.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: nếu ứng dụng quên tăng version thì lần sau chuyện gì xảy ra?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: version int tràn sau bao nhiêu lần update? Kiểu dữ liệu nên dùng?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: SELECT rồi UPDATE theo version trong READ COMMITTED có an toàn không nếu quên điều kiện version?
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
-- Sửa: UPDATE meo SET version = version + 1 WHERE id = 1 AND version = '1' (so sánh sai kiểu).
-- TODO


-- Bài 6.2
-- Sửa: UPDATE ton_kho SET sl = sl - 1 WHERE id = 1 khi sl = 0 gây lỗi CHECK. Viết lại để trả 0 dòng thay vì lỗi.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế PUT /cats/{id} cho CatHub: bắt buộc header If-Match: version. Viết câu SQL UPDATE có kiểm tra version, trả version mới hoặc 0 dòng, và mô tả mã HTTP 200/404/409/412.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Optimistic concurrency: cột version và kiểm tra lúc UPDATE" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Đề xuất API response khi dữ liệu đã bị người khác cập nhật.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
