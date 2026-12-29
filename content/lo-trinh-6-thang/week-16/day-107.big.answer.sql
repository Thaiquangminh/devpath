-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 107 — DATABASE MIGRATION AN TOÀN: EXPAND/CONTRACT, BACKFILL, INDEX CONCURRENTLY, ROLLBACK
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: Viết quy trình deploy có migration an toàn.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Làm trên schema lab với bảng meo ~200 nghìn dòng. Mỗi bài ghi rõ: khóa nào được giữ, bao lâu, và cách rollback.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
DROP TABLE IF EXISTS lab.meo, lab.chu;
CREATE TABLE lab.chu (id int PRIMARY KEY, ten text NOT NULL);
INSERT INTO lab.chu SELECT g, 'Chu ' || g FROM generate_series(1,1000) g;
CREATE TABLE lab.meo (id serial PRIMARY KEY, ten text NOT NULL, tuoi_thang int, chu_id int);
INSERT INTO lab.meo (ten, tuoi_thang, chu_id) SELECT 'Meo ' || g, (g % 120), (g % 1000) + 1 FROM generate_series(1,200000) g;
ANALYZE lab.meo;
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
-- Liệt kê bảng của schema hiện tại và số dòng ước lượng (để biết nguy cơ khóa lâu).
SELECT relname, reltuples::bigint FROM pg_class WHERE relnamespace = 'lab'::regnamespace AND relkind = 'r' ORDER BY 1;

-- Ví dụ 2:
-- Nguyên tắc: một migration an toàn phải có 4 thứ. Viết thành truy vấn VALUES.
SELECT * FROM (VALUES ('Tương thích ngược','Code cũ vẫn chạy trên schema mới'),('Khóa ngắn','Không giữ ACCESS EXCLUSIVE lâu'),('Có rollback','Biết cách quay lại'),('Đã thử trên bản sao dữ liệu thật','Đo thời gian trước')) t(yeu_to, y_nghia);


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (20 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Thêm cột nullable không default: có nhanh không? Đo thời gian bằng \timing hoặc EXPLAIN.
ALTER TABLE meo ADD COLUMN mau_long text;
-- Giải thích: Chỉ đổi catalog, gần như tức thì.

-- Bài 2.2
-- Thêm cột có DEFAULT hằng số (PG11+): có viết lại bảng không? Kiểm tra bằng pg_relation_filenode trước/sau.
SELECT pg_relation_filenode('lab.meo') AS truoc;
ALTER TABLE meo ADD COLUMN trang_thai text NOT NULL DEFAULT 'available';
SELECT pg_relation_filenode('lab.meo') AS sau;
-- Giải thích: Filenode giữ nguyên: PG11+ không viết lại bảng với default hằng.

-- Bài 2.3
-- Đổi kiểu cột (int → bigint): kiểm tra filenode có đổi (bảng bị viết lại) không.
SELECT pg_relation_filenode('lab.meo') AS truoc;
ALTER TABLE meo ALTER COLUMN tuoi_thang TYPE bigint;
SELECT pg_relation_filenode('lab.meo') AS sau;
-- Giải thích: Filenode đổi: viết lại cả bảng và giữ khóa ACCESS EXCLUSIVE. Với bảng lớn cần cách expand/contract.

-- Bài 2.4
-- Đổi tên cột chỉ đổi catalog nhưng phá code cũ. Thực hiện và mô tả nguy cơ khi deploy rolling.
ALTER TABLE meo RENAME COLUMN mau_long TO mau;
-- Giải thích: Trong rolling deploy, phiên bản cũ của app vẫn đọc tên cũ → lỗi. Dùng expand/contract.

-- Bài 2.5
-- Lock của ALTER TABLE: xem khóa được giữ trong transaction mở ALTER (rồi ROLLBACK).
BEGIN;
ALTER TABLE meo ADD COLUMN tam int;
SELECT mode FROM pg_locks WHERE pid = pg_backend_pid() AND relation = 'lab.meo'::regclass;
ROLLBACK;
-- Giải thích: AccessExclusiveLock chặn cả SELECT.

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (40 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Expand/contract bước 1 (expand): thêm cột ten_moi, trigger ghi đồng thời, giữ cột cũ.
ALTER TABLE meo ADD COLUMN ten_moi text;
CREATE OR REPLACE FUNCTION tg_dong_bo_ten() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN NEW.ten_moi := NEW.ten; RETURN NEW; END $$;
CREATE TRIGGER trg_dong_bo_ten BEFORE INSERT OR UPDATE OF ten ON meo FOR EACH ROW EXECUTE FUNCTION tg_dong_bo_ten();
-- Giải thích: Phiên bản app cũ và mới đều chạy được.

-- Bài 3.2
-- Bước 2: backfill theo lô 20000 dòng (mỗi lô một transaction). Viết một lô.
UPDATE meo SET ten_moi = ten WHERE id IN (SELECT id FROM meo WHERE ten_moi IS NULL ORDER BY id LIMIT 20000);
-- Giải thích: Lặp tới khi 0 dòng; nghỉ giữa các lô để giảm áp lực replication.

-- Bài 3.3
-- Kiểm chứng backfill: đếm dòng chưa đồng bộ.
SELECT count(*) FILTER (WHERE ten_moi IS NULL) AS con_lai, count(*) AS tong FROM meo;

-- Bài 3.4
-- Hoàn tất backfill bằng vòng lặp trong DO (mỗi vòng commit riêng nếu chạy bằng procedure; ở đây dùng vòng lặp đơn giản).
DO $$
DECLARE n int;
BEGIN
  LOOP
    UPDATE meo SET ten_moi = ten WHERE id IN (SELECT id FROM meo WHERE ten_moi IS NULL LIMIT 50000);
    GET DIAGNOSTICS n = ROW_COUNT;
    EXIT WHEN n = 0;
  END LOOP;
END $$;
SELECT count(*) FILTER (WHERE ten_moi IS NULL) AS con_lai FROM meo;
-- Giải thích: Trong production dùng PROCEDURE với COMMIT trong vòng lặp hoặc chạy lô từ ứng dụng.

-- Bài 3.5
-- Bước 3: NOT NULL an toàn: thêm CHECK (ten_moi IS NOT NULL) NOT VALID, VALIDATE, rồi SET NOT NULL.
ALTER TABLE meo ADD CONSTRAINT ck_ten_moi_nn CHECK (ten_moi IS NOT NULL) NOT VALID;
ALTER TABLE meo VALIDATE CONSTRAINT ck_ten_moi_nn;
ALTER TABLE meo ALTER COLUMN ten_moi SET NOT NULL;
ALTER TABLE meo DROP CONSTRAINT ck_ten_moi_nn;
-- Giải thích: Từ PG12, SET NOT NULL bỏ qua quét nếu đã có CHECK đã validate.

-- Bài 3.6
-- Thêm FOREIGN KEY không chặn: ADD CONSTRAINT ... NOT VALID rồi VALIDATE.
ALTER TABLE meo ADD CONSTRAINT fk_meo_chu FOREIGN KEY (chu_id) REFERENCES chu(id) NOT VALID;
ALTER TABLE meo VALIDATE CONSTRAINT fk_meo_chu;
-- Giải thích: VALIDATE chỉ cần khóa nhẹ hơn, không chặn ghi.

-- Bài 3.7
-- Tạo index không chặn ghi bằng CREATE INDEX CONCURRENTLY (không chạy trong transaction).
CREATE INDEX CONCURRENTLY idx_meo_chu ON meo (chu_id);
-- Giải thích: CONCURRENTLY chậm hơn, không chặn INSERT/UPDATE; nếu hỏng để lại index INVALID.

-- Bài 3.8
-- Kiểm tra index INVALID bị bỏ sót sau CONCURRENTLY thất bại.
SELECT indexrelid::regclass, indisvalid FROM pg_index WHERE indrelid = 'lab.meo'::regclass ORDER BY 1;
-- Giải thích: Index INVALID phải DROP rồi tạo lại.

-- Bài 3.9
-- lock_timeout cho migration: đặt 3 giây cho ALTER và mô tả quy trình thử lại.
SET lock_timeout = '3s';
ALTER TABLE meo ADD COLUMN ghi_chu text;
RESET lock_timeout;
-- Giải thích: Nếu bị timeout: thử lại, đừng để ALTER chờ làm tắc nghẽn toàn bộ truy vấn.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (25 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Bước 4 (contract): bỏ trigger và cột cũ sau khi app đã chuyển hoàn toàn.
DROP TRIGGER trg_dong_bo_ten ON meo;
DROP FUNCTION tg_dong_bo_ten();
ALTER TABLE meo DROP COLUMN ten;
-- Giải thích: Chỉ làm ở lần deploy sau khi không còn code nào đọc cột cũ.

-- Bài 4.2
-- Rollback: viết kịch bản rollback cho mỗi bước ở trên (bằng comment hoặc truy vấn VALUES).
SELECT * FROM (VALUES ('Thêm cột','DROP COLUMN (nếu chưa dùng)'),('Backfill','Không cần, cột mới chưa ai đọc'),('Đổi sang cột mới','Deploy lại bản app cũ (đọc cột cũ vẫn còn)'),('Xóa cột cũ','KHÔNG thể rollback → phải có backup/snapshot')) t(buoc, rollback);

-- Bài 4.3
-- Đổi cột sang bigint không viết lại bảng dài: thêm cột bigint mới + trigger + backfill + hoán đổi (mô tả bằng SQL các bước chính).
ALTER TABLE meo ADD COLUMN id_big bigint;
UPDATE meo SET id_big = id WHERE id <= 1000;
SELECT count(*) AS da_backfill FROM meo WHERE id_big IS NOT NULL;
-- Giải thích: Cùng mẫu expand/contract; lô nhỏ, rồi đổi sang cột mới.

-- Bài 4.4
-- Migration đồng thời với app đang chạy: thêm ENUM mới hay CHECK? So sánh khả năng thêm giá trị mới.
CREATE TYPE lab.tt_meo AS ENUM ('available','adopted');
ALTER TYPE lab.tt_meo ADD VALUE 'sick';
SELECT enum_range(NULL::lab.tt_meo);
-- Giải thích: ENUM thêm giá trị dễ nhưng khó xóa/đổi tên; CHECK + text linh hoạt hơn.

-- Bài 4.5
-- Bảng migration (lịch sử): tạo schema_migrations(version, ap_dung_luc) và ghi một bản.
CREATE TABLE schema_migrations (version text PRIMARY KEY, ap_dung_luc timestamptz NOT NULL DEFAULT now());
INSERT INTO schema_migrations (version) VALUES ('20261107_add_ten_moi') ON CONFLICT DO NOTHING;
SELECT * FROM schema_migrations;
-- Giải thích: EF Core dùng bảng __EFMigrationsHistory tương tự.

-- Bài 4.6
-- Chạy migration idempotent: viết ADD COLUMN IF NOT EXISTS và CREATE INDEX IF NOT EXISTS, chạy hai lần không lỗi.
ALTER TABLE meo ADD COLUMN IF NOT EXISTS ghi_chu2 text;
ALTER TABLE meo ADD COLUMN IF NOT EXISTS ghi_chu2 text;
CREATE INDEX IF NOT EXISTS idx_meo_ghi_chu2 ON meo (ghi_chu2);

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: CREATE INDEX CONCURRENTLY trong BEGIN...COMMIT có chạy được không?
BEGIN;
-- LỖI MONG ĐỢI: CREATE INDEX CONCURRENTLY cannot run inside a transaction block
CREATE INDEX CONCURRENTLY idx_meo_x ON meo (tuoi_thang);
ROLLBACK;
-- Giải thích: Công cụ migration phải chạy bước này ngoài transaction.

-- Bài 5.2
-- Dự đoán: thêm NOT NULL cột mới không default khi bảng có dữ liệu thì lỗi gì?
-- LỖI MONG ĐỢI: column contains null values
ALTER TABLE meo ADD COLUMN bat_buoc text NOT NULL;
-- Giải thích: Thêm default, hoặc nullable → backfill → NOT NULL.

-- Bài 5.3
-- Dự đoán: DROP COLUMN có lấy lại dung lượng ngay không?
SELECT pg_size_pretty(pg_relation_size('lab.meo')) AS truoc;
ALTER TABLE meo DROP COLUMN IF EXISTS ghi_chu2;
SELECT pg_size_pretty(pg_relation_size('lab.meo')) AS sau;
-- Giải thích: Không: chỉ đánh dấu cột bị bỏ; dung lượng thu hồi khi viết lại bảng.

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: ALTER TABLE meo ADD CONSTRAINT fk FOREIGN KEY (chu_id) REFERENCES chu(id) mà dữ liệu có chu_id mồ côi. Tìm dòng sai.
SELECT m.id, m.chu_id FROM meo m LEFT JOIN chu c ON c.id = m.chu_id WHERE m.chu_id IS NOT NULL AND c.id IS NULL LIMIT 10;
-- Giải thích: Dọn hoặc gán NULL các dòng mồ côi trước khi VALIDATE.

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết quy trình deploy có migration an toàn cho CatHub (đổi tên cột cats.name → cats.display_name): liệt kê từng lần deploy (D1, D2, D3), SQL của mỗi lần, và điểm kiểm tra.
SELECT * FROM (VALUES ('D1 (expand)','ADD COLUMN display_name; trigger đồng bộ; backfill theo lô','Kiểm: không còn dòng NULL'),('D2 (migrate)','App đọc display_name, vẫn ghi cả hai cột','Kiểm: log không còn đọc cột cũ'),('D3 (contract)','Bỏ trigger, bỏ NOT NULL của name (nếu có), deploy app chỉ dùng display_name; chờ một chu kỳ phát hành rồi mới DROP COLUMN name','Kiểm: không bản app nào còn đọc/ghi name; có snapshot trước khi xóa')) t(lan, viec, kiem_tra);
-- Giải thích: Còn cột name thì còn lùi được bằng code (sau D3, dữ liệu mới không có trong name). Đã DROP COLUMN thì không lùi được.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Database migration an toàn: expand/contract, backfill, index CONCURRENTLY, rollback" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → Viết quy trình deploy có migration an toàn.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Chỉ đổi catalog, gần như tức thì.
--   • Filenode giữ nguyên: PG11+ không viết lại bảng với default hằng.
--   • Filenode đổi: viết lại cả bảng và giữ khóa ACCESS EXCLUSIVE. Với bảng lớn cần cách expand/contract.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
