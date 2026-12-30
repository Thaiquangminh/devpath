-- =====================================================================
-- LAB NGÀY 137 — CHAT: LƯU TIN NHẮN, XÁC NHẬN GỬI, RETRY VÀ CHỐNG TRÙNG
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Sequence diagram gửi/nhận message.
-- Thời lượng gợi ý: ~2 giờ 15 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Mô phỏng đường đi của một tin nhắn: client gửi → server ghi DB → xác nhận → broadcast. Làm trong schema lab; các bài hai phiên ghi bằng comment.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS tin_nhan, outbox, trang_thai_giao CASCADE;
CREATE TABLE tin_nhan (id bigserial PRIMARY KEY, hoi_thoai_id bigint NOT NULL, nguoi_gui_id bigint NOT NULL, ma_client uuid NOT NULL, noi_dung text NOT NULL, trang_thai text NOT NULL DEFAULT 'da_luu' CHECK (trang_thai IN ('da_luu','da_giao','da_doc')), tao_luc timestamptz NOT NULL DEFAULT now(), UNIQUE (nguoi_gui_id, ma_client));
CREATE TABLE outbox (id bigserial PRIMARY KEY, tin_id bigint NOT NULL, kenh text NOT NULL, da_gui boolean NOT NULL DEFAULT false, tao_luc timestamptz NOT NULL DEFAULT now());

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
-- Vẽ các trạng thái của tin nhắn từ góc nhìn người gửi: đang gửi → đã lưu → đã giao → đã đọc. Dựng thành truy vấn VALUES.
SELECT * FROM (VALUES (1,'dang_gui','Client chưa nhận ack (chỉ ở client)'),(2,'da_luu','Server đã ghi DB và trả ack'),(3,'da_giao','Thiết bị người nhận đã nhận'),(4,'da_doc','Người nhận đã mở')) t(thu_tu, trang_thai, y_nghia);

-- Ví dụ 2:
-- Gửi tin lần đầu và nhận id.
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '11111111-0000-0000-0000-000000000001', 'chao') RETURNING id, trang_thai;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (20 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Client không nhận được ack (mạng đứt) và gửi lại cùng ma_client: tránh lưu trùng, vẫn trả id cũ.
-- TODO


-- Bài 2.2
-- Kiểm chứng không bị trùng sau 3 lần gửi.
-- TODO


-- Bài 2.3
-- Thứ tự tin nhắn trong hội thoại: dùng id (bigserial) hay thời gian client? Chạy ví dụ hai tin gửi lệch giờ.
-- TODO


-- Bài 2.4
-- Đồng bộ lại khi mất kết nối: client gửi last_id đã nhận, server trả các tin có id > last_id.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Outbox: ghi tin nhắn và sự kiện cần broadcast trong CÙNG transaction.
-- TODO


-- Bài 3.2
-- Publisher đọc outbox bằng SKIP LOCKED, gửi đi rồi đánh dấu da_gui.
-- TODO


-- Bài 3.3
-- Bên nhận dedupe: bảng da_nhan(tin_id) để bỏ qua sự kiện lặp.
-- TODO


-- Bài 3.4
-- Xác nhận đã giao: cập nhật trạng thái chỉ tiến, không lùi (da_luu → da_giao → da_doc).
-- TODO


-- Bài 3.5
-- Ép trạng thái chỉ tiến bằng bảng thứ tự: viết UPDATE dùng CASE để so sánh mức.
-- TODO


-- Bài 3.6
-- Độ trễ ghi: chèn 1000 tin trong 1 transaction và trong 1000 transaction. So sánh thời gian (clock_timestamp).
-- TODO


-- Bài 3.7
-- synchronous_commit: xem giá trị và nêu đánh đổi khi tắt cho tin nhắn ít quan trọng (typing indicator không lưu DB).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Tải đồng thời: hai thiết bị cùng người gửi gửi cùng ma_client (HAI PHIÊN). Kết quả?
-- TODO


-- Bài 4.2
-- Hạn chế tốc độ gửi (rate limit) bằng SQL: đếm tin của người gửi trong 10 giây gần nhất và từ chối nếu > 20.
-- TODO


-- Bài 4.3
-- Redis cho trạng thái tạm: liệt kê dữ liệu nên ở Redis và dữ liệu nên ở PostgreSQL (bảng VALUES).
-- TODO


-- Bài 4.4
-- LISTEN/NOTIFY của PostgreSQL: gửi thông báo khi có tin mới (mô tả và thử).
-- TODO


-- Bài 4.5
-- Bảng đệm để gửi thông báo đẩy (push) cho người offline: viết truy vấn tìm tin chưa giao quá 30 giây.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: gửi thành công nhưng ack bị mất rồi client hiển thị "gửi thất bại" và người dùng bấm gửi lại. Không có ma_client thì sao?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: broadcast TRƯỚC khi commit DB gây gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: gửi tin 5000 ký tự có bị chặn không nếu có CHECK độ dài 4000?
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
-- Sửa: INSERT thiếu cột bắt buộc ma_client.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Mô tả sequence gửi/nhận tin (client A → API → PostgreSQL → outbox → broker → WebSocket node → client B) thành bảng bước: ai làm gì, ghi vào đâu, nếu bước này lỗi thì sao.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Chat: lưu tin nhắn, xác nhận gửi, retry và chống trùng" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Sequence diagram gửi/nhận message.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
