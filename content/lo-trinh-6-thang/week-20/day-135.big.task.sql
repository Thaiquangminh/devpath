-- =====================================================================
-- LAB NGÀY 135 — CASE CHAT REALTIME: DATA MODEL CONVERSATION, PARTICIPANT, MESSAGE, READ RECEIPT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: ERD + query chính.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Dựng schema chat và các truy vấn chính (hộp thư, lịch sử tin nhắn, số tin chưa đọc). Làm trong schema lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS tin_nhan, thanh_vien, hoi_thoai, tai_khoan CASCADE;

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
-- Bảng tai_khoan(id bigserial, ten, tao_luc) và hoi_thoai(id, loai: truc_tiep|nhom, ten NULL, tao_luc).
CREATE TABLE tai_khoan (id bigserial PRIMARY KEY, ten text NOT NULL);
CREATE TABLE hoi_thoai (id bigserial PRIMARY KEY, loai text NOT NULL CHECK (loai IN ('truc_tiep','nhom')), ten text, tao_luc timestamptz NOT NULL DEFAULT now());

-- Ví dụ 2:
-- Bảng thanh_vien(hoi_thoai_id, tai_khoan_id, vai_tro, doc_den_id) với PK ghép; doc_den_id là tin nhắn cuối cùng đã đọc.
CREATE TABLE thanh_vien (hoi_thoai_id bigint NOT NULL REFERENCES hoi_thoai(id) ON DELETE CASCADE, tai_khoan_id bigint NOT NULL REFERENCES tai_khoan(id), vai_tro text NOT NULL DEFAULT 'thanh_vien' CHECK (vai_tro IN ('chu','quan_tri','thanh_vien')), doc_den_id bigint NOT NULL DEFAULT 0, vao_luc timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (hoi_thoai_id, tai_khoan_id));
-- Giải thích: Read receipt dạng "đã đọc đến id N" gọn hơn một dòng mỗi tin nhắn mỗi người.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Bảng tin_nhan(id bigserial, hoi_thoai_id, nguoi_gui_id, noi_dung, tao_luc) và UNIQUE chống gửi trùng (nguoi_gui_id, ma_client).
-- TODO


-- Bài 2.2
-- Index cho lịch sử tin nhắn của hội thoại: (hoi_thoai_id, id DESC). Vì sao dùng id thay vì tao_luc để sắp xếp?
-- TODO


-- Bài 2.3
-- Index cho "hội thoại của tôi": thanh_vien theo (tai_khoan_id, hoi_thoai_id).
-- TODO


-- Bài 2.4
-- Dữ liệu mẫu: 5 tài khoản, 4 hội thoại, 20000 tin nhắn ngẫu nhiên.
-- TODO


-- Bài 2.5
-- Truy vấn 1: 30 tin mới nhất của hội thoại 1 (keyset). EXPLAIN.
-- TODO


-- Bài 2.6
-- Truy vấn 2: trang cũ hơn: 30 tin có id < 15000 của hội thoại 1.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Truy vấn 3: gửi tin nhắn (idempotent): INSERT ... ON CONFLICT (nguoi_gui_id, ma_client) DO NOTHING RETURNING id.
-- TODO


-- Bài 3.2
-- Truy vấn 4: kiểm tra người gửi là thành viên của hội thoại trước khi chèn (một câu).
-- TODO


-- Bài 3.3
-- Truy vấn 5: đánh dấu đã đọc đến tin id = 100 (chỉ tăng, không lùi).
-- TODO


-- Bài 3.4
-- Truy vấn 6: số tin chưa đọc mỗi hội thoại của tài khoản 1.
-- TODO


-- Bài 3.5
-- Truy vấn 7: hộp thư (inbox): hội thoại của tài khoản 1 kèm tin nhắn cuối cùng, sắp theo tin mới nhất.
-- TODO


-- Bài 3.6
-- Phi chuẩn hóa nhẹ: thêm hoi_thoai.tin_cuoi_id cập nhật qua trigger để inbox không cần LATERAL.
-- TODO


-- Bài 3.7
-- Hội thoại trực tiếp duy nhất: đảm bảo hai người chỉ có MỘT hội thoại trực tiếp. Đề xuất cột khóa cap_khoa.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Xóa tin nhắn kiểu "thu hồi": thêm cột thu_hoi_luc, và truy vấn lịch sử ẩn nội dung đã thu hồi.
-- TODO


-- Bài 4.2
-- Phân vùng bảng tin_nhan theo hash(hoi_thoai_id) để mở rộng. Tạo bảng phân vùng mẫu và nêu khi nào cần.
-- TODO


-- Bài 4.3
-- Ước lượng dung lượng: 10 triệu người, mỗi người 50 tin/ngày, 30 ngày. Tính số dòng và GB (dòng ~120 byte + index).
-- TODO


-- Bài 4.4
-- Tìm kiếm tin nhắn trong một hội thoại: dùng full-text search với tsvector và GIN (nêu lựa chọn).
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sắp xếp lịch sử theo tao_luc thay vì id có vấn đề gì khi hai tin cùng timestamp?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: lưu read receipt mỗi (tin nhắn × người) trong nhóm 1000 người tạo ra bao nhiêu dòng cho 1 triệu tin?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: gửi tin vào hội thoại không tồn tại sẽ gặp lỗi gì?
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
-- Sửa: UNIQUE (ma_client) toàn cục sẽ sai ở điểm nào? Viết khóa phạm vi đúng.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "query chính" của ứng dụng chat dưới dạng bảng: màn hình → SQL → index. Gồm: inbox, lịch sử, gửi tin, đánh dấu đã đọc, số chưa đọc.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Case chat realtime: data model conversation, participant, message, read receipt" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → ERD + query chính.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
