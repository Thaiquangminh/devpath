-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 004 — SUBQUERY VÀ CTE
-- Dữ liệu: TPC-H (sf=1) trong tpch.db — DuckDB / DBeaver
-- Nhớ gắn kết nối: Ctrl+9 → tpch.db, Ctrl+0 → main
--
-- Lưu ý: đáp án là MỘT cách viết đúng. Bài của bạn viết khác vẫn đúng
-- nếu ra cùng kết quả (dùng kỹ thuật EXCEPT ở Phần 1 để so).
-- =====================================================================


-- =====================================================================
-- CẶP 1 — LỌC THEO GIÁ TRỊ TỔNG HỢP
-- =====================================================================

-- 2A. Subquery ------------------------------------------------------
-- Đếm:
SELECT COUNT(*) AS so_don_tren_tb
FROM orders
WHERE o_totalprice > (SELECT AVG(o_totalprice) FROM orders);

-- 10 đơn lớn nhất:
SELECT o_orderkey  AS ma_don,
       o_orderdate AS ngay_dat,
       o_totalprice AS tong_tien
FROM orders
WHERE o_totalprice > (SELECT AVG(o_totalprice) FROM orders)
ORDER BY o_totalprice DESC
LIMIT 10;

-- 2B. CTE -----------------------------------------------------------
WITH trung_binh AS (
    SELECT AVG(o_totalprice) AS gia_tri_tb
    FROM orders
)
SELECT COUNT(*) AS so_don_tren_tb
FROM orders o
CROSS JOIN trung_binh t
WHERE o.o_totalprice > t.gia_tri_tb;

WITH trung_binh AS (
    SELECT AVG(o_totalprice) AS gia_tri_tb
    FROM orders
)
SELECT o.o_orderkey  AS ma_don,
       o.o_orderdate AS ngay_dat,
       o.o_totalprice AS tong_tien
FROM orders o
CROSS JOIN trung_binh t
WHERE o.o_totalprice > t.gia_tri_tb
ORDER BY o.o_totalprice DESC
LIMIT 10;

-- Tỉ lệ % đơn trên trung bình -----------------------------------------
WITH trung_binh AS (
    SELECT AVG(o_totalprice) AS gia_tri_tb FROM orders
)
SELECT COUNT(*) AS tong_so_don,
       SUM(CASE WHEN o.o_totalprice > t.gia_tri_tb THEN 1 ELSE 0 END) AS so_don_tren_tb,
       ROUND(100.0 * SUM(CASE WHEN o.o_totalprice > t.gia_tri_tb THEN 1 ELSE 0 END)
                   / COUNT(*), 2) AS ty_le_phan_tram
FROM orders o
CROSS JOIN trung_binh t;
-- Giải thích: tỉ lệ thường THẤP HƠN 50% một chút. Phân phối giá trị đơn bị lệch phải:
-- số ít đơn rất lớn kéo trung bình (AVG) lên cao hơn trung vị, nên số đơn vượt trung bình
-- ít hơn một nửa. Bài học: "trên trung bình" không có nghĩa là "nửa trên".
-- (Muốn chia đúng nửa thì so với trung vị: MEDIAN(o_totalprice) trong DuckDB.)

-- GHI CHÚ CẶP 1 (mẫu):
--   Subquery gọn hơn: điều kiện chỉ cần 1 giá trị, đọc như câu nói tự nhiên
--   "giá lớn hơn trung bình". CTE ở đây dài hơn mà không rõ ràng hơn.
--   CTE chỉ có lợi khi dùng lại giá trị trung bình nhiều lần (như câu tính tỉ lệ).


-- =====================================================================
-- CẶP 2 — TỔNG HỢP HAI TẦNG
-- =====================================================================

-- 3A. Subquery trong FROM --------------------------------------------
SELECT s.c_mktsegment            AS phan_khuc,
       COUNT(*)                  AS so_khach_co_mua,
       ROUND(AVG(s.chi_tieu), 2) AS chi_tieu_tb_moi_khach
FROM (
    SELECT c.c_custkey,
           c.c_mktsegment,
           SUM(o.o_totalprice) AS chi_tieu
    FROM customer c
    JOIN orders o ON o.o_custkey = c.c_custkey
    GROUP BY c.c_custkey, c.c_mktsegment
) s
GROUP BY s.c_mktsegment
ORDER BY s.c_mktsegment;

-- 3B. CTE -----------------------------------------------------------
WITH chi_tieu_khach AS (
    SELECT c.c_custkey,
           c.c_mktsegment,
           SUM(o.o_totalprice) AS chi_tieu
    FROM customer c
    JOIN orders o ON o.o_custkey = c.c_custkey
    GROUP BY c.c_custkey, c.c_mktsegment
)
SELECT c_mktsegment            AS phan_khuc,
       COUNT(*)                AS so_khach_co_mua,
       ROUND(AVG(chi_tieu), 2) AS chi_tieu_tb_moi_khach
FROM chi_tieu_khach
GROUP BY c_mktsegment
ORDER BY c_mktsegment;
-- Kết quả: 5 dòng; tổng cột so_khach_co_mua ≈ 100.000
-- (khoảng 1/3 khách không có đơn nên bị INNER JOIN loại — đúng ý "khách có mua").
-- Nếu muốn tính cả khách chưa mua (chi tiêu = 0): đổi thành LEFT JOIN và
-- dùng COALESCE(SUM(o.o_totalprice), 0) → chi tiêu trung bình sẽ giảm khoảng 1/3.

-- 3C. Câu SAI: chỉ 1 tầng --------------------------------------------
SELECT c.c_mktsegment                AS phan_khuc,
       ROUND(AVG(o.o_totalprice), 2) AS gia_tri_tb_moi_DON
FROM customer c
JOIN orders o ON o.o_custkey = c.c_custkey
GROUP BY c.c_mktsegment
ORDER BY c.c_mktsegment;
-- Giải thích: AVG ở đây chia cho SỐ ĐƠN, nên ra giá trị trung bình mỗi ĐƠN,
-- không phải mỗi KHÁCH. Mỗi khách có mua trung bình ~15 đơn
-- (1,5 triệu đơn / ~100 nghìn khách) nên con số 3C nhỏ hơn 3A/3B khoảng 15 lần.
-- Câu chạy không lỗi nhưng trả lời sai câu hỏi → loại lỗi nguy hiểm nhất.

-- KIỂM TRA 3A = 3B ----------------------------------------------------
-- (dùng ROUND ở cả hai bên để tránh lệch ở chữ số thập phân cuối)
WITH a AS (
    SELECT s.c_mktsegment, COUNT(*) AS n, ROUND(AVG(s.chi_tieu), 2) AS tb
    FROM (
        SELECT c.c_custkey, c.c_mktsegment, SUM(o.o_totalprice) AS chi_tieu
        FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey
        GROUP BY c.c_custkey, c.c_mktsegment
    ) s
    GROUP BY s.c_mktsegment
),
ctk AS (
    SELECT c.c_custkey, c.c_mktsegment, SUM(o.o_totalprice) AS chi_tieu
    FROM customer c JOIN orders o ON o.o_custkey = c.c_custkey
    GROUP BY c.c_custkey, c.c_mktsegment
),
b AS (
    SELECT c_mktsegment, COUNT(*) AS n, ROUND(AVG(chi_tieu), 2) AS tb
    FROM ctk
    GROUP BY c_mktsegment
)
(SELECT * FROM a EXCEPT SELECT * FROM b)
UNION ALL
(SELECT * FROM b EXCEPT SELECT * FROM a);
-- → Kỳ vọng: 0 dòng.

-- ĐO HIỆU NĂNG --------------------------------------------------------
-- Chạy riêng từng câu, mỗi câu 2–3 lần, lấy lần sau:
--   EXPLAIN ANALYZE <câu 3A>;
--   EXPLAIN ANALYZE <câu 3B>;
-- Kết quả mong đợi: Total Time gần như bằng nhau, plan giống hệt nhau
-- (TABLE_SCAN orders/customer → HASH_JOIN → HASH_GROUP_BY → HASH_GROUP_BY).
-- Lý do: CTE chỉ dùng 1 lần sẽ được DuckDB (và PostgreSQL 12+) "gộp" thẳng vào
-- truy vấn chính, y như subquery. CTE là công cụ để DỄ ĐỌC, không phải để chạy nhanh hơn.

-- GHI CHÚ CẶP 2 (mẫu):
--   CTE dễ đọc hơn: đọc từ trên xuống — "tính chi tiêu từng khách, rồi lấy trung bình
--   theo phân khúc". Subquery bắt phải đọc từ trong ra ngoài.
--   Tốc độ như nhau.


-- =====================================================================
-- CẶP 3 — NHIỀU BƯỚC NỐI TIẾP
-- =====================================================================

-- 4A. Subquery (không dùng WITH) --------------------------------------
SELECT n.n_name      AS quoc_gia,
       c.c_name      AS khach_hang,
       ctk.chi_tieu  AS tong_chi_tieu
FROM (
    -- B1: chi tiêu từng khách
    SELECT o.o_custkey AS custkey, c2.c_nationkey AS nationkey,
           SUM(o.o_totalprice) AS chi_tieu
    FROM orders o
    JOIN customer c2 ON c2.c_custkey = o.o_custkey
    GROUP BY o.o_custkey, c2.c_nationkey
) ctk
JOIN (
    -- B2: mức chi cao nhất mỗi quốc gia — phải VIẾT LẠI B1 bên trong!
    SELECT x.nationkey, MAX(x.chi_tieu) AS max_chi_tieu
    FROM (
        SELECT o.o_custkey AS custkey, c3.c_nationkey AS nationkey,
               SUM(o.o_totalprice) AS chi_tieu
        FROM orders o
        JOIN customer c3 ON c3.c_custkey = o.o_custkey
        GROUP BY o.o_custkey, c3.c_nationkey
    ) x
    GROUP BY x.nationkey
) m ON m.nationkey = ctk.nationkey
   AND m.max_chi_tieu = ctk.chi_tieu
JOIN customer c ON c.c_custkey  = ctk.custkey
JOIN nation   n ON n.n_nationkey = ctk.nationkey
ORDER BY n.n_name;

-- 4B. CTE -----------------------------------------------------------
WITH chi_tieu_khach AS (          -- B1
    SELECT o.o_custkey AS custkey,
           c.c_nationkey AS nationkey,
           SUM(o.o_totalprice) AS chi_tieu
    FROM orders o
    JOIN customer c ON c.c_custkey = o.o_custkey
    GROUP BY o.o_custkey, c.c_nationkey
),
max_quoc_gia AS (                 -- B2: dùng lại B1, không phải viết lại
    SELECT nationkey, MAX(chi_tieu) AS max_chi_tieu
    FROM chi_tieu_khach
    GROUP BY nationkey
)
SELECT n.n_name      AS quoc_gia,  -- B3
       c.c_name      AS khach_hang,
       ctk.chi_tieu  AS tong_chi_tieu
FROM chi_tieu_khach ctk
JOIN max_quoc_gia m ON m.nationkey    = ctk.nationkey
                   AND m.max_chi_tieu = ctk.chi_tieu
JOIN customer c ON c.c_custkey   = ctk.custkey
JOIN nation   n ON n.n_nationkey = ctk.nationkey
ORDER BY n.n_name;
-- Kết quả: 25 dòng. (Nếu 2 khách cùng quốc gia có chi tiêu bằng hệt nhau thì cả hai
-- đều hiện → hơn 25 dòng. So sánh bằng "=" ở đây an toàn vì o_totalprice là DECIMAL,
-- SUM ra số chính xác, không bị sai số như số thực FLOAT.)

-- KIỂM TRA ------------------------------------------------------------
-- a) Đếm số dòng: bọc 4B lại và COUNT
WITH chi_tieu_khach AS (
    SELECT o.o_custkey AS custkey, c.c_nationkey AS nationkey, SUM(o.o_totalprice) AS chi_tieu
    FROM orders o JOIN customer c ON c.c_custkey = o.o_custkey
    GROUP BY o.o_custkey, c.c_nationkey
),
max_quoc_gia AS (
    SELECT nationkey, MAX(chi_tieu) AS max_chi_tieu FROM chi_tieu_khach GROUP BY nationkey
)
SELECT COUNT(*) AS so_dong
FROM chi_tieu_khach ctk
JOIN max_quoc_gia m ON m.nationkey = ctk.nationkey AND m.max_chi_tieu = ctk.chi_tieu;
-- → Kỳ vọng: 25

-- b) Kiểm chứng tay 1 quốc gia (VIETNAM): người đứng đầu phải trùng với kết quả 4B
SELECT c.c_name, SUM(o.o_totalprice) AS chi_tieu
FROM customer c
JOIN nation n ON n.n_nationkey = c.c_nationkey
JOIN orders o ON o.o_custkey   = c.c_custkey
WHERE n.n_name = 'VIETNAM'
GROUP BY c.c_custkey, c.c_name
ORDER BY chi_tieu DESC
LIMIT 3;

-- XEM TRƯỚC (Ngày sau sẽ học): window function giải bài này gọn hơn nhiều
SELECT quoc_gia, khach_hang, tong_chi_tieu
FROM (
    SELECT n.n_name AS quoc_gia,
           c.c_name AS khach_hang,
           SUM(o.o_totalprice) AS tong_chi_tieu,
           RANK() OVER (PARTITION BY n.n_name ORDER BY SUM(o.o_totalprice) DESC) AS hang
    FROM orders o
    JOIN customer c ON c.c_custkey   = o.o_custkey
    JOIN nation   n ON n.n_nationkey = c.c_nationkey
    GROUP BY n.n_name, c.c_custkey, c.c_name
) t
WHERE hang = 1
ORDER BY quoc_gia;

-- GHI CHÚ CẶP 3 (mẫu):
--   Bản subquery có 3 tầng lồng VÀ phải chép lại toàn bộ bước B1 hai lần.
--   Sửa logic B1 thì phải sửa ở 2 chỗ → dễ quên, dễ sai lệch.
--   Bản CTE: mỗi bước có tên, đọc từ trên xuống, B1 viết đúng 1 lần.
--   → Khi một kết quả trung gian được dùng từ 2 chỗ trở lên: chọn CTE.


-- =====================================================================
-- PHẦN 5 — IN, EXISTS VÀ JOIN
-- =====================================================================

-- 5A. IN
SELECT COUNT(*) AS so_khach
FROM customer
WHERE c_custkey IN (
    SELECT o_custkey FROM orders WHERE o_totalprice > 400000
);

-- 5B. EXISTS (correlated: subquery tham chiếu c.c_custkey của truy vấn ngoài)
SELECT COUNT(*) AS so_khach
FROM customer c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.o_custkey = c.c_custkey
      AND o.o_totalprice > 400000
);

-- 5C. JOIN + COUNT(*) — SAI
SELECT COUNT(*) AS so_khach_SAI
FROM customer c
JOIN orders o ON o.o_custkey = c.c_custkey
WHERE o.o_totalprice > 400000;
-- Kết quả LỚN HƠN 5A/5B: khách có 3 đơn trên 400k bị đếm 3 lần.
-- Thực chất câu này đếm SỐ ĐƠN, không phải số khách.

-- 5D. Sửa lại
SELECT COUNT(DISTINCT c.c_custkey) AS so_khach
FROM customer c
JOIN orders o ON o.o_custkey = c.c_custkey
WHERE o.o_totalprice > 400000;
-- → Bằng 5A và 5B.

-- GHI CHÚ PHẦN 5 (mẫu):
--   5C sai vì quan hệ customer–orders là 1–nhiều: JOIN nhân mỗi khách lên theo số đơn
--   khớp điều kiện — đúng bẫy nhân bản dòng của Ngày 003.
--   IN / EXISTS chỉ hỏi "có hay không", không nhân dòng → không cần DISTINCT.
--   Dùng EXISTS / IN khi chỉ cần LỌC theo bảng khác mà không lấy cột của bảng đó.
--   Dùng JOIN khi cần LẤY CỘT từ bảng kia (ví dụ hiện cả giá trị đơn).
--   Cẩn thận NOT IN: nếu subquery trả về NULL thì NOT IN ra 0 dòng → ưu tiên NOT EXISTS.


-- =====================================================================
-- PHẦN 6 — TỔNG KẾT (mẫu trả lời)
--
-- 1. Subquery gọn hơn khi: chỉ cần 1 giá trị hoặc 1 danh sách để lọc
--    (WHERE x > (SELECT AVG...), WHERE id IN (...)), logic 1 bước, dùng 1 lần.
--
-- 2. CTE rõ ràng hơn khi: có từ 2 bước trở lên; kết quả trung gian được dùng lại
--    nhiều lần; muốn đặt tên cho từng bước để người khác (và chính mình sau này) đọc hiểu;
--    muốn chạy thử từng bước khi gỡ lỗi (chạy riêng câu SELECT bên trong CTE).
--
-- 3. Tốc độ: với CTE dùng 1 lần, DuckDB / PostgreSQL 12+ gộp CTE vào truy vấn chính
--    nên plan và thời gian như subquery. Chọn theo độ dễ đọc, rồi đo bằng
--    EXPLAIN ANALYZE nếu nghi ngờ — đúng nguyên tắc "đo trước khi tối ưu" của lộ trình.
--
-- 4. Lỗi sai hay gặp:
--    - Dùng AVG một tầng (3C) → ra trung bình mỗi đơn thay vì mỗi khách.
--    - JOIN rồi COUNT(*) (5C) → đếm số đơn thay vì số khách.
--    - Quên gắn kết nối cho script trong DBeaver → "No active connection".
-- =====================================================================
