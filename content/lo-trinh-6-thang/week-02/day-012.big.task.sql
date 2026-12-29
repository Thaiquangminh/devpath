-- =====================================================================
-- LAB NGÀY 012 — N+1 QUERY: NHẬN DIỆN, ĐO VÀ SỬA BẰNG JOIN / BATCH / PROJECTION
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Đề xuất cách xử lý bằng join/projection/batch.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH LÀM
--   1. Mở file này trong DBeaver (File → Open File), gắn với kết nối PostgreSQL tpch.
--   2. Làm lần lượt từng phần. Chỗ nào ghi  -- TODO  là chỗ bạn tự viết.
--   3. Với bài dự đoán: viết DỰ ĐOÁN vào comment trước khi chạy.
--   4. Điền phần GHI CHÚ ở cuối mỗi phần. Đáp án ở nút “Đáp án” của bài lab này (chỉ xem sau khi làm).
--   Chạy 1 câu: đặt con trỏ vào câu đó → Ctrl+Enter.  Chạy cả khối: bôi đen → Ctrl+Enter.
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
-- TODO


-- Bài 2.2
-- Sửa bằng JOIN: lấy khách và TẤT CẢ đơn trong một query. Nhược điểm của cách này?
-- TODO


-- Bài 2.3
-- Sửa bằng batch: một query lấy đơn của 20 khách bằng = ANY(array).
-- TODO


-- Bài 2.4
-- Chỉ lấy đơn GẦN NHẤT của mỗi khách trong 1 query bằng LATERAL.
-- TODO


-- Bài 2.5
-- Cùng bài trên bằng DISTINCT ON.
-- TODO


-- Bài 2.6
-- Cùng bài trên bằng window function row_number(). So sánh gọn/chậm với LATERAL ở bài sau.
-- TODO


-- GHI CHÚ PHẦN 2:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (30 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Projection: chỉ lấy cột cần cho màn hình danh sách thay vì SELECT *. So sánh kích thước dữ liệu trả về (pg_column_size).
-- TODO


-- Bài 3.2
-- Tổng hợp thay cho tải hết: số đơn và tổng tiền mỗi khách (20 khách) bằng GROUP BY, thay vì tải đơn về đếm ở app.
-- TODO


-- Bài 3.3
-- Trả JSON lồng nhau trong một query: mỗi khách kèm mảng 3 đơn gần nhất (json_agg + LATERAL).
-- TODO


-- Bài 3.4
-- Đo: EXPLAIN ANALYZE cho phiên bản LATERAL với 100 khách. Ghi Execution Time.
-- TODO


-- Bài 3.5
-- Đo 100 query lẻ qua DO block, đo tổng thời gian bằng clock_timestamp() và so với bài trên.
-- TODO


-- Bài 3.6
-- Tính chi phí mạng giả định: 200 query x 2 ms RTT so với 2 query x 2 ms (viết bằng SQL).
-- TODO


-- GHI CHÚ PHẦN 3:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Batch có phân trang: danh sách 20 khách (keyset theo c_custkey) kèm số đơn, 2 query.
-- TODO


-- Bài 4.2
-- Cartesian explosion khi JOIN nhiều bảng con (đơn x dòng hàng): dùng một khách để đo số dòng và đề xuất tách query.
-- TODO


-- Bài 4.3
-- Đọc pg_stat_statements để phát hiện N+1: tìm query có calls rất cao và mean_exec_time nhỏ (nếu extension có).
-- TODO


-- Bài 4.4
-- Đếm query theo request bằng comment tag: mẫu /* request_id=... */ để gom trong log.
-- TODO


-- Bài 4.5
-- Chốt chặn: viết test giả định "một request tối đa 3 query" bằng cách đếm qlog sau khi chạy phiên bản batch.
-- TODO


-- GHI CHÚ PHẦN 4:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: ORM lazy loading nghĩa là gì ở phía SQL khi lặp qua 100 khách rồi truy cập thuộc tính đơn?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.2
-- Dự đoán: WHERE o_custkey IN (danh sách 50000 phần tử) có vấn đề gì?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- Bài 5.3
-- Dự đoán: LEFT JOIN rồi count(*) có đếm sai số đơn của khách không có đơn không?
-- DỰ ĐOÁN: ...
-- THỰC TẾ: ...
-- TODO


-- GHI CHÚ PHẦN 5:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: vòng lặp truy vấn từng khách → một câu dùng JOIN để lấy tên khách và số đơn của 10 khách đầu.
-- TODO


-- GHI CHÚ PHẦN 6:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- API GET /customers?limit=20: thiết kế truy vấn tối ưu trả khách + tổng số đơn + đơn gần nhất, đúng 1 query, kèm index cần có và số liệu trước/sau.
-- TODO


-- GHI CHÚ PHẦN 7:
--   Bài nào bạn làm sai hoặc phải xem gợi ý? Vì sao?
--   ...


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


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
