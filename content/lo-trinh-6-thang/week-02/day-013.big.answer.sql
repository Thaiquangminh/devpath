-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 013 — PHÂN TRANG: OFFSET/LIMIT VÀ KEYSET (SEEK) PAGINATION
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Chọn cách phân trang cho một endpoint và nêu trade-off.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: So sánh hai kiểu phân trang trên lab.orders (khoảng 1.5 triệu dòng ở scale lớn). Ghi lại Execution Time và số dòng bị đọc.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE UNIQUE INDEX ux_o_key ON lab.orders (o_orderkey);
CREATE INDEX idx_o_date_key ON lab.orders (o_orderdate DESC, o_orderkey DESC);
VACUUM (ANALYZE) lab.orders;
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
-- Trang 1 bằng OFFSET: 20 đơn mới nhất (ORDER BY o_orderdate DESC, o_orderkey DESC).
SELECT o_orderkey, o_orderdate, o_totalprice FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 0;

-- Ví dụ 2:
-- Trang 5 bằng OFFSET (mỗi trang 20 dòng).
SELECT o_orderkey, o_orderdate FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 80;


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (25 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Tại sao phải có tiêu chí sắp xếp ổn định (thêm o_orderkey làm tie-breaker)? Thử bỏ o_orderkey và so sánh hai lần chạy với OFFSET.
SELECT o_orderkey FROM lab.orders ORDER BY o_orderdate DESC LIMIT 5 OFFSET 0;
SELECT o_orderkey FROM lab.orders ORDER BY o_orderdate DESC LIMIT 5 OFFSET 5;
-- Giải thích: Nếu nhiều dòng cùng o_orderdate, thứ tự không xác định nên trang có thể trùng/thiếu dòng.

-- Bài 2.2
-- EXPLAIN ANALYZE trang 1 và trang 10000 (OFFSET 199980) bằng OFFSET. Dòng nào bị đọc?
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 0;
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 199980;
-- Giải thích: OFFSET phải đọc và bỏ toàn bộ dòng đứng trước; trang sâu chậm tuyến tính.

-- Bài 2.3
-- Lấy trang kế tiếp bằng keyset: biết dòng cuối trang trước là (o_orderdate, o_orderkey) = (D, K), viết truy vấn lấy 20 dòng tiếp theo bằng so sánh hàng.
WITH last AS (SELECT o_orderdate d, o_orderkey k FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 1 OFFSET 19)
SELECT o.o_orderkey, o.o_orderdate FROM lab.orders o, last WHERE (o.o_orderdate, o.o_orderkey) < (last.d, last.k) ORDER BY o.o_orderdate DESC, o.o_orderkey DESC LIMIT 20;
-- Giải thích: So sánh hàng (a,b) < (x,y) khớp thứ tự từ điển; dùng được index (o_orderdate DESC, o_orderkey DESC).

-- Bài 2.4
-- EXPLAIN ANALYZE keyset ở trang sâu với giá trị cố định (1994-01-01, 3000000) và so sánh với OFFSET sâu.
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE (o_orderdate, o_orderkey) < (DATE '1994-01-01', 3000000) ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20;
-- Giải thích: Thời gian gần như không đổi dù trang sâu thế nào.

-- Bài 2.5
-- Đếm tổng số trang bằng count(*): vì sao tốn kém? EXPLAIN ANALYZE.
EXPLAIN ANALYZE SELECT count(*) FROM lab.orders;
-- Giải thích: Cần quét toàn bảng/index; thường thay bằng "có trang sau hay không" (lấy LIMIT 21).

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Kỹ thuật has_next: lấy 21 dòng thay vì 20 để biết còn trang sau không; trả cờ has_next.
WITH p AS (SELECT o_orderkey, o_orderdate FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 21)
SELECT (SELECT count(*) FROM p) > 20 AS has_next, (SELECT count(*) FROM (SELECT * FROM p LIMIT 20) x) AS so_dong_tra_ve;

-- Bài 3.2
-- Keyset đơn giản với cột duy nhất: phân trang theo o_orderkey tăng dần, trang kế dùng o_orderkey > last.
SELECT o_orderkey FROM lab.orders WHERE o_orderkey > 1000 ORDER BY o_orderkey LIMIT 20;

-- Bài 3.3
-- Phân trang ngược (trang trước): dùng điều kiện > rồi sắp ngược, rồi đảo lại kết quả bằng subquery.
SELECT * FROM (SELECT o_orderkey, o_orderdate FROM lab.orders WHERE (o_orderdate, o_orderkey) > (DATE '1996-01-01', 1000) ORDER BY o_orderdate ASC, o_orderkey ASC LIMIT 20) t ORDER BY o_orderdate DESC, o_orderkey DESC;
-- Giải thích: Quét ngược rồi đảo kết quả cho đúng hướng hiển thị.

-- Bài 3.4
-- Keyset có bộ lọc: chỉ đơn trạng thái 'O', phân trang theo (o_orderdate DESC, o_orderkey DESC). Cần index gì?
CREATE INDEX idx_o_open_page ON lab.orders (o_orderdate DESC, o_orderkey DESC) WHERE o_orderstatus = 'O';
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderstatus = 'O' AND (o_orderdate, o_orderkey) < (DATE '1998-01-01', 3000000) ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20;

-- Bài 3.5
-- Cursor token: biểu diễn (o_orderdate, o_orderkey) thành chuỗi base64 và giải mã lại bằng SQL.
SELECT encode(convert_to('1996-01-01|1000', 'UTF8'), 'base64') AS token, convert_from(decode(encode(convert_to('1996-01-01|1000', 'UTF8'), 'base64'), 'base64'), 'UTF8') AS giai_ma;
-- Giải thích: Token nên ký/mã hóa để client không sửa đổi tùy tiện (làm ở tầng ứng dụng).

-- Bài 3.6
-- Giới hạn kích thước trang: viết biểu thức LEAST(GREATEST(x,1),100) để ép page size về [1,100].
SELECT x, LEAST(GREATEST(x, 1), 100) AS page_size FROM (VALUES (-5), (0), (20), (500)) v(x);
-- Giải thích: Luôn kiểm soát page size phía server.

-- Bài 3.7
-- Window function row_number() không thay thế được keyset: EXPLAIN ANALYZE phân trang dạng row_number() BETWEEN 199981 AND 200000.
EXPLAIN ANALYZE SELECT * FROM (SELECT *, row_number() OVER (ORDER BY o_orderdate DESC, o_orderkey DESC) rn FROM lab.orders) t WHERE rn BETWEEN 199981 AND 200000;
-- Giải thích: Vẫn phải đánh số mọi dòng phía trước.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Keyset hai cột với hướng sắp xếp lẫn lộn (o_orderdate DESC, o_orderkey ASC). Viết điều kiện trang kế đúng.
SELECT o_orderkey, o_orderdate FROM lab.orders WHERE o_orderdate < DATE '1996-01-01' OR (o_orderdate = DATE '1996-01-01' AND o_orderkey > 1000) ORDER BY o_orderdate DESC, o_orderkey ASC LIMIT 20;
-- Giải thích: So sánh hàng không dùng được khi hướng lẫn lộn; phải mở rộng thành OR.

-- Bài 4.2
-- Keyset với cột có thể NULL: thiết kế quy tắc xử lý (NULLS LAST) bằng ví dụ với bảng nhỏ.
CREATE TABLE lab.p (id int PRIMARY KEY, v int);
INSERT INTO lab.p VALUES (1,10),(2,NULL),(3,5),(4,NULL),(5,10);
SELECT * FROM lab.p ORDER BY v DESC NULLS LAST, id;
SELECT * FROM lab.p WHERE v IS NULL AND id > 2 ORDER BY id;
-- Giải thích: Với NULL phải thêm nhánh riêng cho điều kiện trang kế.

-- Bài 4.3
-- Tìm kiếm kết hợp: lọc theo khoảng ngày + keyset. Viết truy vấn và EXPLAIN.
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_orderdate BETWEEN DATE '1995-01-01' AND DATE '1995-12-31' AND (o_orderdate, o_orderkey) < (DATE '1995-06-01', 1000000) ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20;

-- Bài 4.4
-- Đo cụ thể: trang 1, 100, 1000, 10000 bằng OFFSET; ghi bảng thời gian (chạy từng EXPLAIN ANALYZE).
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 0;
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 1980;
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 19980;
EXPLAIN ANALYZE SELECT * FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 20 OFFSET 199980;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: dữ liệu bị chèn thêm giữa hai lần xem trang thì OFFSET gây hiện tượng gì? Mô phỏng.
BEGIN;
SELECT o_orderkey FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 3 OFFSET 0;
INSERT INTO lab.orders SELECT 99999999, o_custkey, o_orderstatus, o_totalprice, DATE '2099-01-01', o_orderpriority, o_clerk, o_shippriority, o_comment FROM lab.orders LIMIT 1;
SELECT o_orderkey FROM lab.orders ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 3 OFFSET 3;
ROLLBACK;
-- Giải thích: Dòng mới đẩy các dòng xuống: trang 2 lặp lại dòng cuối trang 1. Keyset không bị.

-- Bài 5.2
-- Dự đoán: nếu chỉ dùng điều kiện o_orderdate < last_date (thiếu tie-breaker), có mất dòng không?
SELECT o_orderdate, count(*) FROM lab.orders GROUP BY 1 HAVING count(*) > 1 ORDER BY 2 DESC LIMIT 3;
-- Giải thích: Các dòng cùng ngày bị bỏ sót nếu dùng < thay vì so sánh hàng.

-- Bài 5.3
-- Dự đoán: OFFSET lớn hơn tổng số dòng trả về gì?
SELECT * FROM lab.orders ORDER BY o_orderkey LIMIT 20 OFFSET 1000000000;
-- Giải thích: Trả về 0 dòng, không lỗi.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (10 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: SELECT * FROM lab.orders LIMIT 20 OFFSET -5 — cách chặn offset âm ở phía server.
SELECT * FROM lab.orders ORDER BY o_orderkey LIMIT 20 OFFSET GREATEST(0, 5);

-- Bài 6.2
-- Sửa lỗi: WHERE (o_orderdate, o_orderkey) < ('1996-01-01') thiếu một phần tử của hàng.
SELECT * FROM lab.orders WHERE (o_orderdate, o_orderkey) < (DATE '1996-01-01', 1000) ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 5;
-- Giải thích: Hai vế của so sánh hàng phải cùng số phần tử.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Thiết kế API danh sách mèo của CatHub: GET /cats?limit=20&cursor=... Viết truy vấn SQL parameterized (dùng PREPARE) với keyset theo (tao_luc DESC, id DESC) trên bảng giả lập.
CREATE TABLE lab.cats AS SELECT o_orderkey AS id, o_orderdate::timestamptz AS tao_luc, o_comment AS ten FROM lab.orders LIMIT 100000;
CREATE INDEX idx_cats_page ON lab.cats (tao_luc DESC, id DESC);
ANALYZE lab.cats;
PREPARE trang_meo (timestamptz, bigint, int) AS SELECT id, ten, tao_luc FROM lab.cats WHERE (tao_luc, id) < ($1, $2) ORDER BY tao_luc DESC, id DESC LIMIT $3;
EXECUTE trang_meo ('2099-01-01', 9223372036854775807, 20);
-- Giải thích: Trang đầu dùng cursor "vô cực"; các trang sau truyền (tao_luc, id) của dòng cuối trang trước.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Phân trang: OFFSET/LIMIT và keyset (seek) pagination" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Chọn cách phân trang cho một endpoint và nêu trade-off.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Nếu nhiều dòng cùng o_orderdate, thứ tự không xác định nên trang có thể trùng/thiếu dòng.
--   • OFFSET phải đọc và bỏ toàn bộ dòng đứng trước; trang sâu chậm tuyến tính.
--   • So sánh hàng (a,b) < (x,y) khớp thứ tự từ điển; dùng được index (o_orderdate DESC, o_orderkey DESC).


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
