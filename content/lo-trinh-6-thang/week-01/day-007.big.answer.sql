-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 007 — ÔN TẬP TUẦN 1: TỔNG HỢP SQL VÀ THIẾT KẾ
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Ghi lại lỗi sai và 3 câu hỏi cần tìm hiểu.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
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
SELECT s.ten FROM sinh_vien s LEFT JOIN dang_ky d ON d.sv_id = s.id WHERE d.sv_id IS NULL;

-- Bài 2.2
-- Số sinh viên và điểm trung bình mỗi khóa học (kể cả khóa chưa ai đăng ký).
SELECT k.tieu_de, count(d.sv_id) AS so_sv, avg(d.diem) AS diem_tb FROM khoa_hoc k LEFT JOIN dang_ky d ON d.kh_id = k.id GROUP BY k.id, k.tieu_de ORDER BY 1;

-- Bài 2.3
-- Khóa học có từ 2 sinh viên trở lên.
SELECT k.tieu_de, count(*) FROM khoa_hoc k JOIN dang_ky d ON d.kh_id = k.id GROUP BY k.id, k.tieu_de HAVING count(*) >= 2;

-- Bài 2.4
-- [TPC-H] 10 đơn hàng lớn nhất năm 1996: o_orderkey, o_totalprice.
SELECT o_orderkey, o_totalprice FROM public.orders WHERE o_orderdate >= DATE '1996-01-01' AND o_orderdate < DATE '1997-01-01' ORDER BY o_totalprice DESC LIMIT 10;

-- Bài 2.5
-- [TPC-H] Số customer mỗi phân khúc, sắp xếp giảm dần.
SELECT c_mktsegment, count(*) FROM public.customer GROUP BY 1 ORDER BY 2 DESC;

-- Bài 2.6
-- [TPC-H] Tên nation và vùng của 10 supplier đầu tiên (theo s_suppkey).
SELECT s.s_suppkey, n.n_name, r.r_name FROM public.supplier s JOIN public.nation n ON n.n_nationkey = s.s_nationkey JOIN public.region r ON r.r_regionkey = n.n_regionkey ORDER BY s.s_suppkey LIMIT 10;

-- Bài 2.7
-- [TPC-H] Tổng doanh thu (l_extendedprice*(1-l_discount)) toàn bộ lineitem.
SELECT sum(l_extendedprice*(1-l_discount)) FROM public.lineitem;

-- Bài 2.8
-- [TPC-H] Số đơn theo từng o_orderpriority.
SELECT o_orderpriority, count(*) FROM public.orders GROUP BY 1 ORDER BY 1;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Sinh viên có điểm cao hơn điểm trung bình toàn bộ đăng ký (subquery).
SELECT s.ten, d.diem FROM dang_ky d JOIN sinh_vien s ON s.id = d.sv_id WHERE d.diem > (SELECT avg(diem) FROM dang_ky);

-- Bài 3.2
-- Khóa học không ai đăng ký bằng NOT EXISTS (có thể rỗng).
SELECT tieu_de FROM khoa_hoc k WHERE NOT EXISTS (SELECT 1 FROM dang_ky d WHERE d.kh_id = k.id);

-- Bài 3.3
-- CTE: top 2 khóa theo số sinh viên.
WITH dem AS (SELECT kh_id, count(*) n FROM dang_ky GROUP BY kh_id)
SELECT k.tieu_de, dem.n FROM dem JOIN khoa_hoc k ON k.id = dem.kh_id ORDER BY dem.n DESC, k.id LIMIT 2;

-- Bài 3.4
-- Tổng số tín chỉ đã đăng ký của từng sinh viên.
SELECT s.ten, coalesce(sum(k.so_tin_chi), 0) AS tin_chi FROM sinh_vien s LEFT JOIN dang_ky d ON d.sv_id = s.id LEFT JOIN khoa_hoc k ON k.id = d.kh_id GROUP BY s.id, s.ten ORDER BY 1;

-- Bài 3.5
-- [TPC-H] Doanh thu theo năm đặt hàng.
SELECT EXTRACT(YEAR FROM o.o_orderdate) AS nam, sum(l.l_extendedprice*(1-l.l_discount)) AS dt FROM public.orders o JOIN public.lineitem l ON l.l_orderkey = o.o_orderkey GROUP BY 1 ORDER BY 1;

-- Bài 3.6
-- [TPC-H] Customer chưa có đơn hàng nào (đếm).
SELECT count(*) FROM public.customer c WHERE NOT EXISTS (SELECT 1 FROM public.orders o WHERE o.o_custkey = c.c_custkey);

-- Bài 3.7
-- [TPC-H] Top 5 nation theo số đơn hàng.
SELECT n.n_name, count(*) AS so_don FROM public.orders o JOIN public.customer c ON c.c_custkey = o.o_custkey JOIN public.nation n ON n.n_nationkey = c.c_nationkey GROUP BY n.n_name ORDER BY so_don DESC LIMIT 5;

-- Bài 3.8
-- [TPC-H] l_shipmode có tỉ lệ giao trễ cao nhất (l_receiptdate > l_commitdate).
SELECT l_shipmode, 100.0 * count(*) FILTER (WHERE l_receiptdate > l_commitdate) / count(*) AS pct FROM public.lineitem GROUP BY 1 ORDER BY pct DESC LIMIT 1;

-- Bài 3.9
-- [TPC-H] Part có p_size lớn nhất và giá bán lẻ cao nhất trong nhóm size đó.
SELECT p_partkey, p_size, p_retailprice FROM public.part WHERE p_size = (SELECT max(p_size) FROM public.part) ORDER BY p_retailprice DESC LIMIT 1;

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (15 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- [TPC-H] Customer có tổng chi tiêu lớn hơn trung bình tổng chi tiêu của customer cùng nation. Đếm.
WITH tong AS (SELECT c.c_custkey, c.c_nationkey, sum(o.o_totalprice) AS t FROM public.customer c JOIN public.orders o ON o.o_custkey = c.c_custkey GROUP BY 1, 2)
   , tb AS (SELECT c_nationkey, avg(t) AS tb FROM tong GROUP BY c_nationkey)
SELECT count(*) FROM tong a JOIN tb USING (c_nationkey) WHERE a.t > tb.tb;
-- Tính trung bình mỗi nước một lần rồi join. Subquery tương quan trên CTE sẽ quét lại cả CTE cho từng khách, chạy rất lâu.

-- Bài 4.2
-- [TPC-H] Mỗi năm, vùng nào có doanh thu cao nhất (dùng CTE + subquery max).
WITH dt AS (
  SELECT EXTRACT(YEAR FROM o.o_orderdate) AS nam, r.r_name, sum(l.l_extendedprice*(1-l.l_discount)) AS d
  FROM public.lineitem l JOIN public.orders o ON o.o_orderkey = l.l_orderkey JOIN public.customer c ON c.c_custkey = o.o_custkey
  JOIN public.nation n ON n.n_nationkey = c.c_nationkey JOIN public.region r ON r.r_regionkey = n.n_regionkey GROUP BY 1, 2)
SELECT a.nam, a.r_name, a.d FROM dt a WHERE a.d = (SELECT max(b.d) FROM dt b WHERE b.nam = a.nam) ORDER BY a.nam;

-- Bài 4.3
-- [TPC-H] Supplier có tổng giá trị tồn kho ps_availqty*ps_supplycost nằm trong top 5.
SELECT s.s_suppkey, s.s_name, sum(ps.ps_availqty*ps.ps_supplycost) AS gt FROM public.supplier s JOIN public.partsupp ps ON ps.ps_suppkey = s.s_suppkey GROUP BY 1, 2 ORDER BY gt DESC LIMIT 5;

-- Bài 4.4
-- [TPC-H] Tỉ lệ % customer có ít nhất 1 đơn, theo từng phân khúc.
SELECT c.c_mktsegment, round(100.0 * count(o.o_custkey) / count(*), 1) AS pct
FROM public.customer c LEFT JOIN (SELECT DISTINCT o_custkey FROM public.orders) o ON o.o_custkey = c.c_custkey
GROUP BY 1 ORDER BY 1;
-- EXISTS đặt trong FILTER không được đổi thành join: chưa có index trên o_custkey thì mỗi khách quét lại cả bảng orders.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: AVG(diem) của khóa Cloud là bao nhiêu (có 1 điểm NULL và 1 điểm 5)?
SELECT avg(d.diem) FROM dang_ky d JOIN khoa_hoc k ON k.id = d.kh_id WHERE k.tieu_de = 'Cloud';
-- Giải thích: AVG bỏ NULL nên = 5, không phải 2.5.

-- Bài 5.2
-- LỖI MONG ĐỢI: đăng ký trùng (1, 1) lần hai, và điểm 11.
INSERT INTO dang_ky VALUES (1, 1, 7);
INSERT INTO dang_ky VALUES (4, 1, 11);

-- Bài 5.3
-- [TPC-H] Dự đoán: SELECT count(*) FROM orders WHERE o_orderdate BETWEEN '1995-01-01' AND '1995-12-31' có bằng đếm bằng >=/< không (cột date)?
SELECT (SELECT count(*) FROM public.orders WHERE o_orderdate BETWEEN DATE '1995-01-01' AND DATE '1995-12-31') = (SELECT count(*) FROM public.orders WHERE o_orderdate >= DATE '1995-01-01' AND o_orderdate < DATE '1996-01-01') AS bang_nhau;
-- Giải thích: Với kiểu date thì bằng nhau (true).

-- Bài 5.4
-- [TPC-H] Dự đoán số dòng: LEFT JOIN customer-orders có COUNT(*) khác COUNT(o_orderkey) bao nhiêu?
SELECT (SELECT count(*) FROM public.customer c LEFT JOIN public.orders o ON o.o_custkey = c.c_custkey) AS dem_sao, (SELECT count(o.o_orderkey) FROM public.customer c LEFT JOIN public.orders o ON o.o_custkey = c.c_custkey) AS dem_cot;
-- Giải thích: Chênh lệch = số customer không có đơn (mỗi người đóng góp 1 dòng giả).

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SELECT c_mktsegment, avg(c_acctbal) FROM customer WHERE avg(c_acctbal) > 4000 GROUP BY c_mktsegment
SELECT c_mktsegment, avg(c_acctbal) FROM public.customer GROUP BY c_mktsegment HAVING avg(c_acctbal) > 4000;

-- Bài 6.2
-- Sửa: SELECT * FROM orders o JOIN customer c WHERE o.o_custkey = c.c_custkey LIMIT 5
SELECT * FROM public.orders o JOIN public.customer c ON o.o_custkey = c.c_custkey LIMIT 5;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (10 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết báo cáo "Top 5 khách hàng của mỗi phân khúc" bằng subquery tương quan hoặc window (tự chọn). Cột: phân khúc, c_custkey, tổng chi tiêu.
WITH tong AS (SELECT c.c_mktsegment, c.c_custkey, sum(o.o_totalprice) AS t FROM public.customer c JOIN public.orders o ON o.o_custkey = c.c_custkey GROUP BY 1, 2)
SELECT * FROM (SELECT *, row_number() OVER (PARTITION BY c_mktsegment ORDER BY t DESC) AS rn FROM tong) x WHERE rn <= 5 ORDER BY c_mktsegment, rn;
-- Giải thích: Window function sẽ học kỹ ở phần sau; bài này chỉ cho thấy cách nhanh gọn hơn subquery tương quan.

-- Bài 7.2
-- Tự đánh giá: liệt kê 3 chủ đề SQL bạn còn lúng túng nhất sau tuần 1 (viết thành comment) và 3 câu hỏi cần tìm hiểu.
SELECT 'Viết ở comment: 3 chủ đề lúng túng + 3 câu hỏi' AS ghi_chu;
-- Giải thích: Mục đích là biết mình yếu ở đâu để ôn tuần sau.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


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

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • AVG bỏ NULL nên = 5, không phải 2.5.
--   • Với kiểu date thì bằng nhau (true).
--   • Chênh lệch = số customer không có đơn (mỗi người đóng góp 1 dòng giả).


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
