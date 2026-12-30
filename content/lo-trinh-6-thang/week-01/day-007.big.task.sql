-- =====================================================================
-- LAB NGÀY 007 — ÔN TẬP TUẦN 1: TỔNG HỢP SQL VÀ THIẾT KẾ
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Ghi lại lỗi sai và 3 câu hỏi cần tìm hiểu.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: LÀM KHÔNG XEM TÀI LIỆU, hẹn giờ 90 phút. Chấm theo đáp án rồi ghi lại lỗi sai và 3 câu hỏi cần tìm hiểu.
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
-- Thiết kế 3 bảng hệ thống khóa học: sinh_vien (id, ten, email duy nhất), khoa_hoc (id, tieu_de, so_tin_chi > 0), dang_ky (sinh vien + khóa học + diem 0..10, không đăng ký trùng).
CREATE TABLE sinh_vien (id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ten text NOT NULL, email text NOT NULL UNIQUE);
CREATE TABLE khoa_hoc (id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY, tieu_de text NOT NULL, so_tin_chi int NOT NULL CHECK (so_tin_chi > 0));
CREATE TABLE dang_ky (sv_id int NOT NULL REFERENCES sinh_vien(id), kh_id int NOT NULL REFERENCES khoa_hoc(id), diem numeric(4,2) CHECK (diem BETWEEN 0 AND 10), PRIMARY KEY (sv_id, kh_id));

-- Ví dụ 2:
-- Chèn dữ liệu mẫu: 4 sinh viên, 3 khóa học, 6 đăng ký (một số diem NULL).
INSERT INTO sinh_vien (ten, email) VALUES ('An','an@x'),('Bình','b@x'),('Chi','c@x'),('Dũng','d@x');
INSERT INTO khoa_hoc (tieu_de, so_tin_chi) VALUES ('SQL',3),('Kiến trúc',4),('Cloud',2);
INSERT INTO dang_ky (sv_id, kh_id, diem) VALUES (1,1,9),(1,2,7.5),(2,1,6),(2,3,NULL),(3,2,8),(3,3,5);


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Sinh viên nào chưa đăng ký khóa nào? (LEFT JOIN ... IS NULL)
-- TODO


-- Bài 2.2
-- Số sinh viên và điểm trung bình mỗi khóa học (kể cả khóa chưa ai đăng ký).
-- TODO


-- Bài 2.3
-- Khóa học có từ 2 sinh viên trở lên.
-- TODO


-- Bài 2.4
-- [TPC-H] 10 đơn hàng lớn nhất năm 1996: o_orderkey, o_totalprice.
-- TODO


-- Bài 2.5
-- [TPC-H] Số customer mỗi phân khúc, sắp xếp giảm dần.
-- TODO


-- Bài 2.6
-- [TPC-H] Tên nation và vùng của 10 supplier đầu tiên (theo s_suppkey).
-- TODO


-- Bài 2.7
-- [TPC-H] Tổng doanh thu (l_extendedprice*(1-l_discount)) toàn bộ lineitem.
-- TODO


-- Bài 2.8
-- [TPC-H] Số đơn theo từng o_orderpriority.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Sinh viên có điểm cao hơn điểm trung bình toàn bộ đăng ký (subquery).
-- TODO


-- Bài 3.2
-- Khóa học không ai đăng ký bằng NOT EXISTS (có thể rỗng).
-- TODO


-- Bài 3.3
-- CTE: top 2 khóa theo số sinh viên.
-- TODO


-- Bài 3.4
-- Tổng số tín chỉ đã đăng ký của từng sinh viên.
-- TODO


-- Bài 3.5
-- [TPC-H] Doanh thu theo năm đặt hàng.
-- TODO


-- Bài 3.6
-- [TPC-H] Customer chưa có đơn hàng nào (đếm).
-- TODO


-- Bài 3.7
-- [TPC-H] Top 5 nation theo số đơn hàng.
-- TODO


-- Bài 3.8
-- [TPC-H] l_shipmode có tỉ lệ giao trễ cao nhất (l_receiptdate > l_commitdate).
-- TODO


-- Bài 3.9
-- [TPC-H] Part có p_size lớn nhất và giá bán lẻ cao nhất trong nhóm size đó.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (15 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- [TPC-H] Customer có tổng chi tiêu lớn hơn trung bình tổng chi tiêu của customer cùng nation. Đếm.
-- TODO


-- Bài 4.2
-- [TPC-H] Mỗi năm, vùng nào có doanh thu cao nhất (dùng CTE + subquery max).
-- TODO


-- Bài 4.3
-- [TPC-H] Supplier có tổng giá trị tồn kho ps_availqty*ps_supplycost nằm trong top 5.
-- TODO


-- Bài 4.4
-- [TPC-H] Tỉ lệ % customer có ít nhất 1 đơn, theo từng phân khúc.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: AVG(diem) của khóa Cloud là bao nhiêu (có 1 điểm NULL và 1 điểm 5)?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- LỖI MONG ĐỢI: đăng ký trùng (1, 1) lần hai, và điểm 11.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- [TPC-H] Dự đoán: SELECT count(*) FROM orders WHERE o_orderdate BETWEEN '1995-01-01' AND '1995-12-31' có bằng đếm bằng >=/< không (cột date)?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.4
-- [TPC-H] Dự đoán số dòng: LEFT JOIN customer-orders có COUNT(*) khác COUNT(o_orderkey) bao nhiêu?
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
-- Sửa: SELECT c_mktsegment, avg(c_acctbal) FROM customer WHERE avg(c_acctbal) > 4000 GROUP BY c_mktsegment
-- TODO


-- Bài 6.2
-- Sửa: SELECT * FROM orders o JOIN customer c WHERE o.o_custkey = c.c_custkey LIMIT 5
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (10 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết báo cáo "Top 5 khách hàng của mỗi phân khúc" bằng subquery tương quan hoặc window (tự chọn). Cột: phân khúc, c_custkey, tổng chi tiêu.
-- TODO


-- Bài 7.2
-- Tự đánh giá: liệt kê 3 chủ đề SQL bạn còn lúng túng nhất sau tuần 1 (viết thành comment) và 3 câu hỏi cần tìm hiểu.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Ôn tập tuần 1: tổng hợp SQL và thiết kế" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Ghi lại lỗi sai và 3 câu hỏi cần tìm hiểu.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
