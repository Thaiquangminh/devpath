-- =====================================================================
-- LAB NGÀY 002 — SELECT, WHERE, ORDER BY, LIMIT, NULL, DISTINCT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Đầu ra theo lộ trình: Lưu truy vấn vào docs/sql-practice.sql.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Liệt kê tên các quốc gia (nation) theo thứ tự A-Z.
-- TODO


-- Bài 2.3
-- Liệt kê toàn bộ vùng (region).
-- TODO


-- Bài 2.4
-- Đặt bí danh: hiển thị c_name là ten, c_acctbal là so_du cho 5 customer.
-- TODO


-- Bài 2.5
-- Các customer thuộc phân khúc (c_mktsegment) = BUILDING. Lấy c_custkey, c_name, 10 dòng.
-- TODO


-- Bài 2.6
-- 10 đơn hàng có o_totalprice lớn nhất. Lấy o_orderkey, o_totalprice.
-- TODO


-- Bài 2.7
-- Các đơn hàng đặt trong năm 1995 (dùng điều kiện nửa mở >= và <). Lấy 10 dòng o_orderkey, o_orderdate.
-- TODO


-- Bài 2.8
-- Cùng yêu cầu bài trước nhưng dùng BETWEEN. Với cột kiểu date, kết quả có giống nhau không?
-- TODO


-- Bài 2.9
-- lineitem có l_shipmode là 'AIR' hoặc 'REG AIR' và l_quantity >= 45. Lấy 20 dòng.
-- TODO


-- Bài 2.10
-- Các part có tên chứa từ 'green'. Lấy p_partkey, p_name (10 dòng).
-- TODO


-- Bài 2.11
-- Các part có p_type bắt đầu bằng 'PROMO' và p_size từ 10 đến 20.
-- TODO


-- Bài 2.12
-- Các giá trị khác nhau của o_orderpriority.
-- TODO


-- Bài 2.13
-- Các cặp (l_returnflag, l_linestatus) khác nhau trong lineitem.
-- TODO


-- Bài 2.14
-- Tính doanh thu từng dòng: l_extendedprice * (1 - l_discount) đặt tên doanh_thu. Lấy 10 dòng kèm l_orderkey.
-- TODO


-- Bài 2.15
-- Các supplier có s_acctbal âm, sắp xếp tăng dần theo s_acctbal.
-- TODO


-- Bài 2.16
-- Các customer thuộc nation có c_nationkey IN (6, 7, 23). Đếm số dòng.
-- TODO


-- Bài 2.17
-- Các order không phải trạng thái F (dùng <> hoặc NOT). Đếm.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (25 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- lineitem giao trễ: l_receiptdate > l_commitdate. Đếm số dòng và lấy 10 dòng ví dụ.
-- TODO


-- Bài 3.2
-- Đơn có o_orderstatus là 'F' hoặc 'P' VÀ o_orderpriority = '1-URGENT'. Dùng ngoặc đúng.
-- TODO


-- Bài 3.3
-- Customer có c_phone bắt đầu bằng '13-' (mã quốc gia 13).
-- TODO


-- Bài 3.4
-- Đơn hàng đặt trong tháng 3 năm 1996 dùng EXTRACT(YEAR/MONTH FROM ...). Đếm.
-- TODO


-- Bài 3.5
-- Viết lại bài trước bằng khoảng ngày nửa mở.
-- TODO


-- Bài 3.6
-- Customer sắp xếp theo c_mktsegment tăng dần, trong cùng nhóm theo c_acctbal giảm dần. Lấy 15 dòng.
-- TODO


-- Bài 3.7
-- Phân trang: trang thứ 3 (mỗi trang 10 dòng) của customer sắp theo c_custkey.
-- TODO


-- Bài 3.8
-- Tạo cột nhãn bằng CASE cho lineitem: l_discount = 0 -> 'Khong giam'; <= 0.05 -> 'Giam nhe'; còn lại -> 'Giam sau'. Lấy 15 dòng.
-- TODO


-- Bài 3.9
-- Với supplier: hiển thị s_name viết hoa, độ dài s_name, và 2 ký tự đầu của s_phone. 10 dòng.
-- TODO


-- Bài 3.10
-- Tìm part có p_name chứa 'steel' không phân biệt hoa thường (ILIKE). Đếm.
-- TODO


-- Bài 3.11
-- Các đơn có o_totalprice nằm giữa 100000 và 200000, ưu tiên 1-URGENT. Sắp theo giá giảm dần, lấy 10.
-- TODO


-- Bài 3.12
-- Dùng ép kiểu: hiển thị o_totalprice làm tròn đến số nguyên (ROUND) và ép sang int cho 5 dòng.
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (15 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- 5 dòng lineitem có doanh thu l_extendedprice*(1-l_discount) lớn nhất (ORDER BY biểu thức).
-- TODO


-- Bài 4.2
-- Quý 4 năm 1997: đơn hàng nửa mở [1997-10-01, 1998-01-01), giá > 250000, sắp xếp theo ngày rồi giá.
-- TODO


-- Bài 4.3
-- Part: p_brand IN ('Brand#12','Brand#23') và p_container bắt đầu 'SM' và p_size <= 5.
-- TODO


-- Bài 4.4
-- Đếm các dòng lineitem có thời gian vận chuyển (l_receiptdate - l_shipdate) lớn hơn 25 ngày.
-- TODO


-- Bài 4.5
-- 3 customer có c_acctbal cao nhất thuộc phân khúc MACHINERY.
-- TODO


-- Bài 4.6
-- Dùng OFFSET lớn: lấy 5 dòng từ vị trí 10000 của lineitem sắp theo (l_orderkey, l_linenumber). Nhận xét hiệu năng ở các bài sau.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán rồi chạy: SELECT NULL = NULL, NULL IS NULL, NULL <> 1, 1 IN (1, NULL), 2 NOT IN (1, NULL);
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Cho bảng tạm: (1,'a'), (2,NULL), (3,'b'). Dự đoán kết quả của WHERE v <> 'a' và WHERE v IS DISTINCT FROM 'a'.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Hai truy vấn sau khác gì nhau? Chạy và so sánh số dòng:
-- (a) WHERE o_orderstatus = 'F' OR o_orderstatus = 'P' AND o_orderpriority = '1-URGENT'
-- (b) WHERE (o_orderstatus = 'F' OR o_orderstatus = 'P') AND o_orderpriority = '1-URGENT'
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.4
-- LIMIT 5 không ORDER BY chạy hai lần có chắc ra cùng 5 dòng không? Viết phiên bản đảm bảo kết quả ổn định.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.5
-- BETWEEN với timestamp: cho (1,'1995-12-31 15:00')::timestamp. Dự đoán WHERE ts BETWEEN '1995-01-01' AND '1995-12-31' có bắt được dòng này không? Sửa lại cho đúng.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.6
-- SELECT DISTINCT l_returnflag FROM lineitem khác gì SELECT DISTINCT l_returnflag, l_linestatus FROM lineitem về số dòng? Dự đoán rồi chạy.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.7
-- Dự đoán: SELECT 7 / 2, 7 / 2.0, 7 % 2, 7::numeric / 2 trả về gì?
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
-- Sửa: SELECT * FROM customer WHERE c_nationkey = 1 OR 2
-- TODO


-- Bài 6.2
-- Sửa: SELECT * FROM customer WHERE c_name = "Customer#000000001"
-- TODO


-- Bài 6.3
-- Sửa: SELECT c_name AS n FROM customer WHERE n LIKE 'C%'
-- TODO


-- Bài 6.4
-- Sửa: SELECT o_orderkey, o_orderdate FROM orders ORDER BY o_orderdate DESC LIMIT -5
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo nhanh: 20 đơn hàng 1-URGENT chưa hoàn tất (o_orderstatus <> F) có giá trị lớn nhất năm 1997. Cột: o_orderkey, o_orderdate, o_totalprice.
-- TODO


-- Bài 7.2
-- Kiểm tra dữ liệu: lineitem có dòng nào l_shipdate > l_receiptdate (giao trước khi gửi) không? Đếm; nếu = 0 giải thích đó là tính chất dữ liệu.
-- TODO


-- Bài 7.3
-- Tìm 10 customer có c_acctbal âm, thuộc phân khúc AUTOMOBILE hoặc FURNITURE, sắp xếp theo c_acctbal tăng dần.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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
