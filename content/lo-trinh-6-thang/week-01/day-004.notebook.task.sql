-- =====================================================================
-- PHẦN 0 — KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | customer 150000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
SELECT 'region' AS bang, COUNT(*) AS so_dong FROM region   UNION ALL
SELECT 'nation',         COUNT(*)            FROM nation   UNION ALL
SELECT 'customer',       COUNT(*)            FROM customer UNION ALL
SELECT 'orders',         COUNT(*)            FROM orders   UNION ALL
SELECT 'lineitem',       COUNT(*)            FROM lineitem;


-- =====================================================================
-- PHẦN 1 — VÍ DỤ MẪU (đọc hiểu, đã có lời giải) (15 phút)
-- Đề: Khách hàng có số dư (c_acctbal) lớn hơn số dư trung bình.
-- =====================================================================

-- 1A. Subquery trong WHERE (trả về 1 giá trị — "scalar subquery")
SELECT c_custkey, c_name, c_acctbal
FROM customer
WHERE c_acctbal > (SELECT AVG(c_acctbal) FROM customer)
ORDER BY c_acctbal DESC
LIMIT 10;

-- 1B. CTE — đặt tên cho bước trung gian
WITH trung_binh AS (
    SELECT AVG(c_acctbal) AS so_du_tb
    FROM customer
)
SELECT c.c_custkey, c.c_name, c.c_acctbal
FROM customer c
CROSS JOIN trung_binh t          -- trung_binh chỉ có 1 dòng nên CROSS JOIN an toàn
WHERE c.c_acctbal > t.so_du_tb
ORDER BY c.c_acctbal DESC
LIMIT 10;

-- KỸ THUẬT KIỂM TRA HAI TRUY VẤN CÓ CÙNG KẾT QUẢ:
--   (A EXCEPT B) UNION ALL (B EXCEPT A)  → trả về 0 dòng nghĩa là giống nhau.
--   Lưu ý: bỏ ORDER BY / LIMIT khi so sánh.
(
    SELECT c_custkey FROM customer
    WHERE c_acctbal > (SELECT AVG(c_acctbal) FROM customer)
    EXCEPT
    SELECT c.c_custkey FROM customer c
    CROSS JOIN (SELECT AVG(c_acctbal) AS so_du_tb FROM customer) t
    WHERE c.c_acctbal > t.so_du_tb
)
UNION ALL
(
    SELECT c.c_custkey FROM customer c
    CROSS JOIN (SELECT AVG(c_acctbal) AS so_du_tb FROM customer) t
    WHERE c.c_acctbal > t.so_du_tb
    EXCEPT
    SELECT c_custkey FROM customer
    WHERE c_acctbal > (SELECT AVG(c_acctbal) FROM customer)
);
-- → Kỳ vọng: 0 dòng.


-- =====================================================================
-- PHẦN 2 — CẶP 1: LỌC THEO GIÁ TRỊ TỔNG HỢP (20 phút)
-- Đề: Đếm số đơn hàng có o_totalprice LỚN HƠN giá trị trung bình của mọi đơn.
--     Sau đó liệt kê 10 đơn lớn nhất trong số đó (mã đơn, ngày, tổng tiền).
-- =====================================================================

-- 2A. Subquery
-- TODO


-- 2B. CTE
-- TODO


-- KIỂM TRA: hai bản phải ra cùng con số đếm.
-- Câu hỏi tự kiểm: số đơn trên trung bình chiếm khoảng bao nhiêu % tổng số đơn?
--   Gần 50%, thấp hơn hay cao hơn? Vì sao? (gợi ý: phân phối giá trị đơn có lệch không)
-- TODO: viết câu tính tỉ lệ %

-- GHI CHÚ CẶP 1:
--   Bản nào dễ đọc hơn? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — CẶP 2: TỔNG HỢP HAI TẦNG (30 phút)
-- Đề: Trung bình MỖI KHÁCH trong từng phân khúc (c_mktsegment) chi tiêu bao nhiêu?
--     (chi tiêu của khách = SUM(o_totalprice) các đơn của khách đó)
-- Kết quả mong đợi: 5 dòng — phân khúc, số khách có mua, chi tiêu TB mỗi khách.
--
-- Gợi ý:
--   Tầng 1: GROUP BY khách  → mỗi khách 1 dòng, có tổng chi tiêu
--   Tầng 2: GROUP BY phân khúc → AVG của tổng chi tiêu ở tầng 1
--   Không làm được bằng 1 lần GROUP BY. Hãy thử nghĩ: AVG(o_totalprice) GROUP BY phân khúc
--   cho ra con số gì? Khác gì với đề bài?
-- =====================================================================

-- 3A. Subquery trong FROM (derived table)
-- TODO


-- 3B. CTE
-- TODO


-- 3C. (Bẫy) Viết thêm câu SAI: AVG(o_totalprice) GROUP BY c_mktsegment — chỉ 1 tầng.
--     So sánh con số với 3A/3B và giải thích sự khác nhau bằng 1–2 câu.
-- TODO


-- KIỂM TRA: dùng kỹ thuật EXCEPT ở Phần 1 so 3A và 3B → 0 dòng.
-- TODO


-- ĐO HIỆU NĂNG: chạy EXPLAIN ANALYZE cho 3A và 3B (mỗi bản 2–3 lần, lấy lần sau).
--   Total Time 3A: ...      Total Time 3B: ...
--   Plan hai bản có giống nhau không? (nhìn các ô HASH_GROUP_BY, HASH_JOIN)
-- TODO

-- GHI CHÚ CẶP 2:
--   ...


-- =====================================================================
-- PHẦN 4 — CẶP 3: NHIỀU BƯỚC NỐI TIẾP (40 phút)
-- Đề: Với MỖI QUỐC GIA, tìm khách hàng chi tiêu nhiều nhất.
--     Cột: tên quốc gia, tên khách, tổng chi tiêu. Sắp theo tên quốc gia.
-- Kết quả mong đợi: 25 dòng (nếu có khách đồng hạng thì có thể nhiều hơn — ghi chú lại).
--
-- Gợi ý 3 bước:
--   B1. chi_tieu_khach : mỗi khách → nation key, tổng chi tiêu
--   B2. max_quoc_gia   : mỗi quốc gia → mức chi tiêu cao nhất (từ B1)
--   B3. nối B1 với B2 (trùng quốc gia VÀ trùng mức chi tiêu) + nối customer, nation lấy tên
-- =====================================================================

-- 4A. Subquery (lồng nhau, không dùng WITH)
-- TODO


-- 4B. CTE (WITH chi_tieu_khach AS (...), max_quoc_gia AS (...) SELECT ...)
-- TODO


-- KIỂM TRA:
--   - Đếm số dòng kết quả: có đúng 25 không?
--   - Kiểm chứng tay 1 quốc gia: lấy tên 1 quốc gia bất kỳ, liệt kê top 3 khách theo
--     chi tiêu của quốc gia đó (ORDER BY ... DESC LIMIT 3) → người đứng đầu có khớp không?
-- TODO

-- GHI CHÚ CẶP 3:
--   Bản subquery có mấy tầng lồng? Đọc lại sau 1 tuần bạn có hiểu ngay không?
--   ...


-- =====================================================================
-- PHẦN 5 — BÀI THÊM: IN, EXISTS VÀ JOIN (20 phút)
-- Đề: Đếm số khách hàng có ÍT NHẤT MỘT đơn hàng với o_totalprice > 400000.
-- =====================================================================

-- 5A. Dùng IN
-- TODO


-- 5B. Dùng EXISTS (correlated subquery: subquery tham chiếu tới bảng bên ngoài)
-- TODO


-- 5C. Dùng JOIN + COUNT(*) — KHÔNG dùng DISTINCT. Kết quả có khớp 5A/5B không?
-- TODO


-- 5D. Sửa 5C cho đúng.
-- TODO

-- GHI CHÚ PHẦN 5:
--   Vì sao 5C sai? Liên hệ bẫy nhân bản dòng Ngày 003.
--   Khi nào nên dùng EXISTS thay vì JOIN?
--   ...


-- =====================================================================
-- PHẦN 6 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
--
-- 1. Khi nào subquery gọn hơn CTE?
--    ...
-- 2. Khi nào CTE rõ ràng hơn subquery?
--    ...
-- 3. Subquery và CTE có khác nhau về tốc độ không (theo số đo của bạn ở Cặp 2)?
--    ...
-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...
-- =====================================================================
