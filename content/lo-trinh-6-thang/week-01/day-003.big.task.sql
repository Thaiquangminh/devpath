-- =====================================================================
-- LAB NGÀY 003 — JOIN, GROUP BY, HAVING VÀ HÀM TỔNG HỢP
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Đầu ra theo lộ trình: Viết 5 truy vấn báo cáo có giải thích kết quả.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
--
-- LƯU Ý: Chú ý nhân bản dòng khi JOIN và COUNT(*) khác COUNT(cột). Trong TPC-H, customer có c_custkey chia hết cho 3 KHÔNG có đơn hàng (tiện cho LEFT JOIN).
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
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
-- INNER JOIN nation với region: n_name và r_name của tất cả 25 quốc gia.
SELECT n.n_name, r.r_name FROM nation n JOIN region r ON r.r_regionkey = n.n_regionkey ORDER BY r.r_name, n.n_name;

-- Ví dụ 2:
-- Đếm số quốc gia trong từng vùng (hiển thị tên vùng).
SELECT r.r_name, count(*) AS so_quoc_gia FROM region r JOIN nation n ON n.n_regionkey = r.r_regionkey GROUP BY r.r_name ORDER BY 2 DESC;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Tổng hợp toàn bảng: COUNT(*), SUM(o_totalprice), AVG(o_totalprice), MIN, MAX trên orders.
-- TODO


-- Bài 2.2
-- Mỗi customer thuộc nước nào: c_name, n_name (10 dòng).
-- TODO


-- Bài 2.3
-- Số customer theo từng phân khúc c_mktsegment.
-- TODO


-- Bài 2.4
-- Số đơn hàng theo từng o_orderstatus.
-- TODO


-- Bài 2.5
-- Tổng o_totalprice theo năm (EXTRACT YEAR). Sắp xếp theo năm.
-- TODO


-- Bài 2.6
-- Số lượng trung bình l_quantity và tổng l_extendedprice theo l_shipmode.
-- TODO


-- Bài 2.7
-- Tên customer kèm số đơn hàng của họ, chỉ customer CÓ đơn (INNER JOIN). 10 dòng đầu theo số đơn giảm dần.
-- TODO


-- Bài 2.8
-- Mỗi đơn hàng có bao nhiêu dòng lineitem? Lấy 10 đơn có nhiều dòng nhất.
-- TODO


-- Bài 2.9
-- Nhà cung cấp theo quốc gia: số supplier mỗi nation (tên nation).
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- LEFT JOIN: liệt kê customer KHÔNG có đơn hàng nào (dùng LEFT JOIN ... IS NULL). Đếm.
-- TODO


-- Bài 3.2
-- Số đơn của MỌI customer (kể cả chưa có đơn). Hiển thị 10 customer, đơn nhiều nhất trước. Dùng COUNT(o.o_orderkey).
-- TODO


-- Bài 3.3
-- Giữ chỉ các customer có từ 15 đơn trở lên (HAVING).
-- TODO


-- Bài 3.4
-- Doanh thu theo vùng (region): SUM(l_extendedprice*(1-l_discount)) join lineitem -> orders -> customer -> nation -> region.
-- TODO


-- Bài 3.5
-- Doanh thu theo năm đặt hàng và l_shipmode: dòng = (năm, shipmode), cột = doanh thu. Sắp theo năm, doanh thu giảm dần.
-- TODO


-- Bài 3.6
-- Tên part và nhà cung cấp cung ứng nó: join part -> partsupp -> supplier cho 10 dòng.
-- TODO


-- Bài 3.7
-- Mỗi supplier cung ứng bao nhiêu part (partsupp)? Top 10.
-- TODO


-- Bài 3.8
-- Tổng giá trị tồn kho (ps_availqty * ps_supplycost) mỗi nation của supplier. Top 5.
-- TODO


-- Bài 3.9
-- Số đơn và tổng tiền mỗi phân khúc khách hàng trong năm 1996.
-- TODO


-- Bài 3.10
-- Tỷ lệ phần trăm dòng lineitem bị trả (l_returnflag = R): dùng COUNT FILTER hoặc SUM(CASE).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Top 10 customer có tổng chi tiêu o_totalprice lớn nhất cùng tên nước (join customer, orders, nation).
-- TODO


-- Bài 4.2
-- Với mỗi nation, số customer, số đơn và tổng tiền (một truy vấn). Chú ý không nhân bản: đếm DISTINCT customer.
-- TODO


-- Bài 4.3
-- Các part có giá bán lẻ cao nhất mỗi p_brand (không dùng window): với mỗi brand, MAX(p_retailprice).
-- TODO


-- Bài 4.4
-- Các supplier có s_acctbal cao hơn s_acctbal trung bình của CÙNG nation (dùng join với bảng tổng hợp).
-- TODO


-- Bài 4.5
-- Vùng nào có doanh thu 1997 lớn hơn 1996? Hiển thị hai cột năm bằng SUM FILTER.
-- TODO


-- Bài 4.6
-- Supplier và customer cùng nước: đếm số cặp (s,c) mỗi nation (JOIN theo nationkey). Lưu ý số cặp lớn do tích.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: COUNT(*) và COUNT(o.o_orderkey) cho customer không có đơn, sau LEFT JOIN và GROUP BY c_custkey. Chạy với c_custkey = 3.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Nhân bản dòng: tổng o_totalprice từ orders JOIN lineitem lớn hơn tổng thực. Chạy hai câu và so sánh, giải thích.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Cách sửa bài trước: tính tổng ở mức lineitem rồi join, hoặc dùng subquery. Viết lại để tổng đúng khi cần cả thông tin lineitem.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.4
-- Điều kiện đặt trong ON hay WHERE khác gì với LEFT JOIN? So sánh số dòng: customer LEFT JOIN orders ON ... AND o_orderstatus = F với WHERE o_orderstatus = F.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.5
-- AVG bỏ qua NULL: dự đoán AVG(x) với x = (10, NULL, 20) và SUM(x)/COUNT(*).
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
-- Sửa: SELECT c_mktsegment, c_name, count(*) FROM customer GROUP BY c_mktsegment
-- TODO


-- Bài 6.2
-- Sửa: SELECT o_orderstatus, count(*) FROM orders WHERE count(*) > 100 GROUP BY o_orderstatus
-- TODO


-- Bài 6.3
-- Sửa: SELECT c.c_name, o.o_orderkey FROM customer c JOIN orders o  (thiếu ON) chỉ lấy 5 dòng.
-- TODO


-- Bài 6.4
-- Sửa: câu hỏi "customer không có đơn" viết bằng JOIN: SELECT c_name FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderkey IS NULL
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (10 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo quý: doanh thu theo (năm, quý) cho 1995-1997. Cột: nam, quy, doanh_thu, so_don (đếm DISTINCT đơn).
-- TODO


-- Bài 7.2
-- Top 5 nước có nhiều customer chưa từng đặt đơn nhất.
-- TODO


-- Bài 7.3
-- Mỗi l_shipmode: tỷ lệ % dòng giao trễ (l_receiptdate > l_commitdate). Sắp giảm dần.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "JOIN, GROUP BY, HAVING và hàm tổng hợp" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết 5 truy vấn báo cáo có giải thích kết quả.
--    ...
