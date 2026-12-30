-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 004 — SUBQUERY VÀ CTE (WITH)
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Đầu ra theo lộ trình: Có 3 cặp truy vấn và ghi chú cách chọn.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Mục tiêu: viết cùng một yêu cầu bằng nhiều cách (JOIN / subquery / CTE) và biết chọn cách dễ đọc, đúng với NULL.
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
-- Scalar subquery: các đơn hàng có o_totalprice lớn hơn giá trị trung bình của toàn bảng orders. Đếm.
SELECT count(*) FROM orders WHERE o_totalprice > (SELECT avg(o_totalprice) FROM orders);

-- Ví dụ 2:
-- Lấy đơn hàng có o_totalprice lớn nhất bằng subquery (không dùng ORDER BY LIMIT).
SELECT * FROM orders WHERE o_totalprice = (SELECT max(o_totalprice) FROM orders);
-- Giải thích: Nếu có nhiều đơn bằng giá trị max thì trả về tất cả, khác với LIMIT 1.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Các customer thuộc nước có tên GERMANY, dùng subquery lấy n_nationkey. Đếm.
SELECT count(*) FROM customer WHERE c_nationkey = (SELECT n_nationkey FROM nation WHERE n_name = 'GERMANY');

-- Bài 2.2
-- Các nation thuộc vùng ASIA bằng IN (subquery lấy r_regionkey).
SELECT n_name FROM nation WHERE n_regionkey IN (SELECT r_regionkey FROM region WHERE r_name = 'ASIA') ORDER BY 1;

-- Bài 2.3
-- Customer có ít nhất một đơn hàng (IN). Đếm.
SELECT count(*) FROM customer WHERE c_custkey IN (SELECT o_custkey FROM orders);

-- Bài 2.4
-- Customer có ít nhất một đơn hàng (EXISTS). So sánh với kết quả bài trước.
SELECT count(*) FROM customer c WHERE EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey);
-- Giải thích: Hai cách cho cùng kết quả; EXISTS thường an toàn với NULL và dừng sớm.

-- Bài 2.5
-- Customer KHÔNG có đơn hàng nào bằng NOT EXISTS. Đếm.
SELECT count(*) FROM customer c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey);

-- Bài 2.6
-- Part chưa từng xuất hiện trong lineitem (NOT EXISTS). Đếm.
SELECT count(*) FROM part p WHERE NOT EXISTS (SELECT 1 FROM lineitem l WHERE l.l_partkey = p.p_partkey);

-- Bài 2.7
-- Supplier có s_acctbal lớn hơn trung bình s_acctbal của toàn bộ supplier.
SELECT s_suppkey, s_name, s_acctbal FROM supplier WHERE s_acctbal > (SELECT avg(s_acctbal) FROM supplier) ORDER BY s_acctbal DESC LIMIT 10;

-- Bài 2.8
-- Derived table (subquery trong FROM): số đơn mỗi customer rồi lấy trung bình số đơn trên customer có đơn.
SELECT avg(so_don) FROM (SELECT o_custkey, count(*) AS so_don FROM orders GROUP BY o_custkey) t;
-- Giải thích: Subquery trong FROM bắt buộc có alias.

-- Bài 2.9
-- CTE đầu tiên: WITH don_theo_kh AS (...) SELECT ... liệt kê 10 customer có nhiều đơn nhất.
WITH don_theo_kh AS (
  SELECT o_custkey, count(*) AS so_don FROM orders GROUP BY o_custkey
)
SELECT c.c_name, d.so_don FROM don_theo_kh d JOIN customer c ON c.c_custkey = d.o_custkey ORDER BY d.so_don DESC, c.c_custkey LIMIT 10;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Viết lại bài "customer có từ 15 đơn trở lên" bằng subquery trong WHERE (IN + GROUP BY HAVING).
SELECT c_custkey, c_name FROM customer WHERE c_custkey IN (SELECT o_custkey FROM orders GROUP BY o_custkey HAVING count(*) >= 15);

-- Bài 3.2
-- Viết lại cùng yêu cầu bằng CTE. So sánh độ dễ đọc.
WITH nhieu_don AS (SELECT o_custkey FROM orders GROUP BY o_custkey HAVING count(*) >= 15)
SELECT c.c_custkey, c.c_name FROM customer c JOIN nhieu_don n ON n.o_custkey = c.c_custkey;

-- Bài 3.3
-- Đơn hàng có tổng giá trị o_totalprice cao hơn trung bình của CÙNG customer (subquery tương quan). Lấy 10 dòng.
SELECT o.o_orderkey, o.o_custkey, o.o_totalprice FROM orders o
WHERE o.o_totalprice > (SELECT avg(o2.o_totalprice) FROM orders o2 WHERE o2.o_custkey = o.o_custkey)
ORDER BY o.o_orderkey LIMIT 10;
-- Giải thích: Subquery tương quan chạy lại theo từng dòng ngoài (về logic).

-- Bài 3.4
-- Part có p_retailprice cao hơn trung bình trong cùng p_brand (tương quan). Đếm.
SELECT count(*) FROM part p WHERE p.p_retailprice > (SELECT avg(p2.p_retailprice) FROM part p2 WHERE p2.p_brand = p.p_brand);

-- Bài 3.5
-- Nhiều CTE: cte1 = doanh thu mỗi customer (join lineitem), cte2 = trung bình doanh thu. Liệt kê top 10 customer có doanh thu trên trung bình.
WITH dt AS (
  SELECT o.o_custkey, sum(l.l_extendedprice*(1-l.l_discount)) AS dt
  FROM orders o JOIN lineitem l ON l.l_orderkey = o.o_orderkey GROUP BY o.o_custkey
), tb AS (SELECT avg(dt) AS avg_dt FROM dt)
SELECT dt.o_custkey, dt.dt FROM dt, tb WHERE dt.dt > tb.avg_dt ORDER BY dt.dt DESC LIMIT 10;

-- Bài 3.6
-- Nation có nhiều hơn 60 customer? (dùng subquery trong FROM hoặc CTE, rồi join lấy tên). Chỉnh ngưỡng theo dữ liệu nếu rỗng.
WITH kh AS (SELECT c_nationkey, count(*) AS n FROM customer GROUP BY c_nationkey)
SELECT nt.n_name, kh.n FROM kh JOIN nation nt ON nt.n_nationkey = kh.c_nationkey WHERE kh.n > 60 ORDER BY kh.n DESC;

-- Bài 3.7
-- Supplier cung ứng ít nhất một part có p_size = 1 (EXISTS hai tầng hoặc IN).
SELECT s.s_suppkey, s.s_name FROM supplier s WHERE s.s_suppkey IN (SELECT ps.ps_suppkey FROM partsupp ps JOIN part p ON p.p_partkey = ps.ps_partkey WHERE p.p_size = 1) ORDER BY 1 LIMIT 10;

-- Bài 3.8
-- ANY/ALL: đơn có o_totalprice lớn hơn MỌI đơn hàng của customer có c_custkey = 1 (dùng > ALL).
SELECT o_orderkey, o_totalprice FROM orders WHERE o_totalprice > ALL (SELECT o_totalprice FROM orders WHERE o_custkey = 1) ORDER BY o_totalprice LIMIT 5;

-- Bài 3.9
-- Dùng subquery trong SELECT: với mỗi nation, hiển thị tên và số customer (subquery tương quan trong danh sách cột).
SELECT n.n_name, (SELECT count(*) FROM customer c WHERE c.c_nationkey = n.n_nationkey) AS so_kh FROM nation n ORDER BY so_kh DESC LIMIT 10;

-- Bài 3.10
-- Customer chưa đặt đơn nào trong năm 1996 (NOT EXISTS với điều kiện năm).
SELECT count(*) FROM customer c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey AND o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01');

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Customer đặt đơn năm 1995 NHƯNG không đặt đơn năm 1996 (EXISTS + NOT EXISTS).
SELECT count(*) FROM customer c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey AND o.o_orderdate >= DATE '1995-01-01' AND o.o_orderdate < DATE '1996-01-01')
  AND NOT EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey AND o.o_orderdate >= DATE '1996-01-01' AND o.o_orderdate < DATE '1997-01-01');

-- Bài 4.2
-- Mỗi nation: customer có c_acctbal cao nhất (id và số dư). Cách: join với CTE max theo nation.
WITH mx AS (SELECT c_nationkey, max(c_acctbal) AS m FROM customer GROUP BY c_nationkey)
SELECT n.n_name, c.c_custkey, c.c_acctbal FROM customer c JOIN mx ON mx.c_nationkey = c.c_nationkey AND mx.m = c.c_acctbal JOIN nation n ON n.n_nationkey = c.c_nationkey ORDER BY n.n_name;

-- Bài 4.3
-- Part được bán (có trong lineitem) nhiều hơn mức trung bình về tổng l_quantity. Top 10.
WITH tong AS (SELECT l_partkey, sum(l_quantity) AS q FROM lineitem GROUP BY l_partkey)
SELECT p.p_partkey, p.p_name, t.q FROM tong t JOIN part p ON p.p_partkey = t.l_partkey WHERE t.q > (SELECT avg(q) FROM tong) ORDER BY t.q DESC LIMIT 10;

-- Bài 4.4
-- CTE đệ quy: sinh dãy số 1..10 và dãy 10 ngày liên tiếp bắt đầu từ 1996-01-01.
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 10)
SELECT i, DATE '1996-01-01' + (i - 1) AS ngay FROM n;
-- Giải thích: CTE đệ quy gồm phần neo + phần đệ quy nối bằng UNION ALL và có điều kiện dừng.

-- Bài 4.5
-- Dùng CTE sinh dãy ngày để đếm đơn mỗi ngày trong tuần đầu của 1996-01 (kể cả ngày không có đơn bằng LEFT JOIN).
WITH RECURSIVE d(ngay) AS (SELECT DATE '1996-01-01' UNION ALL SELECT ngay + 1 FROM d WHERE ngay < DATE '1996-01-07')
SELECT d.ngay, count(o.o_orderkey) AS so_don FROM d LEFT JOIN orders o ON o.o_orderdate = d.ngay GROUP BY d.ngay ORDER BY d.ngay;

-- Bài 4.6
-- Top 3 customer mỗi nation theo tổng chi tiêu, KHÔNG dùng window (dùng subquery tương quan đếm số người cao hơn).
WITH tong AS (SELECT c.c_custkey, c.c_nationkey, sum(o.o_totalprice) AS t FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey GROUP BY c.c_custkey, c.c_nationkey)
SELECT a.c_nationkey, a.c_custkey, a.t FROM tong a
WHERE (SELECT count(*) FROM tong b WHERE b.c_nationkey = a.c_nationkey AND b.t > a.t) < 3
ORDER BY a.c_nationkey, a.t DESC;
-- Giải thích: Cách này chậm trên bảng lớn; ở tuần sau bạn sẽ thay bằng window function.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán rồi chạy: SELECT * FROM customer WHERE c_custkey NOT IN (SELECT o_custkey FROM orders) trả bao nhiêu dòng? Bây giờ thử SELECT count(*) FROM customer WHERE c_custkey NOT IN (SELECT o_custkey FROM orders UNION ALL SELECT NULL).
SELECT count(*) FROM customer WHERE c_custkey NOT IN (SELECT o_custkey FROM orders);
SELECT count(*) FROM customer WHERE c_custkey NOT IN (SELECT o_custkey FROM orders UNION ALL SELECT NULL);
-- Giải thích: Câu 1 đúng (o_custkey không NULL). Câu 2 = 0 vì chỉ cần một NULL trong danh sách, NOT IN không bao giờ true.

-- Bài 5.2
-- Subquery trả nhiều dòng khi dùng với =: dự đoán lỗi gì: WHERE c_nationkey = (SELECT n_nationkey FROM nation WHERE n_regionkey = 2). Sửa lại.
SELECT count(*) FROM customer WHERE c_nationkey IN (SELECT n_nationkey FROM nation WHERE n_regionkey = 2);
-- Giải thích: Lỗi: more than one row returned by a subquery used as an expression. Dùng IN.

-- Bài 5.3
-- Scalar subquery rỗng trả NULL: dự đoán kết quả WHERE o_totalprice > (SELECT max(o_totalprice) FROM orders WHERE o_custkey = -1).
SELECT count(*) FROM orders WHERE o_totalprice > (SELECT max(o_totalprice) FROM orders WHERE o_custkey = -1);
-- Giải thích: MAX trên tập rỗng là NULL nên so sánh không bao giờ đúng, kết quả 0.

-- Bài 5.4
-- CTE có được "cache" không? Chạy EXPLAIN của một CTE được dùng hai lần và một CTE dùng một lần. Quan sát chữ CTE Scan / Materialize.
EXPLAIN WITH t AS (SELECT o_custkey, count(*) n FROM orders GROUP BY o_custkey) SELECT * FROM t a JOIN t b ON a.o_custkey = b.o_custkey WHERE a.n > 20;
-- Giải thích: Từ PG12, CTE dùng một lần được inline; dùng nhiều lần thường được materialize. Có thể ép bằng MATERIALIZED / NOT MATERIALIZED.

-- Bài 5.5
-- Dự đoán số dòng: SELECT count(*) FROM customer, nation (thiếu điều kiện).
SELECT (SELECT count(*) FROM customer) * (SELECT count(*) FROM nation) AS ky_vong, (SELECT count(*) FROM customer, nation) AS thuc_te;
-- Giải thích: Tích Descartes = số dòng nhân với nhau.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa lỗi thiếu alias: SELECT avg(n) FROM (SELECT count(*) n FROM orders GROUP BY o_custkey)
SELECT avg(n) FROM (SELECT count(*) n FROM orders GROUP BY o_custkey) t;

-- Bài 6.2
-- Sửa: SELECT c_name FROM customer WHERE c_custkey = (SELECT o_custkey FROM orders WHERE o_totalprice > 400000)
SELECT c_name FROM customer WHERE c_custkey IN (SELECT o_custkey FROM orders WHERE o_totalprice > 400000);
-- Giải thích: Dùng IN khi subquery có thể trả nhiều dòng.

-- Bài 6.3
-- Sửa: WITH a AS (SELECT 1) SELECT * FROM b (tham chiếu tên CTE sai).
WITH a AS (SELECT 1 AS x) SELECT * FROM a;
-- Giải thích: CTE chỉ tồn tại trong câu lệnh đi kèm.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (10 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo: customer VIP = tổng chi tiêu thuộc top 10% (dùng CTE tính ngưỡng bằng percentile_cont(0.9)). Liệt kê 10 customer.
WITH tong AS (SELECT o_custkey, sum(o_totalprice) AS t FROM orders GROUP BY o_custkey),
 nguong AS (SELECT percentile_cont(0.9) WITHIN GROUP (ORDER BY t) AS p90 FROM tong)
SELECT t.o_custkey, t.t FROM tong t, nguong n WHERE t.t >= n.p90 ORDER BY t.t DESC LIMIT 10;

-- Bài 7.2
-- Part có giá bán lẻ cao hơn mức trung bình của chính supplier cung ứng nó (so với ps_supplycost trung bình của part đó): tìm part có p_retailprice < trung bình ps_supplycost (bán lỗ?).
SELECT p.p_partkey, p.p_retailprice, a.avg_cost FROM part p JOIN (SELECT ps_partkey, avg(ps_supplycost) AS avg_cost FROM partsupp GROUP BY ps_partkey) a ON a.ps_partkey = p.p_partkey WHERE p.p_retailprice < a.avg_cost ORDER BY p.p_partkey LIMIT 10;

-- Bài 7.3
-- Customer chỉ mua hàng bằng một l_shipmode duy nhất (toàn bộ lineitem của họ có cùng shipmode). Dùng HAVING count(DISTINCT ...) = 1. Đếm.
SELECT count(*) FROM (SELECT o.o_custkey FROM orders o JOIN lineitem l ON l.l_orderkey = o.o_orderkey GROUP BY o.o_custkey HAVING count(DISTINCT l.l_shipmode) = 1) t;

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Subquery và CTE (WITH)" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Có 3 cặp truy vấn và ghi chú cách chọn.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Nếu có nhiều đơn bằng giá trị max thì trả về tất cả, khác với LIMIT 1.
--   • Hai cách cho cùng kết quả; EXISTS thường an toàn với NULL và dừng sớm.
--   • Subquery trong FROM bắt buộc có alias.
