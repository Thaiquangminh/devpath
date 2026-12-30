-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 003 — JOIN, GROUP BY, HAVING VÀ HÀM TỔNG HỢP
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Đầu ra theo lộ trình: Viết 5 truy vấn báo cáo có giải thích kết quả.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
SELECT count(*), sum(o_totalprice), avg(o_totalprice), min(o_totalprice), max(o_totalprice) FROM orders;

-- Bài 2.2
-- Mỗi customer thuộc nước nào: c_name, n_name (10 dòng).
SELECT c.c_name, n.n_name FROM customer c JOIN nation n ON n.n_nationkey = c.c_nationkey LIMIT 10;

-- Bài 2.3
-- Số customer theo từng phân khúc c_mktsegment.
SELECT c_mktsegment, count(*) FROM customer GROUP BY c_mktsegment ORDER BY 2 DESC;

-- Bài 2.4
-- Số đơn hàng theo từng o_orderstatus.
SELECT o_orderstatus, count(*) FROM orders GROUP BY o_orderstatus ORDER BY 1;

-- Bài 2.5
-- Tổng o_totalprice theo năm (EXTRACT YEAR). Sắp xếp theo năm.
SELECT EXTRACT(YEAR FROM o_orderdate) AS nam, sum(o_totalprice) AS tong FROM orders GROUP BY 1 ORDER BY 1;

-- Bài 2.6
-- Số lượng trung bình l_quantity và tổng l_extendedprice theo l_shipmode.
SELECT l_shipmode, avg(l_quantity), sum(l_extendedprice) FROM lineitem GROUP BY l_shipmode ORDER BY 1;

-- Bài 2.7
-- Tên customer kèm số đơn hàng của họ, chỉ customer CÓ đơn (INNER JOIN). 10 dòng đầu theo số đơn giảm dần.
SELECT c.c_name, count(o.o_orderkey) AS so_don FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey GROUP BY c.c_custkey, c.c_name ORDER BY so_don DESC, c.c_custkey LIMIT 10;

-- Bài 2.8
-- Mỗi đơn hàng có bao nhiêu dòng lineitem? Lấy 10 đơn có nhiều dòng nhất.
SELECT l_orderkey, count(*) AS so_dong FROM lineitem GROUP BY l_orderkey ORDER BY so_dong DESC, l_orderkey LIMIT 10;

-- Bài 2.9
-- Nhà cung cấp theo quốc gia: số supplier mỗi nation (tên nation).
SELECT n.n_name, count(*) FROM supplier s JOIN nation n ON n.n_nationkey = s.s_nationkey GROUP BY n.n_name ORDER BY 2 DESC, 1;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- LEFT JOIN: liệt kê customer KHÔNG có đơn hàng nào (dùng LEFT JOIN ... IS NULL). Đếm.
SELECT count(*) FROM customer c LEFT JOIN orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderkey IS NULL;
-- Giải thích: Lọc IS NULL trên cột của bảng phải (khóa của bảng đó).

-- Bài 3.2
-- Số đơn của MỌI customer (kể cả chưa có đơn). Hiển thị 10 customer, đơn nhiều nhất trước. Dùng COUNT(o.o_orderkey).
SELECT c.c_custkey, count(o.o_orderkey) AS so_don FROM customer c LEFT JOIN orders o ON o.o_custkey = c.c_custkey GROUP BY c.c_custkey ORDER BY so_don DESC, c.c_custkey LIMIT 10;

-- Bài 3.3
-- Giữ chỉ các customer có từ 15 đơn trở lên (HAVING).
SELECT c.c_custkey, count(*) AS so_don FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey GROUP BY c.c_custkey HAVING count(*) >= 15 ORDER BY so_don DESC;

-- Bài 3.4
-- Doanh thu theo vùng (region): SUM(l_extendedprice*(1-l_discount)) join lineitem -> orders -> customer -> nation -> region.
SELECT r.r_name, sum(l.l_extendedprice*(1-l.l_discount)) AS doanh_thu
FROM lineitem l
JOIN orders o ON o.o_orderkey = l.l_orderkey
JOIN customer c ON c.c_custkey = o.o_custkey
JOIN nation n ON n.n_nationkey = c.c_nationkey
JOIN region r ON r.r_regionkey = n.n_regionkey
GROUP BY r.r_name ORDER BY doanh_thu DESC;

-- Bài 3.5
-- Doanh thu theo năm đặt hàng và l_shipmode: dòng = (năm, shipmode), cột = doanh thu. Sắp theo năm, doanh thu giảm dần.
SELECT EXTRACT(YEAR FROM o.o_orderdate) AS nam, l.l_shipmode, sum(l.l_extendedprice*(1-l.l_discount)) AS dt
FROM lineitem l JOIN orders o ON o.o_orderkey = l.l_orderkey
GROUP BY 1, 2 ORDER BY 1, dt DESC;

-- Bài 3.6
-- Tên part và nhà cung cấp cung ứng nó: join part -> partsupp -> supplier cho 10 dòng.
SELECT p.p_name, s.s_name, ps.ps_supplycost FROM part p JOIN partsupp ps ON ps.ps_partkey = p.p_partkey JOIN supplier s ON s.s_suppkey = ps.ps_suppkey LIMIT 10;

-- Bài 3.7
-- Mỗi supplier cung ứng bao nhiêu part (partsupp)? Top 10.
SELECT s.s_name, count(*) AS so_part FROM supplier s JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey GROUP BY s.s_suppkey, s.s_name ORDER BY so_part DESC, s.s_suppkey LIMIT 10;

-- Bài 3.8
-- Tổng giá trị tồn kho (ps_availqty * ps_supplycost) mỗi nation của supplier. Top 5.
SELECT n.n_name, sum(ps.ps_availqty * ps.ps_supplycost) AS gia_tri
FROM partsupp ps JOIN supplier s ON s.s_suppkey = ps.ps_suppkey JOIN nation n ON n.n_nationkey = s.s_nationkey
GROUP BY n.n_name ORDER BY gia_tri DESC LIMIT 5;

-- Bài 3.9
-- Số đơn và tổng tiền mỗi phân khúc khách hàng trong năm 1996.
SELECT c.c_mktsegment, count(*) AS so_don, sum(o.o_totalprice) AS tong
FROM orders o JOIN customer c ON c.c_custkey = o.o_custkey
WHERE o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01'
GROUP BY c.c_mktsegment ORDER BY tong DESC;

-- Bài 3.10
-- Tỷ lệ phần trăm dòng lineitem bị trả (l_returnflag = R): dùng COUNT FILTER hoặc SUM(CASE).
SELECT 100.0 * count(*) FILTER (WHERE l_returnflag = 'R') / count(*) AS pct_tra FROM lineitem;
-- Giải thích: FILTER là cú pháp PostgreSQL gọn hơn SUM(CASE ...).

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Top 10 customer có tổng chi tiêu o_totalprice lớn nhất cùng tên nước (join customer, orders, nation).
SELECT c.c_custkey, c.c_name, n.n_name, sum(o.o_totalprice) AS tong
FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey JOIN nation n ON n.n_nationkey = c.c_nationkey
GROUP BY c.c_custkey, c.c_name, n.n_name ORDER BY tong DESC LIMIT 10;

-- Bài 4.2
-- Với mỗi nation, số customer, số đơn và tổng tiền (một truy vấn). Chú ý không nhân bản: đếm DISTINCT customer.
SELECT n.n_name, count(DISTINCT c.c_custkey) AS so_kh, count(o.o_orderkey) AS so_don, sum(o.o_totalprice) AS tong
FROM nation n JOIN customer c ON c.c_nationkey = n.n_nationkey LEFT JOIN orders o ON o.o_custkey = c.c_custkey
GROUP BY n.n_name ORDER BY tong DESC NULLS LAST;

-- Bài 4.3
-- Các part có giá bán lẻ cao nhất mỗi p_brand (không dùng window): với mỗi brand, MAX(p_retailprice).
SELECT p_brand, max(p_retailprice) FROM part GROUP BY p_brand ORDER BY 1;

-- Bài 4.4
-- Các supplier có s_acctbal cao hơn s_acctbal trung bình của CÙNG nation (dùng join với bảng tổng hợp).
SELECT s.s_suppkey, s.s_name, s.s_acctbal, a.avg_bal
FROM supplier s JOIN (SELECT s_nationkey, avg(s_acctbal) AS avg_bal FROM supplier GROUP BY s_nationkey) a ON a.s_nationkey = s.s_nationkey
WHERE s.s_acctbal > a.avg_bal ORDER BY s.s_suppkey LIMIT 20;

-- Bài 4.5
-- Vùng nào có doanh thu 1997 lớn hơn 1996? Hiển thị hai cột năm bằng SUM FILTER.
SELECT r.r_name,
  sum(l.l_extendedprice*(1-l.l_discount)) FILTER (WHERE EXTRACT(YEAR FROM o.o_orderdate) = 1996) AS dt_1996,
  sum(l.l_extendedprice*(1-l.l_discount)) FILTER (WHERE EXTRACT(YEAR FROM o.o_orderdate) = 1997) AS dt_1997
FROM lineitem l JOIN orders o ON o.o_orderkey = l.l_orderkey JOIN customer c ON c.c_custkey = o.o_custkey
JOIN nation n ON n.n_nationkey = c.c_nationkey JOIN region r ON r.r_regionkey = n.n_regionkey
GROUP BY r.r_name ORDER BY 1;

-- Bài 4.6
-- Supplier và customer cùng nước: đếm số cặp (s,c) mỗi nation (JOIN theo nationkey). Lưu ý số cặp lớn do tích.
SELECT n.n_name, count(*) AS so_cap FROM supplier s JOIN customer c ON c.c_nationkey = s.s_nationkey JOIN nation n ON n.n_nationkey = s.s_nationkey GROUP BY n.n_name ORDER BY so_cap DESC LIMIT 5;
-- Giải thích: JOIN nhiều-nhiều tạo tích Descartes theo nhóm; dùng khi thật sự cần cặp.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: COUNT(*) và COUNT(o.o_orderkey) cho customer không có đơn, sau LEFT JOIN và GROUP BY c_custkey. Chạy với c_custkey = 3.
SELECT count(*) AS dem_sao, count(o.o_orderkey) AS dem_cot FROM customer c LEFT JOIN orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey = 3;
-- Giải thích: COUNT(*) = 1 (dòng giả do LEFT JOIN), COUNT(o.o_orderkey) = 0. Đây là lỗi hay gặp.

-- Bài 5.2
-- Nhân bản dòng: tổng o_totalprice từ orders JOIN lineitem lớn hơn tổng thực. Chạy hai câu và so sánh, giải thích.
SELECT sum(o_totalprice) AS dung FROM orders;
SELECT sum(o.o_totalprice) AS sai FROM orders o JOIN lineitem l ON l.l_orderkey = o.o_orderkey;
-- Giải thích: Mỗi đơn lặp lại theo số dòng lineitem nên o_totalprice bị cộng nhiều lần.

-- Bài 5.3
-- Cách sửa bài trước: tính tổng ở mức lineitem rồi join, hoặc dùng subquery. Viết lại để tổng đúng khi cần cả thông tin lineitem.
SELECT sum(o_totalprice) FROM orders WHERE o_orderkey IN (SELECT DISTINCT l_orderkey FROM lineitem);
-- Giải thích: Dùng IN/EXISTS khi chỉ cần lọc theo sự tồn tại, không cần cột bên kia.

-- Bài 5.4
-- Điều kiện đặt trong ON hay WHERE khác gì với LEFT JOIN? So sánh số dòng: customer LEFT JOIN orders ON ... AND o_orderstatus = F với WHERE o_orderstatus = F.
SELECT count(*) FROM customer c LEFT JOIN orders o ON o.o_custkey = c.c_custkey AND o.o_orderstatus = 'F';
SELECT count(*) FROM customer c LEFT JOIN orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderstatus = 'F';
-- Giải thích: Điều kiện trong WHERE biến LEFT JOIN thành INNER JOIN (loại dòng NULL). Điều kiện trong ON giữ customer không khớp.

-- Bài 5.5
-- AVG bỏ qua NULL: dự đoán AVG(x) với x = (10, NULL, 20) và SUM(x)/COUNT(*).
SELECT avg(x) AS a, sum(x)::numeric / count(*) AS b FROM (VALUES (10),(NULL),(20)) t(x);
-- Giải thích: a = 15, b = 10: AVG chia cho số giá trị khác NULL.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SELECT c_mktsegment, c_name, count(*) FROM customer GROUP BY c_mktsegment
SELECT c_mktsegment, count(*) FROM customer GROUP BY c_mktsegment;
-- hoặc thêm c_name vào GROUP BY nếu thực sự cần
-- Giải thích: Cột không có trong GROUP BY và không nằm trong hàm tổng hợp thì không được SELECT.

-- Bài 6.2
-- Sửa: SELECT o_orderstatus, count(*) FROM orders WHERE count(*) > 100 GROUP BY o_orderstatus
SELECT o_orderstatus, count(*) FROM orders GROUP BY o_orderstatus HAVING count(*) > 100;
-- Giải thích: Điều kiện trên hàm tổng hợp dùng HAVING, không dùng WHERE.

-- Bài 6.3
-- Sửa: SELECT c.c_name, o.o_orderkey FROM customer c JOIN orders o  (thiếu ON) chỉ lấy 5 dòng.
SELECT c.c_name, o.o_orderkey FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey LIMIT 5;
-- Giải thích: Thiếu điều kiện join gây lỗi hoặc tích Descartes.

-- Bài 6.4
-- Sửa: câu hỏi "customer không có đơn" viết bằng JOIN: SELECT c_name FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderkey IS NULL
SELECT c.c_name FROM customer c LEFT JOIN orders o ON o.o_custkey = c.c_custkey WHERE o.o_orderkey IS NULL LIMIT 10;
-- Giải thích: INNER JOIN không bao giờ có dòng với o_orderkey NULL; cần LEFT JOIN.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (10 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo quý: doanh thu theo (năm, quý) cho 1995-1997. Cột: nam, quy, doanh_thu, so_don (đếm DISTINCT đơn).
SELECT EXTRACT(YEAR FROM o.o_orderdate) AS nam, EXTRACT(QUARTER FROM o.o_orderdate) AS quy,
  sum(l.l_extendedprice*(1-l.l_discount)) AS doanh_thu, count(DISTINCT o.o_orderkey) AS so_don
FROM orders o JOIN lineitem l ON l.l_orderkey = o.o_orderkey
WHERE o.o_orderdate >= DATE '1995-01-01' AND o.o_orderdate < DATE '1998-01-01'
GROUP BY 1, 2 ORDER BY 1, 2;

-- Bài 7.2
-- Top 5 nước có nhiều customer chưa từng đặt đơn nhất.
SELECT n.n_name, count(*) AS khong_don
FROM customer c JOIN nation n ON n.n_nationkey = c.c_nationkey LEFT JOIN orders o ON o.o_custkey = c.c_custkey
WHERE o.o_orderkey IS NULL GROUP BY n.n_name ORDER BY khong_don DESC, n.n_name LIMIT 5;

-- Bài 7.3
-- Mỗi l_shipmode: tỷ lệ % dòng giao trễ (l_receiptdate > l_commitdate). Sắp giảm dần.
SELECT l_shipmode, round(100.0 * count(*) FILTER (WHERE l_receiptdate > l_commitdate) / count(*), 2) AS pct_tre FROM lineitem GROUP BY l_shipmode ORDER BY pct_tre DESC;

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Lọc IS NULL trên cột của bảng phải (khóa của bảng đó).
--   • FILTER là cú pháp PostgreSQL gọn hơn SUM(CASE ...).
--   • JOIN nhiều-nhiều tạo tích Descartes theo nhóm; dùng khi thật sự cần cặp.
