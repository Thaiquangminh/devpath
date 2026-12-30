-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 012 — N+1 QUERY: NHẬN DIỆN, ĐO VÀ SỬA BẰNG JOIN / BATCH / PROJECTION
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đề xuất cách xử lý bằng join/projection/batch.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Mô phỏng một API "danh sách khách + đơn gần nhất". Đếm số query bằng bảng nhật ký và đo thời gian trên bản sao lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.orders, lab.customer, lab.qlog;
CREATE TABLE lab.orders AS SELECT * FROM public.orders;
CREATE TABLE lab.customer AS SELECT * FROM public.customer;
CREATE INDEX ON lab.orders (o_custkey, o_orderdate DESC);
CREATE UNIQUE INDEX ON lab.customer (c_custkey);
CREATE TABLE lab.qlog (n serial, nhan text);
ANALYZE lab.orders; ANALYZE lab.customer;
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
-- N+1 là gì? Viết 1 query lấy 20 khách, rồi (trong comment) mô tả 20 query phụ lấy đơn của từng khách.
SELECT c_custkey, c_name FROM lab.customer ORDER BY c_custkey LIMIT 20;
-- Giải thích: 1 query danh sách + N query con = N+1 round trip.

-- Ví dụ 2:
-- Một query con điển hình của N+1: đơn gần nhất của khách 1. Chạy EXPLAIN ANALYZE.
EXPLAIN ANALYZE SELECT * FROM lab.orders WHERE o_custkey = 1 ORDER BY o_orderdate DESC LIMIT 1;
-- Giải thích: Mỗi query rất nhanh, vấn đề là số lượng và độ trễ mạng.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Mô phỏng N+1 trong PL/pgSQL: vòng lặp 20 khách, mỗi vòng một SELECT, ghi mỗi query vào qlog; đếm tổng.
DO $$
DECLARE r record; x record;
BEGIN
  INSERT INTO lab.qlog (nhan) VALUES ('danh sach');
  FOR r IN SELECT c_custkey FROM lab.customer ORDER BY c_custkey LIMIT 20 LOOP
    INSERT INTO lab.qlog (nhan) VALUES ('don cua khach');
    SELECT * INTO x FROM lab.orders WHERE o_custkey = r.c_custkey ORDER BY o_orderdate DESC LIMIT 1;
  END LOOP;
END $$;
SELECT count(*) AS so_query FROM lab.qlog;
-- Giải thích: Kết quả 21 query cho 20 khách.

-- Bài 2.2
-- Sửa bằng JOIN: lấy khách và TẤT CẢ đơn trong một query. Nhược điểm của cách này?
SELECT c.c_custkey, c.c_name, o.o_orderkey, o.o_orderdate FROM lab.customer c LEFT JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey <= 20 ORDER BY c.c_custkey, o.o_orderdate DESC;
-- Giải thích: Dòng khách bị lặp theo số đơn; kết quả có thể rất lớn.

-- Bài 2.3
-- Sửa bằng batch: một query lấy đơn của 20 khách bằng = ANY(array).
SELECT * FROM lab.orders WHERE o_custkey = ANY (ARRAY(SELECT c_custkey FROM lab.customer ORDER BY c_custkey LIMIT 20));
-- Giải thích: Tương đương WHERE IN (...): 2 query thay vì 21 (ORM gọi là eager loading / Include).

-- Bài 2.4
-- Chỉ lấy đơn GẦN NHẤT của mỗi khách trong 1 query bằng LATERAL.
SELECT c.c_custkey, c.c_name, o.o_orderkey, o.o_orderdate FROM (SELECT * FROM lab.customer ORDER BY c_custkey LIMIT 20) c LEFT JOIN LATERAL (SELECT * FROM lab.orders o WHERE o.o_custkey = c.c_custkey ORDER BY o_orderdate DESC LIMIT 1) o ON true ORDER BY c.c_custkey;
-- Giải thích: LATERAL + LIMIT 1 là mẫu top-1 mỗi nhóm rất hiệu quả với index (o_custkey, o_orderdate DESC).

-- Bài 2.5
-- Cùng bài trên bằng DISTINCT ON.
SELECT DISTINCT ON (o_custkey) o_custkey, o_orderkey, o_orderdate FROM lab.orders WHERE o_custkey <= 20 ORDER BY o_custkey, o_orderdate DESC;

-- Bài 2.6
-- Cùng bài trên bằng window function row_number(). So sánh gọn/chậm với LATERAL ở bài sau.
SELECT * FROM (SELECT o_custkey, o_orderkey, o_orderdate, row_number() OVER (PARTITION BY o_custkey ORDER BY o_orderdate DESC) rn FROM lab.orders WHERE o_custkey <= 20) t WHERE rn = 1;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Projection: chỉ lấy cột cần cho màn hình danh sách thay vì SELECT *. So sánh kích thước dữ liệu trả về (pg_column_size).
SELECT avg(pg_column_size(o.*)) AS byte_ca_dong, avg(pg_column_size(o.o_orderkey) + pg_column_size(o.o_totalprice)) AS byte_2_cot FROM lab.orders o WHERE o_custkey <= 100;
-- Giải thích: o_comment dài chiếm phần lớn dung lượng.

-- Bài 3.2
-- Tổng hợp thay cho tải hết: số đơn và tổng tiền mỗi khách (20 khách) bằng GROUP BY, thay vì tải đơn về đếm ở app.
SELECT c.c_custkey, count(o.o_orderkey) AS so_don, coalesce(sum(o.o_totalprice),0) AS tong FROM lab.customer c LEFT JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey <= 20 GROUP BY c.c_custkey ORDER BY 1;

-- Bài 3.3
-- Trả JSON lồng nhau trong một query: mỗi khách kèm mảng 3 đơn gần nhất (json_agg + LATERAL).
SELECT c.c_custkey, c.c_name, coalesce(o.don, '[]'::json) AS don_gan_nhat FROM (SELECT * FROM lab.customer ORDER BY c_custkey LIMIT 5) c LEFT JOIN LATERAL (SELECT json_agg(x) AS don FROM (SELECT o_orderkey, o_orderdate, o_totalprice FROM lab.orders WHERE o_custkey = c.c_custkey ORDER BY o_orderdate DESC LIMIT 3) x) o ON true ORDER BY c.c_custkey;
-- Giải thích: Một round trip, JSON sẵn cho API.

-- Bài 3.4
-- Đo: EXPLAIN ANALYZE cho phiên bản LATERAL với 100 khách. Ghi Execution Time.
EXPLAIN ANALYZE SELECT c.c_custkey, o.o_orderkey FROM (SELECT * FROM lab.customer ORDER BY c_custkey LIMIT 100) c LEFT JOIN LATERAL (SELECT * FROM lab.orders o WHERE o.o_custkey = c.c_custkey ORDER BY o_orderdate DESC LIMIT 1) o ON true;

-- Bài 3.5
-- Đo 100 query lẻ qua DO block, đo tổng thời gian bằng clock_timestamp() và so với bài trên.
DO $$
DECLARE t0 timestamptz := clock_timestamp(); r record; x record;
BEGIN
  FOR r IN SELECT c_custkey FROM lab.customer ORDER BY c_custkey LIMIT 100 LOOP
    SELECT * INTO x FROM lab.orders WHERE o_custkey = r.c_custkey ORDER BY o_orderdate DESC LIMIT 1;
  END LOOP;
  RAISE NOTICE '100 query le: % ms', round(extract(epoch FROM clock_timestamp() - t0) * 1000, 2);
END $$;
-- Giải thích: Trong DB thì mỗi query rẻ; qua mạng, mỗi round trip cộng thêm 1–5 ms nên N+1 mới đắt.

-- Bài 3.6
-- Tính chi phí mạng giả định: 200 query x 2 ms RTT so với 2 query x 2 ms (viết bằng SQL).
SELECT 200 * 2 AS n_cong_1_ms, 2 * 2 AS batch_ms;
-- Giải thích: Round trip nhân với số query, không phụ thuộc độ nhanh của từng query.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Batch có phân trang: danh sách 20 khách (keyset theo c_custkey) kèm số đơn, 2 query.
SELECT c_custkey, c_name FROM lab.customer WHERE c_custkey > 100 ORDER BY c_custkey LIMIT 20;
SELECT o_custkey, count(*) FROM lab.orders WHERE o_custkey = ANY (ARRAY(SELECT c_custkey FROM lab.customer WHERE c_custkey > 100 ORDER BY c_custkey LIMIT 20)) GROUP BY 1;

-- Bài 4.2
-- Cartesian explosion khi JOIN nhiều bảng con (đơn x dòng hàng): dùng một khách để đo số dòng và đề xuất tách query.
SELECT count(*) AS so_dong_join FROM public.orders o JOIN public.lineitem l ON l.l_orderkey = o.o_orderkey WHERE o.o_custkey = 1;
-- Giải thích: Join một-nhiều-nhiều làm nhân số dòng; tách thành hai query batch hoặc dùng json_agg.

-- Bài 4.3
-- Đọc pg_stat_statements để phát hiện N+1: tìm query có calls rất cao và mean_exec_time nhỏ (nếu extension có).
SELECT name FROM pg_available_extensions WHERE name = 'pg_stat_statements';
-- Giải thích: Dấu hiệu N+1: một câu có tham số khác nhau, calls gấp N lần câu danh sách.

-- Bài 4.4
-- Đếm query theo request bằng comment tag: mẫu /* request_id=... */ để gom trong log.
SELECT '/* request_id=abc123 */ SELECT 1' AS mau_truy_van;
-- Giải thích: Trong .NET: dùng EF logging hoặc MiniProfiler để đếm query mỗi request.

-- Bài 4.5
-- Chốt chặn: viết test giả định "một request tối đa 3 query" bằng cách đếm qlog sau khi chạy phiên bản batch.
TRUNCATE lab.qlog;
INSERT INTO lab.qlog (nhan) VALUES ('danh sach'), ('don batch');
SELECT count(*) <= 3 AS dat_nguong FROM lab.qlog;
-- Giải thích: Đặt ngưỡng số query trong integration test để N+1 không quay lại.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: ORM lazy loading nghĩa là gì ở phía SQL khi lặp qua 100 khách rồi truy cập thuộc tính đơn?
SELECT 1 + 100 AS so_query_du_doan;
-- Giải thích: 100 query phụ sau 1 query danh sách.

-- Bài 5.2
-- Dự đoán: WHERE o_custkey IN (danh sách 50000 phần tử) có vấn đề gì?
SELECT 'Danh sách tham số quá lớn: chia lô 500–1000 hoặc dùng = ANY(array) / bảng tạm' AS ket_luan;

-- Bài 5.3
-- Dự đoán: LEFT JOIN rồi count(*) có đếm sai số đơn của khách không có đơn không?
SELECT c.c_custkey, count(*) AS sai, count(o.o_orderkey) AS dung FROM lab.customer c LEFT JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey IN (3, 4) GROUP BY 1 ORDER BY 1;
-- Giải thích: Khách 3 (không có đơn): count(*) = 1 sai, count(cột) = 0 đúng.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: vòng lặp truy vấn từng khách → một câu dùng JOIN để lấy tên khách và số đơn của 10 khách đầu.
SELECT c.c_name, count(o.o_orderkey) FROM lab.customer c LEFT JOIN lab.orders o ON o.o_custkey = c.c_custkey WHERE c.c_custkey <= 10 GROUP BY c.c_custkey, c.c_name ORDER BY c.c_custkey;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- API GET /customers?limit=20: thiết kế truy vấn tối ưu trả khách + tổng số đơn + đơn gần nhất, đúng 1 query, kèm index cần có và số liệu trước/sau.
CREATE INDEX IF NOT EXISTS idx_o_cust_date2 ON lab.orders (o_custkey, o_orderdate DESC) INCLUDE (o_orderkey, o_totalprice);
ANALYZE lab.orders;
EXPLAIN ANALYZE SELECT c.c_custkey, c.c_name, s.so_don, g.o_orderkey AS don_gan_nhat, g.o_orderdate FROM (SELECT * FROM lab.customer ORDER BY c_custkey LIMIT 20) c LEFT JOIN LATERAL (SELECT count(*) AS so_don FROM lab.orders o WHERE o.o_custkey = c.c_custkey) s ON true LEFT JOIN LATERAL (SELECT o_orderkey, o_orderdate FROM lab.orders o WHERE o.o_custkey = c.c_custkey ORDER BY o_orderdate DESC LIMIT 1) g ON true ORDER BY c.c_custkey;
-- Giải thích: Ghi vào sổ: trước = 41 query, sau = 1 query; giữ ngưỡng này bằng test.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "N+1 query: nhận diện, đo và sửa bằng JOIN / batch / projection" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Đề xuất cách xử lý bằng join/projection/batch.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • 1 query danh sách + N query con = N+1 round trip.
--   • Mỗi query rất nhanh, vấn đề là số lượng và độ trễ mạng.
--   • Kết quả 21 query cho 20 khách.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
