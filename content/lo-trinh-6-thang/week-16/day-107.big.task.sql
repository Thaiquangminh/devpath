-- =====================================================================
-- LAB NGÀY 107 — DATABASE MIGRATION AN TOÀN: EXPAND/CONTRACT, BACKFILL, INDEX CONCURRENTLY, ROLLBACK
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết quy trình deploy có migration an toàn.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Làm trên schema lab với bảng meo ~200 nghìn dòng. Mỗi bài ghi rõ: khóa nào được giữ, bao lâu, và cách rollback.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.meo, lab.chu;
CREATE TABLE lab.chu (id int PRIMARY KEY, ten text NOT NULL);
INSERT INTO lab.chu SELECT g, 'Chu ' || g FROM generate_series(1,1000) g;
CREATE TABLE lab.meo (id serial PRIMARY KEY, ten text NOT NULL, tuoi_thang int, chu_id int);
INSERT INTO lab.meo (ten, tuoi_thang, chu_id) SELECT 'Meo ' || g, (g % 120), (g % 1000) + 1 FROM generate_series(1,200000) g;
ANALYZE lab.meo;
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
-- Liệt kê bảng của schema hiện tại và số dòng ước lượng (để biết nguy cơ khóa lâu).
SELECT relname, reltuples::bigint FROM pg_class WHERE relnamespace = 'lab'::regnamespace AND relkind = 'r' ORDER BY 1;

-- Ví dụ 2:
-- Nguyên tắc: một migration an toàn phải có 4 thứ. Viết thành truy vấn VALUES.
SELECT * FROM (VALUES ('Tương thích ngược','Code cũ vẫn chạy trên schema mới'),('Khóa ngắn','Không giữ ACCESS EXCLUSIVE lâu'),('Có rollback','Biết cách quay lại'),('Đã thử trên bản sao dữ liệu thật','Đo thời gian trước')) t(yeu_to, y_nghia);


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (20 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Thêm cột nullable không default: có nhanh không? Đo thời gian bằng \timing hoặc EXPLAIN.
-- TODO


-- Bài 2.2
-- Thêm cột có DEFAULT hằng số (PG11+): có viết lại bảng không? Kiểm tra bằng pg_relation_filenode trước/sau.
-- TODO


-- Bài 2.3
-- Đổi kiểu cột (int → bigint): kiểm tra filenode có đổi (bảng bị viết lại) không.
-- TODO


-- Bài 2.4
-- Đổi tên cột chỉ đổi catalog nhưng phá code cũ. Thực hiện và mô tả nguy cơ khi deploy rolling.
-- TODO


-- Bài 2.5
-- Lock của ALTER TABLE: xem khóa được giữ trong transaction mở ALTER (rồi ROLLBACK).
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Expand/contract bước 1 (expand): thêm cột ten_moi, trigger ghi đồng thời, giữ cột cũ.
-- TODO


-- Bài 3.2
-- Bước 2: backfill theo lô 20000 dòng (mỗi lô một transaction). Viết một lô.
-- TODO


-- Bài 3.3
-- Kiểm chứng backfill: đếm dòng chưa đồng bộ.
-- TODO


-- Bài 3.4
-- Hoàn tất backfill bằng vòng lặp trong DO (mỗi vòng commit riêng nếu chạy bằng procedure; ở đây dùng vòng lặp đơn giản).
-- TODO


-- Bài 3.5
-- Bước 3: NOT NULL an toàn: thêm CHECK (ten_moi IS NOT NULL) NOT VALID, VALIDATE, rồi SET NOT NULL.
-- TODO


-- Bài 3.6
-- Thêm FOREIGN KEY không chặn: ADD CONSTRAINT ... NOT VALID rồi VALIDATE.
-- TODO


-- Bài 3.7
-- Tạo index không chặn ghi bằng CREATE INDEX CONCURRENTLY (không chạy trong transaction).
-- TODO


-- Bài 3.8
-- Kiểm tra index INVALID bị bỏ sót sau CONCURRENTLY thất bại.
-- TODO


-- Bài 3.9
-- lock_timeout cho migration: đặt 3 giây cho ALTER và mô tả quy trình thử lại.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Bước 4 (contract): bỏ trigger và cột cũ sau khi app đã chuyển hoàn toàn.
-- TODO


-- Bài 4.2
-- Rollback: viết kịch bản rollback cho mỗi bước ở trên (bằng comment hoặc truy vấn VALUES).
-- TODO


-- Bài 4.3
-- Đổi cột sang bigint không viết lại bảng dài: thêm cột bigint mới + trigger + backfill + hoán đổi (mô tả bằng SQL các bước chính).
-- TODO


-- Bài 4.4
-- Migration đồng thời với app đang chạy: thêm ENUM mới hay CHECK? So sánh khả năng thêm giá trị mới.
-- TODO


-- Bài 4.5
-- Bảng migration (lịch sử): tạo schema_migrations(version, ap_dung_luc) và ghi một bản.
-- TODO


-- Bài 4.6
-- Chạy migration idempotent: viết ADD COLUMN IF NOT EXISTS và CREATE INDEX IF NOT EXISTS, chạy hai lần không lỗi.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: CREATE INDEX CONCURRENTLY trong BEGIN...COMMIT có chạy được không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: thêm NOT NULL cột mới không default khi bảng có dữ liệu thì lỗi gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: DROP COLUMN có lấy lại dung lượng ngay không?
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
-- Sửa: ALTER TABLE meo ADD CONSTRAINT fk FOREIGN KEY (chu_id) REFERENCES chu(id) mà dữ liệu có chu_id mồ côi. Tìm dòng sai.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết quy trình deploy có migration an toàn cho CatHub (đổi tên cột cats.name → cats.display_name): liệt kê từng lần deploy (D1, D2, D3), SQL của mỗi lần, và điểm kiểm tra.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Database migration an toàn: expand/contract, backfill, index CONCURRENTLY, rollback" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết quy trình deploy có migration an toàn.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
