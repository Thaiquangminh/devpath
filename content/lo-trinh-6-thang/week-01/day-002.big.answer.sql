-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 002 — SELECT, WHERE, ORDER BY, LIMIT, NULL, DISTINCT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Đầu ra theo lộ trình: Lưu truy vấn vào docs/sql-practice.sql.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Bộ dữ liệu TPC-H: region, nation, supplier, customer, part, partsupp, orders, lineitem.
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
-- Xem 10 dòng đầu của bảng customer.
SELECT * FROM customer LIMIT 10;
-- Giải thích: LIMIT không có ORDER BY chỉ để xem nhanh, thứ tự không đảm bảo.

-- Ví dụ 2:
-- Chỉ lấy hai cột c_name và c_acctbal của customer (10 dòng).
SELECT c_name, c_acctbal FROM customer LIMIT 10;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (40 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Đếm số dòng của bảng customer, orders, lineitem (3 câu riêng).
SELECT count(*) FROM customer;
SELECT count(*) FROM orders;
SELECT count(*) FROM lineitem;

-- Bài 2.2
-- Liệt kê tên các quốc gia (nation) theo thứ tự A-Z.
SELECT n_name FROM nation ORDER BY n_name;

-- Bài 2.3
-- Liệt kê toàn bộ vùng (region).
SELECT * FROM region;

-- Bài 2.4
-- Đặt bí danh: hiển thị c_name là ten, c_acctbal là so_du cho 5 customer.
SELECT c_name AS ten, c_acctbal AS so_du FROM customer LIMIT 5;

-- Bài 2.5
-- Các customer thuộc phân khúc (c_mktsegment) = BUILDING. Lấy c_custkey, c_name, 10 dòng.
SELECT c_custkey, c_name FROM customer WHERE c_mktsegment = 'BUILDING' LIMIT 10;

-- Bài 2.6
-- 10 đơn hàng có o_totalprice lớn nhất. Lấy o_orderkey, o_totalprice.
SELECT o_orderkey, o_totalprice FROM orders ORDER BY o_totalprice DESC LIMIT 10;

-- Bài 2.7
-- Các đơn hàng đặt trong năm 1995 (dùng điều kiện nửa mở >= và <). Lấy 10 dòng o_orderkey, o_orderdate.
SELECT o_orderkey, o_orderdate FROM orders
WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01'
ORDER BY o_orderdate LIMIT 10;
-- Giải thích: Nửa mở [a, b) tránh sót ngày cuối và dùng đúng cho cả kiểu timestamp.

-- Bài 2.8
-- Cùng yêu cầu bài trước nhưng dùng BETWEEN. Với cột kiểu date, kết quả có giống nhau không?
SELECT count(*) FROM orders WHERE o_orderdate BETWEEN DATE '1995-01-01' AND DATE '1995-12-31';
-- Giải thích: Với kiểu date thì giống nhau; BETWEEN gồm cả hai đầu mút.

-- Bài 2.9
-- lineitem có l_shipmode là 'AIR' hoặc 'REG AIR' và l_quantity >= 45. Lấy 20 dòng.
SELECT l_orderkey, l_linenumber, l_shipmode, l_quantity FROM lineitem
WHERE l_shipmode IN ('AIR','REG AIR') AND l_quantity >= 45 LIMIT 20;

-- Bài 2.10
-- Các part có tên chứa từ 'green'. Lấy p_partkey, p_name (10 dòng).
SELECT p_partkey, p_name FROM part WHERE p_name LIKE '%green%' LIMIT 10;

-- Bài 2.11
-- Các part có p_type bắt đầu bằng 'PROMO' và p_size từ 10 đến 20.
SELECT p_partkey, p_type, p_size FROM part WHERE p_type LIKE 'PROMO%' AND p_size BETWEEN 10 AND 20;

-- Bài 2.12
-- Các giá trị khác nhau của o_orderpriority.
SELECT DISTINCT o_orderpriority FROM orders ORDER BY 1;

-- Bài 2.13
-- Các cặp (l_returnflag, l_linestatus) khác nhau trong lineitem.
SELECT DISTINCT l_returnflag, l_linestatus FROM lineitem ORDER BY 1, 2;
-- Giải thích: DISTINCT áp dụng cho cả hàng (cặp cột), không phải từng cột.

-- Bài 2.14
-- Tính doanh thu từng dòng: l_extendedprice * (1 - l_discount) đặt tên doanh_thu. Lấy 10 dòng kèm l_orderkey.
SELECT l_orderkey, l_extendedprice * (1 - l_discount) AS doanh_thu FROM lineitem LIMIT 10;

-- Bài 2.15
-- Các supplier có s_acctbal âm, sắp xếp tăng dần theo s_acctbal.
SELECT s_suppkey, s_name, s_acctbal FROM supplier WHERE s_acctbal < 0 ORDER BY s_acctbal;

-- Bài 2.16
-- Các customer thuộc nation có c_nationkey IN (6, 7, 23). Đếm số dòng.
SELECT count(*) FROM customer WHERE c_nationkey IN (6, 7, 23);

-- Bài 2.17
-- Các order không phải trạng thái F (dùng <> hoặc NOT). Đếm.
SELECT count(*) FROM orders WHERE o_orderstatus <> 'F';

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (25 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- lineitem giao trễ: l_receiptdate > l_commitdate. Đếm số dòng và lấy 10 dòng ví dụ.
SELECT count(*) FROM lineitem WHERE l_receiptdate > l_commitdate;
SELECT l_orderkey, l_commitdate, l_receiptdate FROM lineitem WHERE l_receiptdate > l_commitdate LIMIT 10;

-- Bài 3.2
-- Đơn có o_orderstatus là 'F' hoặc 'P' VÀ o_orderpriority = '1-URGENT'. Dùng ngoặc đúng.
SELECT count(*) FROM orders
WHERE (o_orderstatus = 'F' OR o_orderstatus = 'P') AND o_orderpriority = '1-URGENT';
-- Giải thích: AND ưu tiên cao hơn OR; thiếu ngoặc sẽ ra kết quả khác.

-- Bài 3.3
-- Customer có c_phone bắt đầu bằng '13-' (mã quốc gia 13).
SELECT c_custkey, c_name, c_phone FROM customer WHERE c_phone LIKE '13-%' LIMIT 20;

-- Bài 3.4
-- Đơn hàng đặt trong tháng 3 năm 1996 dùng EXTRACT(YEAR/MONTH FROM ...). Đếm.
SELECT count(*) FROM orders
WHERE EXTRACT(YEAR FROM o_orderdate) = 1996 AND EXTRACT(MONTH FROM o_orderdate) = 3;
-- Giải thích: Hàm bọc cột làm index (nếu có) không dùng được; cách tốt hơn là khoảng ngày nửa mở.

-- Bài 3.5
-- Viết lại bài trước bằng khoảng ngày nửa mở.
SELECT count(*) FROM orders
WHERE o_orderdate >= DATE '1996-03-01' AND o_orderdate < DATE '1996-04-01';

-- Bài 3.6
-- Customer sắp xếp theo c_mktsegment tăng dần, trong cùng nhóm theo c_acctbal giảm dần. Lấy 15 dòng.
SELECT c_mktsegment, c_acctbal, c_name FROM customer ORDER BY c_mktsegment ASC, c_acctbal DESC LIMIT 15;

-- Bài 3.7
-- Phân trang: trang thứ 3 (mỗi trang 10 dòng) của customer sắp theo c_custkey.
SELECT c_custkey, c_name FROM customer ORDER BY c_custkey LIMIT 10 OFFSET 20;
-- Giải thích: OFFSET = (trang - 1) * kích thước trang.

-- Bài 3.8
-- Tạo cột nhãn bằng CASE cho lineitem: l_discount = 0 -> 'Khong giam'; <= 0.05 -> 'Giam nhe'; còn lại -> 'Giam sau'. Lấy 15 dòng.
SELECT l_orderkey, l_discount,
  CASE WHEN l_discount = 0 THEN 'Khong giam'
       WHEN l_discount <= 0.05 THEN 'Giam nhe'
       ELSE 'Giam sau' END AS nhan
FROM lineitem LIMIT 15;

-- Bài 3.9
-- Với supplier: hiển thị s_name viết hoa, độ dài s_name, và 2 ký tự đầu của s_phone. 10 dòng.
SELECT upper(s_name), length(s_name), substring(s_phone FROM 1 FOR 2) FROM supplier LIMIT 10;

-- Bài 3.10
-- Tìm part có p_name chứa 'steel' không phân biệt hoa thường (ILIKE). Đếm.
SELECT count(*) FROM part WHERE p_name ILIKE '%steel%';

-- Bài 3.11
-- Các đơn có o_totalprice nằm giữa 100000 và 200000, ưu tiên 1-URGENT. Sắp theo giá giảm dần, lấy 10.
SELECT o_orderkey, o_totalprice FROM orders
WHERE o_totalprice BETWEEN 100000 AND 200000 AND o_orderpriority = '1-URGENT'
ORDER BY o_totalprice DESC LIMIT 10;

-- Bài 3.12
-- Dùng ép kiểu: hiển thị o_totalprice làm tròn đến số nguyên (ROUND) và ép sang int cho 5 dòng.
SELECT o_totalprice, ROUND(o_totalprice) AS lam_tron, o_totalprice::int AS ep_int FROM orders LIMIT 5;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (15 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- 5 dòng lineitem có doanh thu l_extendedprice*(1-l_discount) lớn nhất (ORDER BY biểu thức).
SELECT l_orderkey, l_linenumber, l_extendedprice*(1-l_discount) AS dt FROM lineitem ORDER BY dt DESC LIMIT 5;
-- Giải thích: Có thể ORDER BY bí danh của SELECT.

-- Bài 4.2
-- Quý 4 năm 1997: đơn hàng nửa mở [1997-10-01, 1998-01-01), giá > 250000, sắp xếp theo ngày rồi giá.
SELECT o_orderkey, o_orderdate, o_totalprice FROM orders
WHERE o_orderdate >= DATE '1997-10-01' AND o_orderdate < DATE '1998-01-01' AND o_totalprice > 250000
ORDER BY o_orderdate, o_totalprice DESC;

-- Bài 4.3
-- Part: p_brand IN ('Brand#12','Brand#23') và p_container bắt đầu 'SM' và p_size <= 5.
SELECT p_partkey, p_brand, p_container, p_size FROM part
WHERE p_brand IN ('Brand#12','Brand#23') AND p_container LIKE 'SM%' AND p_size <= 5;

-- Bài 4.4
-- Đếm các dòng lineitem có thời gian vận chuyển (l_receiptdate - l_shipdate) lớn hơn 25 ngày.
SELECT count(*) FROM lineitem WHERE l_receiptdate - l_shipdate > 25;
-- Giải thích: Trừ hai date ra số ngày (integer).

-- Bài 4.5
-- 3 customer có c_acctbal cao nhất thuộc phân khúc MACHINERY.
SELECT c_custkey, c_name, c_acctbal FROM customer WHERE c_mktsegment = 'MACHINERY' ORDER BY c_acctbal DESC LIMIT 3;

-- Bài 4.6
-- Dùng OFFSET lớn: lấy 5 dòng từ vị trí 10000 của lineitem sắp theo (l_orderkey, l_linenumber). Nhận xét hiệu năng ở các bài sau.
SELECT l_orderkey, l_linenumber FROM lineitem ORDER BY l_orderkey, l_linenumber LIMIT 5 OFFSET 10000;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán rồi chạy: SELECT NULL = NULL, NULL IS NULL, NULL <> 1, 1 IN (1, NULL), 2 NOT IN (1, NULL);
SELECT NULL = NULL AS a, NULL IS NULL AS b, NULL <> 1 AS c, 1 IN (1, NULL) AS d, 2 NOT IN (1, NULL) AS e;
-- Giải thích: a = NULL, b = true, c = NULL, d = true, e = NULL (không phải true!). Với NULL, mọi so sánh đều "không biết".

-- Bài 5.2
-- Cho bảng tạm: (1,'a'), (2,NULL), (3,'b'). Dự đoán kết quả của WHERE v <> 'a' và WHERE v IS DISTINCT FROM 'a'.
SELECT * FROM (VALUES (1,'a'),(2,NULL),(3,'b')) t(id,v) WHERE v <> 'a';
SELECT * FROM (VALUES (1,'a'),(2,NULL),(3,'b')) t(id,v) WHERE v IS DISTINCT FROM 'a';
-- Giải thích: Câu 1 chỉ ra id=3 (dòng NULL bị loại). Câu 2 ra id=2 và 3: IS DISTINCT FROM coi NULL là một giá trị.

-- Bài 5.3
-- Hai truy vấn sau khác gì nhau? Chạy và so sánh số dòng:
-- (a) WHERE o_orderstatus = 'F' OR o_orderstatus = 'P' AND o_orderpriority = '1-URGENT'
-- (b) WHERE (o_orderstatus = 'F' OR o_orderstatus = 'P') AND o_orderpriority = '1-URGENT'
SELECT count(*) FROM orders WHERE o_orderstatus = 'F' OR o_orderstatus = 'P' AND o_orderpriority = '1-URGENT';
SELECT count(*) FROM orders WHERE (o_orderstatus = 'F' OR o_orderstatus = 'P') AND o_orderpriority = '1-URGENT';
-- Giải thích: (a) hiểu là F, HOẶC (P và 1-URGENT) nên lớn hơn nhiều.

-- Bài 5.4
-- LIMIT 5 không ORDER BY chạy hai lần có chắc ra cùng 5 dòng không? Viết phiên bản đảm bảo kết quả ổn định.
SELECT o_orderkey FROM orders ORDER BY o_orderkey LIMIT 5;
-- Giải thích: Không ORDER BY thì thứ tự không được đảm bảo; thêm khóa sắp xếp duy nhất để ổn định.

-- Bài 5.5
-- BETWEEN với timestamp: cho (1,'1995-12-31 15:00')::timestamp. Dự đoán WHERE ts BETWEEN '1995-01-01' AND '1995-12-31' có bắt được dòng này không? Sửa lại cho đúng.
SELECT * FROM (VALUES (1, TIMESTAMP '1995-12-31 15:00')) t(id, ts) WHERE ts BETWEEN '1995-01-01' AND '1995-12-31';
SELECT * FROM (VALUES (1, TIMESTAMP '1995-12-31 15:00')) t(id, ts) WHERE ts >= '1995-01-01' AND ts < '1996-01-01';
-- Giải thích: Câu 1 không trả dòng nào (chuỗi 1995-12-31 được hiểu là 00:00). Câu 2 đúng.

-- Bài 5.6
-- SELECT DISTINCT l_returnflag FROM lineitem khác gì SELECT DISTINCT l_returnflag, l_linestatus FROM lineitem về số dòng? Dự đoán rồi chạy.
SELECT count(*) FROM (SELECT DISTINCT l_returnflag FROM lineitem) a;
SELECT count(*) FROM (SELECT DISTINCT l_returnflag, l_linestatus FROM lineitem) b;
-- Giải thích: DISTINCT theo cặp có nhiều hoặc bằng số dòng so với theo một cột.

-- Bài 5.7
-- Dự đoán: SELECT 7 / 2, 7 / 2.0, 7 % 2, 7::numeric / 2 trả về gì?
SELECT 7 / 2 AS a, 7 / 2.0 AS b, 7 % 2 AS c, 7::numeric / 2 AS d;
-- Giải thích: a = 3 (chia nguyên), b = 3.5, c = 1, d = 3.5.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SELECT * FROM customer WHERE c_nationkey = 1 OR 2
SELECT * FROM customer WHERE c_nationkey = 1 OR c_nationkey = 2;
-- hoặc: WHERE c_nationkey IN (1, 2)
-- Giải thích: Mỗi vế OR phải là một điều kiện đầy đủ.

-- Bài 6.2
-- Sửa: SELECT * FROM customer WHERE c_name = "Customer#000000001"
SELECT * FROM customer WHERE c_name = 'Customer#000000001';
-- Giải thích: Nháy đơn cho chuỗi; nháy kép dành cho tên cột/bảng.

-- Bài 6.3
-- Sửa: SELECT c_name AS n FROM customer WHERE n LIKE 'C%'
SELECT c_name AS n FROM customer WHERE c_name LIKE 'C%';
-- hoặc: SELECT * FROM (SELECT c_name AS n FROM customer) t WHERE n LIKE 'C%'
-- Giải thích: WHERE chạy trước SELECT nên chưa biết bí danh.

-- Bài 6.4
-- Sửa: SELECT o_orderkey, o_orderdate FROM orders ORDER BY o_orderdate DESC LIMIT -5
SELECT o_orderkey, o_orderdate FROM orders ORDER BY o_orderdate DESC LIMIT 5;
-- Giải thích: LIMIT phải không âm.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo nhanh: 20 đơn hàng 1-URGENT chưa hoàn tất (o_orderstatus <> F) có giá trị lớn nhất năm 1997. Cột: o_orderkey, o_orderdate, o_totalprice.
SELECT o_orderkey, o_orderdate, o_totalprice FROM orders
WHERE o_orderpriority = '1-URGENT' AND o_orderstatus <> 'F'
  AND o_orderdate >= DATE '1997-01-01' AND o_orderdate < DATE '1998-01-01'
ORDER BY o_totalprice DESC LIMIT 20;

-- Bài 7.2
-- Kiểm tra dữ liệu: lineitem có dòng nào l_shipdate > l_receiptdate (giao trước khi gửi) không? Đếm; nếu = 0 giải thích đó là tính chất dữ liệu.
SELECT count(*) FROM lineitem WHERE l_shipdate > l_receiptdate;
-- Giải thích: Dữ liệu TPC-H luôn có receiptdate sau shipdate.

-- Bài 7.3
-- Tìm 10 customer có c_acctbal âm, thuộc phân khúc AUTOMOBILE hoặc FURNITURE, sắp xếp theo c_acctbal tăng dần.
SELECT c_custkey, c_name, c_mktsegment, c_acctbal FROM customer
WHERE c_acctbal < 0 AND c_mktsegment IN ('AUTOMOBILE','FURNITURE')
ORDER BY c_acctbal LIMIT 10;

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "SELECT, WHERE, ORDER BY, LIMIT, NULL, DISTINCT" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Lưu truy vấn vào docs/sql-practice.sql.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • LIMIT không có ORDER BY chỉ để xem nhanh, thứ tự không đảm bảo.
--   • Nửa mở [a, b) tránh sót ngày cuối và dùng đúng cho cả kiểu timestamp.
--   • Với kiểu date thì giống nhau; BETWEEN gồm cả hai đầu mút.
