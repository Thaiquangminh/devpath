-- =====================================================================
-- LAB NGÀY 004 — SUBQUERY VÀ CTE (WITH)
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Đầu ra theo lộ trình: Có 3 cặp truy vấn và ghi chú cách chọn.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Các nation thuộc vùng ASIA bằng IN (subquery lấy r_regionkey).
-- TODO


-- Bài 2.3
-- Customer có ít nhất một đơn hàng (IN). Đếm.
-- TODO


-- Bài 2.4
-- Customer có ít nhất một đơn hàng (EXISTS). So sánh với kết quả bài trước.
-- TODO


-- Bài 2.5
-- Customer KHÔNG có đơn hàng nào bằng NOT EXISTS. Đếm.
-- TODO


-- Bài 2.6
-- Part chưa từng xuất hiện trong lineitem (NOT EXISTS). Đếm.
-- TODO


-- Bài 2.7
-- Supplier có s_acctbal lớn hơn trung bình s_acctbal của toàn bộ supplier.
-- TODO


-- Bài 2.8
-- Derived table (subquery trong FROM): số đơn mỗi customer rồi lấy trung bình số đơn trên customer có đơn.
-- TODO


-- Bài 2.9
-- CTE đầu tiên: WITH don_theo_kh AS (...) SELECT ... liệt kê 10 customer có nhiều đơn nhất.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Viết lại bài "customer có từ 15 đơn trở lên" bằng subquery trong WHERE (IN + GROUP BY HAVING).
-- TODO


-- Bài 3.2
-- Viết lại cùng yêu cầu bằng CTE. So sánh độ dễ đọc.
-- TODO


-- Bài 3.3
-- Đơn hàng có tổng giá trị o_totalprice cao hơn trung bình của CÙNG customer (subquery tương quan). Lấy 10 dòng.
-- TODO


-- Bài 3.4
-- Part có p_retailprice cao hơn trung bình trong cùng p_brand (tương quan). Đếm.
-- TODO


-- Bài 3.5
-- Nhiều CTE: cte1 = doanh thu mỗi customer (join lineitem), cte2 = trung bình doanh thu. Liệt kê top 10 customer có doanh thu trên trung bình.
-- TODO


-- Bài 3.6
-- Nation có nhiều hơn 60 customer? (dùng subquery trong FROM hoặc CTE, rồi join lấy tên). Chỉnh ngưỡng theo dữ liệu nếu rỗng.
-- TODO


-- Bài 3.7
-- Supplier cung ứng ít nhất một part có p_size = 1 (EXISTS hai tầng hoặc IN).
-- TODO


-- Bài 3.8
-- ANY/ALL: đơn có o_totalprice lớn hơn MỌI đơn hàng của customer có c_custkey = 1 (dùng > ALL).
-- TODO


-- Bài 3.9
-- Dùng subquery trong SELECT: với mỗi nation, hiển thị tên và số customer (subquery tương quan trong danh sách cột).
-- TODO


-- Bài 3.10
-- Customer chưa đặt đơn nào trong năm 1996 (NOT EXISTS với điều kiện năm).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Customer đặt đơn năm 1995 NHƯNG không đặt đơn năm 1996 (EXISTS + NOT EXISTS).
-- TODO


-- Bài 4.2
-- Mỗi nation: customer có c_acctbal cao nhất (id và số dư). Cách: join với CTE max theo nation.
-- TODO


-- Bài 4.3
-- Part được bán (có trong lineitem) nhiều hơn mức trung bình về tổng l_quantity. Top 10.
-- TODO


-- Bài 4.4
-- CTE đệ quy: sinh dãy số 1..10 và dãy 10 ngày liên tiếp bắt đầu từ 1996-01-01.
-- TODO


-- Bài 4.5
-- Dùng CTE sinh dãy ngày để đếm đơn mỗi ngày trong tuần đầu của 1996-01 (kể cả ngày không có đơn bằng LEFT JOIN).
-- TODO


-- Bài 4.6
-- Top 3 customer mỗi nation theo tổng chi tiêu, KHÔNG dùng window (dùng subquery tương quan đếm số người cao hơn).
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán rồi chạy: SELECT * FROM customer WHERE c_custkey NOT IN (SELECT o_custkey FROM orders) trả bao nhiêu dòng? Bây giờ thử SELECT count(*) FROM customer WHERE c_custkey NOT IN (SELECT o_custkey FROM orders UNION ALL SELECT NULL).
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Subquery trả nhiều dòng khi dùng với =: dự đoán lỗi gì: WHERE c_nationkey = (SELECT n_nationkey FROM nation WHERE n_regionkey = 2). Sửa lại.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Scalar subquery rỗng trả NULL: dự đoán kết quả WHERE o_totalprice > (SELECT max(o_totalprice) FROM orders WHERE o_custkey = -1).
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.4
-- CTE có được "cache" không? Chạy EXPLAIN của một CTE được dùng hai lần và một CTE dùng một lần. Quan sát chữ CTE Scan / Materialize.
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.5
-- Dự đoán số dòng: SELECT count(*) FROM customer, nation (thiếu điều kiện).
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
-- Sửa lỗi thiếu alias: SELECT avg(n) FROM (SELECT count(*) n FROM orders GROUP BY o_custkey)
-- TODO


-- Bài 6.2
-- Sửa: SELECT c_name FROM customer WHERE c_custkey = (SELECT o_custkey FROM orders WHERE o_totalprice > 400000)
-- TODO


-- Bài 6.3
-- Sửa: WITH a AS (SELECT 1) SELECT * FROM b (tham chiếu tên CTE sai).
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (10 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Báo cáo: customer VIP = tổng chi tiêu thuộc top 10% (dùng CTE tính ngưỡng bằng percentile_cont(0.9)). Liệt kê 10 customer.
-- TODO


-- Bài 7.2
-- Part có giá bán lẻ cao hơn mức trung bình của chính supplier cung ứng nó (so với ps_supplycost trung bình của part đó): tìm part có p_retailprice < trung bình ps_supplycost (bán lỗ?).
-- TODO


-- Bài 7.3
-- Customer chỉ mua hàng bằng một l_shipmode duy nhất (toàn bộ lineitem của họ có cùng shipmode). Dùng HAVING count(DISTINCT ...) = 1. Đếm.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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
