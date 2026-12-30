-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 164 — CAPSTONE CATHUB: REVIEW SCHEMA, CONSTRAINT, INDEX, MIGRATION, SEED DỮ LIỆU TEST
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Schema review checklist.
-- Thời lượng gợi ý: ~2 giờ 25 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Dựng schema CatHub hoàn chỉnh trong schema lab, kiểm tra bằng truy vấn catalog, seed dữ liệu và viết checklist review. Mọi bài đều chạy được.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS yeu_cau_nhan_nuoi, nhat_ky_suc_khoe, meo, trung_tam, nguoi_dung, schema_migrations CASCADE;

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
-- Tạo nguoi_dung và trung_tam (nơi nuôi mèo) với khóa, NOT NULL và UNIQUE phù hợp.
CREATE TABLE nguoi_dung (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, email text NOT NULL, ten text NOT NULL, vai_tro text NOT NULL DEFAULT 'nguoi_nhan' CHECK (vai_tro IN ('nguoi_nhan','nhan_vien','admin')), tao_luc timestamptz NOT NULL DEFAULT now(), xoa_luc timestamptz);
CREATE UNIQUE INDEX ux_nguoi_dung_email ON nguoi_dung (lower(email)) WHERE xoa_luc IS NULL;
CREATE TABLE trung_tam (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ten text NOT NULL UNIQUE, thanh_pho text NOT NULL);

-- Ví dụ 2:
-- Tạo bảng meo: tên, tuổi (tháng) >= 0, trạng thái, trung tâm, version cho optimistic concurrency.
CREATE TABLE meo (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, trung_tam_id bigint NOT NULL REFERENCES trung_tam(id), ten text NOT NULL, tuoi_thang int CHECK (tuoi_thang >= 0), trang_thai text NOT NULL DEFAULT 'available' CHECK (trang_thai IN ('available','pending','adopted','khong_nhan')), version int NOT NULL DEFAULT 1, tao_luc timestamptz NOT NULL DEFAULT now());


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (35 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Tạo yeu_cau_nhan_nuoi: user, meo, trạng thái, UNIQUE một yêu cầu pending cho mỗi (user, mèo), và tối đa một yêu cầu approved cho mỗi mèo.
CREATE TABLE yeu_cau_nhan_nuoi (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, nguoi_dung_id bigint NOT NULL REFERENCES nguoi_dung(id), meo_id bigint NOT NULL REFERENCES meo(id), trang_thai text NOT NULL DEFAULT 'pending' CHECK (trang_thai IN ('pending','approved','rejected','huy')), idem_key text, tao_luc timestamptz NOT NULL DEFAULT now());
CREATE UNIQUE INDEX ux_yc_pending ON yeu_cau_nhan_nuoi (nguoi_dung_id, meo_id) WHERE trang_thai = 'pending';
CREATE UNIQUE INDEX ux_yc_approved ON yeu_cau_nhan_nuoi (meo_id) WHERE trang_thai = 'approved';
CREATE UNIQUE INDEX ux_yc_idem ON yeu_cau_nhan_nuoi (nguoi_dung_id, idem_key) WHERE idem_key IS NOT NULL;

-- Bài 2.2
-- Index cho khóa ngoại và truy vấn chính.
CREATE INDEX idx_meo_tt ON meo (trung_tam_id, trang_thai, id);
CREATE INDEX idx_yc_meo ON yeu_cau_nhan_nuoi (meo_id);
CREATE INDEX idx_yc_user ON yeu_cau_nhan_nuoi (nguoi_dung_id, tao_luc DESC);

-- Bài 2.3
-- Bảng nhật ký sức khỏe (nhat_ky_suc_khoe): nhiều dòng mỗi mèo, ngày khám, ghi chú; ON DELETE CASCADE theo mèo.
CREATE TABLE nhat_ky_suc_khoe (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, meo_id bigint NOT NULL REFERENCES meo(id) ON DELETE CASCADE, ngay_kham date NOT NULL, ghi_chu text);
CREATE INDEX idx_nk_meo ON nhat_ky_suc_khoe (meo_id, ngay_kham DESC);

-- Bài 2.4
-- Seed dữ liệu test: 3 trung tâm, 200 người dùng, 1000 mèo, 500 yêu cầu (đa dạng trạng thái, không vi phạm ràng buộc).
INSERT INTO trung_tam (ten, thanh_pho) VALUES ('TT Ha Noi','Ha Noi'),('TT Da Nang','Da Nang'),('TT HCM','HCM');
INSERT INTO nguoi_dung (email, ten) SELECT 'u' || g || '@cathub.test', 'User ' || g FROM generate_series(1,200) g;
INSERT INTO meo (trung_tam_id, ten, tuoi_thang, trang_thai) SELECT 1 + (g % 3), 'Meo ' || g, g % 60, (ARRAY['available','available','available','pending','adopted'])[1 + (g % 5)] FROM generate_series(1,1000) g;
INSERT INTO yeu_cau_nhan_nuoi (nguoi_dung_id, meo_id, trang_thai) SELECT 1 + (g % 200), g, CASE WHEN g % 5 = 4 THEN 'approved' WHEN g % 5 = 3 THEN 'pending' ELSE 'rejected' END FROM generate_series(1,500) g;
ANALYZE;
SELECT (SELECT count(*) FROM meo) AS meo, (SELECT count(*) FROM yeu_cau_nhan_nuoi) AS yeu_cau;
-- Giải thích: Dùng generate_series cho dữ liệu có thể lặp lại; dữ liệu seed không nên chứa thông tin cá nhân thật.

-- Bài 2.5
-- Kiểm tra tính nhất quán của seed: mèo adopted phải có đúng một yêu cầu approved? Tìm các mèo vi phạm quy tắc đó (cố ý để ra danh sách).
SELECT m.id, m.trang_thai, count(y.id) FILTER (WHERE y.trang_thai = 'approved') AS so_approved FROM meo m LEFT JOIN yeu_cau_nhan_nuoi y ON y.meo_id = m.id WHERE m.trang_thai = 'adopted' GROUP BY m.id HAVING count(y.id) FILTER (WHERE y.trang_thai = 'approved') <> 1 LIMIT 10;
-- Giải thích: Kết quả có thể có dòng: ràng buộc nghiệp vụ này chưa được DB đảm bảo; cần transaction hoặc trigger.

-- Bài 2.6
-- Review: mọi bảng có khóa chính chưa? Truy vấn tìm bảng thiếu PK.
SELECT c.relname FROM pg_class c WHERE c.relnamespace = 'lab'::regnamespace AND c.relkind = 'r' AND NOT EXISTS (SELECT 1 FROM pg_constraint k WHERE k.conrelid = c.oid AND k.contype = 'p');
-- Giải thích: Kết quả rỗng là tốt.

-- Bài 2.7
-- Review: mọi khóa ngoại có index phủ cột tham chiếu chưa?
SELECT c.conrelid::regclass AS bang, c.conname FROM pg_constraint c WHERE c.contype = 'f' AND c.connamespace = 'lab'::regnamespace AND NOT EXISTS (SELECT 1 FROM pg_index i WHERE i.indrelid = c.conrelid AND (i.indkey::int2[])[0:array_length(c.conkey,1)-1] = c.conkey) ORDER BY 1;
-- Giải thích: Bảng/FK trong kết quả là ứng viên thêm index (nguoi_dung_id của yeu_cau có index nhờ idx_yc_user).

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Review: liệt kê cột nên có NOT NULL nhưng đang nullable (ngoài các cột cố ý nullable).
SELECT table_name, column_name FROM information_schema.columns WHERE table_schema = 'lab' AND is_nullable = 'YES' ORDER BY 1, 2;
-- Giải thích: Rà từng dòng: xoa_luc, tuoi_thang, idem_key, ghi_chu là cố ý; còn lại cần giải thích.

-- Bài 3.2
-- Review: kiểm tra mọi cột trạng thái đều có CHECK.
SELECT conrelid::regclass, conname, pg_get_constraintdef(oid) FROM pg_constraint WHERE connamespace = 'lab'::regnamespace AND contype = 'c' ORDER BY 1, 2;

-- Bài 3.3
-- Truy vấn hot path 1: danh sách mèo available của một trung tâm (keyset). EXPLAIN dùng index nào?
EXPLAIN ANALYZE SELECT id, ten, tuoi_thang FROM meo WHERE trung_tam_id = 1 AND trang_thai = 'available' AND id > 100 ORDER BY id LIMIT 20;

-- Bài 3.4
-- Truy vấn hot path 2: lịch sử yêu cầu của một người dùng, mới nhất trước. EXPLAIN.
EXPLAIN ANALYZE SELECT y.id, m.ten, y.trang_thai FROM yeu_cau_nhan_nuoi y JOIN meo m ON m.id = y.meo_id WHERE y.nguoi_dung_id = 5 ORDER BY y.tao_luc DESC LIMIT 20;

-- Bài 3.5
-- Nghiệp vụ nhận nuôi trong một transaction: tạo yêu cầu idempotent → phê duyệt → đánh dấu mèo, tránh hai người cùng nhận một mèo.
BEGIN;
INSERT INTO yeu_cau_nhan_nuoi (nguoi_dung_id, meo_id, idem_key) SELECT 10, id, 'k-1' FROM meo WHERE trang_thai = 'available' ORDER BY id LIMIT 1 ON CONFLICT DO NOTHING RETURNING id, meo_id;
UPDATE meo SET trang_thai = 'pending', version = version + 1 WHERE id = (SELECT meo_id FROM yeu_cau_nhan_nuoi WHERE nguoi_dung_id = 10 AND idem_key = 'k-1') AND trang_thai = 'available' RETURNING id;
COMMIT;
-- Giải thích: UPDATE có điều kiện trạng thái cũ chặn hai người cùng giữ chỗ.

-- Bài 3.6
-- Phê duyệt: chuyển yêu cầu sang approved và mèo sang adopted cùng lúc; partial unique index chặn approved thứ hai.
BEGIN;
UPDATE yeu_cau_nhan_nuoi SET trang_thai = 'approved' WHERE nguoi_dung_id = 10 AND idem_key = 'k-1' AND trang_thai = 'pending' RETURNING id, meo_id;
UPDATE meo SET trang_thai = 'adopted', version = version + 1 WHERE id = (SELECT meo_id FROM yeu_cau_nhan_nuoi WHERE nguoi_dung_id = 10 AND idem_key = 'k-1') RETURNING id, trang_thai;
COMMIT;

-- Bài 3.7
-- Thử vi phạm: tạo yêu cầu approved thứ hai cho cùng mèo (ràng buộc nên chặn).
-- LỖI MONG ĐỢI: vi phạm ux_yc_approved
INSERT INTO yeu_cau_nhan_nuoi (nguoi_dung_id, meo_id, trang_thai) SELECT 11, meo_id, 'approved' FROM yeu_cau_nhan_nuoi WHERE nguoi_dung_id = 10 AND idem_key = 'k-1';

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Bảng schema_migrations và một migration mẫu idempotent (thêm cột mo_ta cho meo).
CREATE TABLE schema_migrations (version text PRIMARY KEY, ap_dung_luc timestamptz NOT NULL DEFAULT now());
BEGIN;
ALTER TABLE meo ADD COLUMN IF NOT EXISTS mo_ta text;
INSERT INTO schema_migrations (version) VALUES ('20261107_meo_mo_ta') ON CONFLICT DO NOTHING;
COMMIT;
SELECT * FROM schema_migrations;

-- Bài 4.2
-- Kiểm tra migration trên bản sao dữ liệu lớn: sinh 500000 mèo bổ sung và đo thời gian ALTER thêm cột có default.
INSERT INTO meo (trung_tam_id, ten, tuoi_thang) SELECT 1 + (g % 3), 'Bulk ' || g, g % 60 FROM generate_series(1,500000) g;
ANALYZE meo;
ALTER TABLE meo ADD COLUMN IF NOT EXISTS hinh_thuc text NOT NULL DEFAULT 'chua_biet';
-- Giải thích: Thêm cột default hằng không viết lại bảng (PG11+).

-- Bài 4.3
-- Xuất danh sách ràng buộc dạng DDL để đưa vào tài liệu review: pg_get_constraintdef và pg_get_indexdef.
SELECT pg_get_indexdef(indexrelid) AS ddl FROM pg_index WHERE indrelid = 'lab.yeu_cau_nhan_nuoi'::regclass ORDER BY 1;

-- Bài 4.4
-- Kiểm thử hai người cùng nhận một mèo (HAI PHIÊN) mô tả bằng comment và kết quả mong đợi.
-- A: BEGIN; UPDATE meo SET trang_thai='pending' WHERE id = 7 AND trang_thai='available';
-- B: UPDATE meo SET trang_thai='pending' WHERE id = 7 AND trang_thai='available';   -- chờ A
-- A: COMMIT;   -- B: 0 dòng (đã không còn available) → trả 409
SELECT 'UPDATE có điều kiện cho đúng một người thắng' AS ket_luan;

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: xóa người dùng đang có yêu cầu nhận nuôi bị gì (FK không CASCADE)?
-- LỖI MONG ĐỢI: vi phạm khóa ngoại
DELETE FROM nguoi_dung WHERE id = 10;
-- Giải thích: Chủ ý: dùng soft delete (xoa_luc) thay vì xóa cứng.

-- Bài 5.2
-- Dự đoán: hai tài khoản email khác hoa/thường (A@x.com và a@x.com) có chèn được không?
INSERT INTO nguoi_dung (email, ten) VALUES ('Test@cathub.test','T');
-- LỖI MONG ĐỢI: trùng không phân biệt hoa thường
INSERT INTO nguoi_dung (email, ten) VALUES ('test@cathub.test','T2');

-- Bài 5.3
-- Dự đoán: tuổi âm hoặc trạng thái lạ có bị chặn không?
-- LỖI MONG ĐỢI: vi phạm CHECK tuoi_thang
INSERT INTO meo (trung_tam_id, ten, tuoi_thang) VALUES (1, 'Bad', -1);

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: seed bị lỗi vì chèn yêu cầu cho meo_id không tồn tại. Viết lại dùng SELECT từ bảng meo.
INSERT INTO yeu_cau_nhan_nuoi (nguoi_dung_id, meo_id, trang_thai) SELECT 150, id, 'rejected' FROM meo ORDER BY id LIMIT 3;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "Schema review checklist" của CatHub thành bảng: hạng mục, truy vấn kiểm tra, kết quả mong đợi (tối thiểu 10 hạng mục: PK, FK index, NOT NULL, CHECK trạng thái, unique nghiệp vụ, soft delete, timestamp, migration idempotent, seed, quyền).
SELECT * FROM (VALUES ('Mọi bảng có PK','pg_constraint contype p','Không bảng nào thiếu'),('FK có index','truy vấn FK thiếu index','Rỗng'),('Cột trạng thái có CHECK','pg_get_constraintdef','Có cho meo, yêu cầu, người dùng'),('Unique nghiệp vụ','partial unique index','1 pending/(user,mèo), 1 approved/mèo'),('Idempotency','ux_yc_idem','Có'),('Soft delete','xoa_luc + partial unique','Email duy nhất trong tài khoản sống'),('Timestamp','tao_luc NOT NULL DEFAULT now()','Có'),('Optimistic lock','cột version','Có trên meo'),('Migration idempotent','IF NOT EXISTS + schema_migrations','Chạy hai lần không lỗi'),('Seed lặp lại được','generate_series, không dữ liệu thật','Chạy lại sau TRUNCATE'),('Quyền tối thiểu','role ứng dụng không phải owner','Chỉ SELECT/INSERT/UPDATE cần thiết')) t(hang_muc, cach_kiem, mong_doi);
-- Giải thích: Dùng làm checklist trước mỗi lần phát hành.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Capstone CatHub: review schema, constraint, index, migration, seed dữ liệu test" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Schema review checklist.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Dùng generate_series cho dữ liệu có thể lặp lại; dữ liệu seed không nên chứa thông tin cá nhân thật.
--   • Kết quả có thể có dòng: ràng buộc nghiệp vụ này chưa được DB đảm bảo; cần transaction hoặc trigger.
--   • Kết quả rỗng là tốt.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
