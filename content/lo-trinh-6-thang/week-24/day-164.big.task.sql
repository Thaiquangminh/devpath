-- =====================================================================
-- LAB NGÀY 164 — CAPSTONE CATHUB: REVIEW SCHEMA, CONSTRAINT, INDEX, MIGRATION, SEED DỮ LIỆU TEST
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Schema review checklist.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Dựng schema CatHub hoàn chỉnh trong schema lab, kiểm tra bằng truy vấn catalog, seed dữ liệu và viết checklist review. Mọi bài đều chạy được.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS yeu_cau_nhan_nuoi, nhat_ky_suc_khoe, meo, trung_tam, nguoi_dung, schema_migrations CASCADE;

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
-- Tạo nguoi_dung và trung_tam (nơi nuôi mèo) với khóa, NOT NULL và UNIQUE phù hợp.
CREATE TABLE nguoi_dung (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, email text NOT NULL, ten text NOT NULL, vai_tro text NOT NULL DEFAULT 'nguoi_nhan' CHECK (vai_tro IN ('nguoi_nhan','nhan_vien','admin')), tao_luc timestamptz NOT NULL DEFAULT now(), xoa_luc timestamptz);
CREATE UNIQUE INDEX ux_nguoi_dung_email ON nguoi_dung (lower(email)) WHERE xoa_luc IS NULL;
CREATE TABLE trung_tam (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ten text NOT NULL UNIQUE, thanh_pho text NOT NULL);

-- Ví dụ 2:
-- Tạo bảng meo: tên, tuổi (tháng) >= 0, trạng thái, trung tâm, version cho optimistic concurrency.
CREATE TABLE meo (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, trung_tam_id bigint NOT NULL REFERENCES trung_tam(id), ten text NOT NULL, tuoi_thang int CHECK (tuoi_thang >= 0), trang_thai text NOT NULL DEFAULT 'available' CHECK (trang_thai IN ('available','pending','adopted','khong_nhan')), version int NOT NULL DEFAULT 1, tao_luc timestamptz NOT NULL DEFAULT now());


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (35 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Tạo yeu_cau_nhan_nuoi: user, meo, trạng thái, UNIQUE một yêu cầu pending cho mỗi (user, mèo), và tối đa một yêu cầu approved cho mỗi mèo.
-- TODO


-- Bài 2.2
-- Index cho khóa ngoại và truy vấn chính.
-- TODO


-- Bài 2.3
-- Bảng nhật ký sức khỏe (nhat_ky_suc_khoe): nhiều dòng mỗi mèo, ngày khám, ghi chú; ON DELETE CASCADE theo mèo.
-- TODO


-- Bài 2.4
-- Seed dữ liệu test: 3 trung tâm, 200 người dùng, 1000 mèo, 500 yêu cầu (đa dạng trạng thái, không vi phạm ràng buộc).
-- TODO


-- Bài 2.5
-- Kiểm tra tính nhất quán của seed: mèo adopted phải có đúng một yêu cầu approved? Tìm các mèo vi phạm quy tắc đó (cố ý để ra danh sách).
-- TODO


-- Bài 2.6
-- Review: mọi bảng có khóa chính chưa? Truy vấn tìm bảng thiếu PK.
-- TODO


-- Bài 2.7
-- Review: mọi khóa ngoại có index phủ cột tham chiếu chưa?
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Review: liệt kê cột nên có NOT NULL nhưng đang nullable (ngoài các cột cố ý nullable).
-- TODO


-- Bài 3.2
-- Review: kiểm tra mọi cột trạng thái đều có CHECK.
-- TODO


-- Bài 3.3
-- Truy vấn hot path 1: danh sách mèo available của một trung tâm (keyset). EXPLAIN dùng index nào?
-- TODO


-- Bài 3.4
-- Truy vấn hot path 2: lịch sử yêu cầu của một người dùng, mới nhất trước. EXPLAIN.
-- TODO


-- Bài 3.5
-- Nghiệp vụ nhận nuôi trong một transaction: tạo yêu cầu idempotent → phê duyệt → đánh dấu mèo, tránh hai người cùng nhận một mèo.
-- TODO


-- Bài 3.6
-- Phê duyệt: chuyển yêu cầu sang approved và mèo sang adopted cùng lúc; partial unique index chặn approved thứ hai.
-- TODO


-- Bài 3.7
-- Thử vi phạm: tạo yêu cầu approved thứ hai cho cùng mèo (ràng buộc nên chặn).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Bảng schema_migrations và một migration mẫu idempotent (thêm cột mo_ta cho meo).
-- TODO


-- Bài 4.2
-- Kiểm tra migration trên bản sao dữ liệu lớn: sinh 500000 mèo bổ sung và đo thời gian ALTER thêm cột có default.
-- TODO


-- Bài 4.3
-- Xuất danh sách ràng buộc dạng DDL để đưa vào tài liệu review: pg_get_constraintdef và pg_get_indexdef.
-- TODO


-- Bài 4.4
-- Kiểm thử hai người cùng nhận một mèo (HAI PHIÊN) mô tả bằng comment và kết quả mong đợi.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: xóa người dùng đang có yêu cầu nhận nuôi bị gì (FK không CASCADE)?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: hai tài khoản email khác hoa/thường (A@x.com và a@x.com) có chèn được không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: tuổi âm hoặc trạng thái lạ có bị chặn không?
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
-- Sửa: seed bị lỗi vì chèn yêu cầu cho meo_id không tồn tại. Viết lại dùng SELECT từ bảng meo.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "Schema review checklist" của CatHub thành bảng: hạng mục, truy vấn kiểm tra, kết quả mong đợi (tối thiểu 10 hạng mục: PK, FK index, NOT NULL, CHECK trạng thái, unique nghiệp vụ, soft delete, timestamp, migration idempotent, seed, quyền).
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Capstone CatHub: review schema, constraint, index, migration, seed dữ liệu test" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Schema review checklist.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
