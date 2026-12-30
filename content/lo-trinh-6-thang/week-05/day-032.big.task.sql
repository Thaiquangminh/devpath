-- =====================================================================
-- LAB NGÀY 032 — TỐI ƯU TRUY VẤN: VIẾT LẠI, GIẢM CỘT, KIỂM TRA INDEX, ĐO TRƯỚC/SAU
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đo lại cùng kịch bản trước/sau.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Mỗi bài: chạy bản "chậm" và bản "tối ưu", ghi Execution Time và Buffers của cả hai. Làm trên bản sao lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer, lab.lineitem, lab.part;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
CREATE TABLE lab.lineitem AS SELECT * FROM public.lineitem;
CREATE TABLE lab.part AS SELECT * FROM public.part;
ANALYZE lab.orders; ANALYZE lab.customer; ANALYZE lab.lineitem; ANALYZE lab.part;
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
-- Quy trình tối ưu 5 bước: viết thành một truy vấn VALUES (đo, đọc plan, đoán nguyên nhân, sửa một thứ, đo lại).
SELECT * FROM (VALUES (1,'Đo baseline (EXPLAIN ANALYZE, BUFFERS)'),(2,'Đọc plan: nút tốn nhất, rows ước lượng vs thực'),(3,'Đoán nguyên nhân (index, viết lại, thống kê)'),(4,'Sửa MỘT thứ'),(5,'Đo lại và ghi lại')) t(buoc, viec);

-- Ví dụ 2:
-- Baseline: truy vấn top 10 khách theo tổng tiền năm 1996. Ghi Execution Time.
EXPLAIN (ANALYZE, BUFFERS) SELECT c.c_name, sum(o.o_totalprice) t FROM lab.customer c JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01' GROUP BY c.c_name ORDER BY t DESC LIMIT 10;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- SELECT * so với chọn cột: so sánh lượng dữ liệu đọc (Buffers) khi lấy 50000 đơn.
-- TODO


-- Bài 2.2
-- Thêm index cho điều kiện lọc ngày của baseline và đo lại.
-- TODO


-- Bài 2.3
-- Hàm bọc cột: viết lại WHERE date_trunc('month', o_orderdate) = '1996-03-01' thành dạng khoảng và so sánh plan.
-- TODO


-- Bài 2.4
-- DISTINCT thừa: tìm khách có đơn bằng JOIN + DISTINCT so với EXISTS.
-- TODO


-- Bài 2.5
-- OR trên hai cột khác nhau: viết lại bằng UNION ALL (nhớ loại trùng).
-- TODO


-- Bài 2.6
-- count(*) toàn bảng: so sánh với ước lượng nhanh từ pg_class.reltuples. Khi nào chấp nhận ước lượng?
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Subquery tương quan trong SELECT: tổng tiền mỗi khách. Viết lại bằng JOIN + GROUP BY và so sánh.
-- TODO


-- Bài 3.2
-- Top N mỗi nhóm: 3 đơn lớn nhất mỗi khách (khách <= 100) bằng window và bằng LATERAL.
-- TODO


-- Bài 3.3
-- Join nhiều bảng: thứ tự join có quan trọng không? Thử join_collapse_limit = 1 với thứ tự viết khác nhau.
-- TODO


-- Bài 3.4
-- Sort lớn: thêm LIMIT hoặc index khớp ORDER BY. Đo trước/sau cho ORDER BY o_totalprice DESC LIMIT 20.
-- TODO


-- Bài 3.5
-- Thống kê lệch: ANALYZE rồi so sánh rows ước lượng của WHERE o_orderstatus = 'P'.
-- TODO


-- Bài 3.6
-- Cập nhật hàng loạt: chia lô 10000 dòng thay vì một UPDATE khổng lồ (viết mẫu lô).
-- TODO


-- Bài 3.7
-- Xóa hàng loạt tương tự: xóa theo lô các đơn cũ hơn 1992-03-01 (xem số dòng ảnh hưởng).
-- TODO


-- Bài 3.8
-- Dùng EXISTS/anti-join thay NOT IN cho khách chưa mua hàng và đo.
-- TODO


-- Bài 3.9
-- Giảm kích thước dòng: tính trung bình byte của o_comment và đề xuất tách cột lớn.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Phát hiện câu truy vấn đáng tối ưu nhất: nếu có pg_stat_statements, sắp xếp theo total_exec_time; nếu không, nêu cách bật.
-- TODO


-- Bài 4.2
-- Materialized view cho báo cáo nặng: doanh thu theo tháng, REFRESH CONCURRENTLY cần index unique.
-- TODO


-- Bài 4.3
-- Bảng tổng hợp tăng dần (summary table) cập nhật bằng UPSERT thay vì tính lại: mô tả bằng ví dụ.
-- TODO


-- Bài 4.4
-- Pagination keyset thay OFFSET đã học: đo OFFSET 300000 so với keyset (nhắc lại và so sánh số).
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: thêm index luôn làm truy vấn nhanh hơn? Thử index trên cột ít chọn lọc và đo.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: tối ưu sớm. Truy vấn chạy 2 ms và gọi 10 lần/ngày có đáng tối ưu không? Tính tổng thời gian.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: kết quả khác nhau giữa lần chạy đầu và các lần sau (cache nóng/lạnh). Chạy cùng truy vấn 3 lần và so Buffers.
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
-- Sửa: SELECT o_custkey, o_orderkey, count(*) FROM lab.orders GROUP BY o_custkey (thiếu cột trong GROUP BY).
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo tối ưu: chọn 3 truy vấn chậm nhất của bạn, mỗi truy vấn ghi: thời gian trước, nguyên nhân, thay đổi, thời gian sau. Dựng bảng kết quả bằng VALUES (điền số đo thật của bạn).
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Tối ưu truy vấn: viết lại, giảm cột, kiểm tra index, đo trước/sau" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Đo lại cùng kịch bản trước/sau.
--    ...


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
