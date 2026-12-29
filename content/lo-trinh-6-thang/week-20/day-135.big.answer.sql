-- =====================================================================
-- ĐÁP ÁN LAB NGÀY 135 — CASE CHAT REALTIME: DATA MODEL CONVERSATION, PARTICIPANT, MESSAGE, READ RECEIPT
-- Dữ liệu: TPC-H (sf=1) trong PostgreSQL, database tpch — DBeaver
-- Bài làm trong schema lab (tự tạo ở Phần 0, tự dọn ở cuối file)
-- Đầu ra theo lộ trình: ERD + query chính.
-- Thời lượng gợi ý: ~2 giờ 20 phút
--
-- CÁCH DÙNG FILE ĐÁP ÁN
--   Chỉ mở sau khi đã tự làm. Đối chiếu KẾT QUẢ, không cần giống hệt câu chữ.
--   Cách viết khác nhưng ra cùng kết quả vẫn là đúng (dùng kỹ thuật EXCEPT để kiểm).
--   Đề nằm ở nút “Đề bài” của bài lab này.
--
-- LƯU Ý: Dựng schema chat và các truy vấn chính (hộp thư, lịch sử tin nhắn, số tin chưa đọc). Làm trong schema lab.
-- =====================================================================


-- =====================================================================
-- PHẦN 0 — CHUẨN BỊ VÀ KIỂM TRA DỮ LIỆU (5 phút)
-- Bài học từ Ngày 003: luôn kiểm tra dữ liệu trước khi phân tích.
-- Kết quả đúng: region 5 | nation 25 | supplier 10000 | customer 150000 | part 200000 | partsupp 800000 | orders 1500000 | lineitem ~6001215
-- =====================================================================
-- Chạy khối chuẩn bị này TRƯỚC (có thể mất vài chục giây):
CREATE SCHEMA IF NOT EXISTS lab;
SET search_path = lab, public;
DROP TABLE IF EXISTS tin_nhan, thanh_vien, hoi_thoai, tai_khoan CASCADE;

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
-- Bảng tai_khoan(id bigserial, ten, tao_luc) và hoi_thoai(id, loai: truc_tiep|nhom, ten NULL, tao_luc).
CREATE TABLE tai_khoan (id bigserial PRIMARY KEY, ten text NOT NULL);
CREATE TABLE hoi_thoai (id bigserial PRIMARY KEY, loai text NOT NULL CHECK (loai IN ('truc_tiep','nhom')), ten text, tao_luc timestamptz NOT NULL DEFAULT now());

-- Ví dụ 2:
-- Bảng thanh_vien(hoi_thoai_id, tai_khoan_id, vai_tro, doc_den_id) với PK ghép; doc_den_id là tin nhắn cuối cùng đã đọc.
CREATE TABLE thanh_vien (hoi_thoai_id bigint NOT NULL REFERENCES hoi_thoai(id) ON DELETE CASCADE, tai_khoan_id bigint NOT NULL REFERENCES tai_khoan(id), vai_tro text NOT NULL DEFAULT 'thanh_vien' CHECK (vai_tro IN ('chu','quan_tri','thanh_vien')), doc_den_id bigint NOT NULL DEFAULT 0, vao_luc timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (hoi_thoai_id, tai_khoan_id));
-- Giải thích: Read receipt dạng "đã đọc đến id N" gọn hơn một dòng mỗi tin nhắn mỗi người.


-- =====================================================================
-- PHẦN 2 — CƠ BẢN: ÁP DỤNG TRỰC TIẾP (30 phút)
-- Đề bài ngắn, dùng đúng kiến thức vừa học. Làm lần lượt từng bài.
-- =====================================================================

-- Bài 2.1
-- Bảng tin_nhan(id bigserial, hoi_thoai_id, nguoi_gui_id, noi_dung, tao_luc) và UNIQUE chống gửi trùng (nguoi_gui_id, ma_client).
CREATE TABLE tin_nhan (id bigserial PRIMARY KEY, hoi_thoai_id bigint NOT NULL REFERENCES hoi_thoai(id) ON DELETE CASCADE, nguoi_gui_id bigint NOT NULL REFERENCES tai_khoan(id), ma_client uuid NOT NULL, noi_dung text NOT NULL CHECK (length(noi_dung) BETWEEN 1 AND 4000), tao_luc timestamptz NOT NULL DEFAULT now(), UNIQUE (nguoi_gui_id, ma_client));
-- Giải thích: ma_client do client sinh ra, là khóa idempotency khi retry.

-- Bài 2.2
-- Index cho lịch sử tin nhắn của hội thoại: (hoi_thoai_id, id DESC). Vì sao dùng id thay vì tao_luc để sắp xếp?
CREATE INDEX idx_tn_hoi_thoai ON tin_nhan (hoi_thoai_id, id DESC);
-- Giải thích: id tăng đơn điệu, duy nhất → keyset ổn định, không trùng thời điểm.

-- Bài 2.3
-- Index cho "hội thoại của tôi": thanh_vien theo (tai_khoan_id, hoi_thoai_id).
CREATE INDEX idx_tv_tai_khoan ON thanh_vien (tai_khoan_id, hoi_thoai_id);

-- Bài 2.4
-- Dữ liệu mẫu: 5 tài khoản, 4 hội thoại, 20000 tin nhắn ngẫu nhiên.
INSERT INTO tai_khoan (ten) SELECT 'U' || g FROM generate_series(1,5) g;
INSERT INTO hoi_thoai (loai, ten) SELECT CASE WHEN g <= 3 THEN 'truc_tiep' ELSE 'nhom' END, CASE WHEN g > 3 THEN 'Nhom ' || g END FROM generate_series(1,4) g;
INSERT INTO thanh_vien (hoi_thoai_id, tai_khoan_id) SELECT h.id, t.id FROM hoi_thoai h JOIN tai_khoan t ON t.id <= 2 + h.id;
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung, tao_luc) SELECT 1 + (g % 4), 1 + (g % 2), gen_random_uuid(), 'tin ' || g, now() - (g || ' seconds')::interval FROM generate_series(1,20000) g;
ANALYZE;
SELECT count(*) FROM tin_nhan;

-- Bài 2.5
-- Truy vấn 1: 30 tin mới nhất của hội thoại 1 (keyset). EXPLAIN.
EXPLAIN ANALYZE SELECT id, nguoi_gui_id, noi_dung FROM tin_nhan WHERE hoi_thoai_id = 1 ORDER BY id DESC LIMIT 30;

-- Bài 2.6
-- Truy vấn 2: trang cũ hơn: 30 tin có id < 15000 của hội thoại 1.
SELECT id, noi_dung FROM tin_nhan WHERE hoi_thoai_id = 1 AND id < 15000 ORDER BY id DESC LIMIT 30;

-- GHI CHÚ PHẦN 2:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 3 — TRUNG BÌNH: KẾT HỢP NHIỀU KHÁI NIỆM (35 phút)
-- Cần kết hợp nhiều khái niệm hoặc một bước trung gian. Nếu kẹt quá 10 phút, xem gợi ý trong phần Giải thích của file đáp án rồi tự viết lại.
-- =====================================================================

-- Bài 3.1
-- Truy vấn 3: gửi tin nhắn (idempotent): INSERT ... ON CONFLICT (nguoi_gui_id, ma_client) DO NOTHING RETURNING id.
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '00000000-0000-0000-0000-000000000001', 'xin chao') ON CONFLICT (nguoi_gui_id, ma_client) DO NOTHING RETURNING id;
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (1, 1, '00000000-0000-0000-0000-000000000001', 'xin chao') ON CONFLICT (nguoi_gui_id, ma_client) DO NOTHING RETURNING id;
-- Giải thích: Lần hai không trả dòng: client retry không tạo tin trùng.

-- Bài 3.2
-- Truy vấn 4: kiểm tra người gửi là thành viên của hội thoại trước khi chèn (một câu).
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) SELECT tv.hoi_thoai_id, tv.tai_khoan_id, gen_random_uuid(), 'co quyen' FROM thanh_vien tv WHERE tv.hoi_thoai_id = 2 AND tv.tai_khoan_id = 1 RETURNING id;
-- Giải thích: Không phải thành viên → không chèn dòng nào → trả 403.

-- Bài 3.3
-- Truy vấn 5: đánh dấu đã đọc đến tin id = 100 (chỉ tăng, không lùi).
UPDATE thanh_vien SET doc_den_id = GREATEST(doc_den_id, 100) WHERE hoi_thoai_id = 1 AND tai_khoan_id = 1 RETURNING doc_den_id;
-- Giải thích: GREATEST chống ghi ngược khi gói tin đến sai thứ tự.

-- Bài 3.4
-- Truy vấn 6: số tin chưa đọc mỗi hội thoại của tài khoản 1.
SELECT tv.hoi_thoai_id, count(tn.id) AS chua_doc FROM thanh_vien tv LEFT JOIN tin_nhan tn ON tn.hoi_thoai_id = tv.hoi_thoai_id AND tn.id > tv.doc_den_id AND tn.nguoi_gui_id <> tv.tai_khoan_id WHERE tv.tai_khoan_id = 1 GROUP BY tv.hoi_thoai_id ORDER BY 1;
-- Giải thích: Đếm từng hội thoại có thể chậm khi tin nhiều; cân nhắc bộ đếm.

-- Bài 3.5
-- Truy vấn 7: hộp thư (inbox): hội thoại của tài khoản 1 kèm tin nhắn cuối cùng, sắp theo tin mới nhất.
SELECT tv.hoi_thoai_id, last.id, last.noi_dung, last.tao_luc FROM thanh_vien tv CROSS JOIN LATERAL (SELECT id, noi_dung, tao_luc FROM tin_nhan WHERE hoi_thoai_id = tv.hoi_thoai_id ORDER BY id DESC LIMIT 1) last WHERE tv.tai_khoan_id = 1 ORDER BY last.id DESC;
-- Giải thích: Mẫu LATERAL top-1 mỗi nhóm, dùng index (hoi_thoai_id, id DESC).

-- Bài 3.6
-- Phi chuẩn hóa nhẹ: thêm hoi_thoai.tin_cuoi_id cập nhật qua trigger để inbox không cần LATERAL.
ALTER TABLE hoi_thoai ADD COLUMN tin_cuoi_id bigint;
CREATE OR REPLACE FUNCTION tg_tin_cuoi() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN UPDATE hoi_thoai SET tin_cuoi_id = NEW.id WHERE id = NEW.hoi_thoai_id; RETURN NEW; END $$;
CREATE TRIGGER trg_tin_cuoi AFTER INSERT ON tin_nhan FOR EACH ROW EXECUTE FUNCTION tg_tin_cuoi();
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (3, 1, gen_random_uuid(), 'trigger');
SELECT id, tin_cuoi_id FROM hoi_thoai ORDER BY id;
-- Giải thích: Đánh đổi: ghi nặng hơn, đọc nhẹ hơn; hot row ở hội thoại nhóm lớn có thể tranh chấp.

-- Bài 3.7
-- Hội thoại trực tiếp duy nhất: đảm bảo hai người chỉ có MỘT hội thoại trực tiếp. Đề xuất cột khóa cap_khoa.
ALTER TABLE hoi_thoai ADD COLUMN cap_khoa text;
CREATE UNIQUE INDEX ux_hoi_thoai_truc_tiep ON hoi_thoai (cap_khoa) WHERE loai = 'truc_tiep' AND cap_khoa IS NOT NULL;
INSERT INTO hoi_thoai (loai, cap_khoa) VALUES ('truc_tiep', '1:2') ON CONFLICT DO NOTHING RETURNING id;
INSERT INTO hoi_thoai (loai, cap_khoa) VALUES ('truc_tiep', '1:2') ON CONFLICT DO NOTHING RETURNING id;
-- Giải thích: cap_khoa = min(id)||':'||max(id) của hai người.

-- GHI CHÚ PHẦN 3:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 4 — NÂNG CAO: ĐO, SO SÁNH VÀ GIẢI THÍCH (20 phút)
-- Bài khó: có đo đạc, so sánh hai cách làm hoặc giải thích bằng lời. Ghi số đo thật của bạn vào comment.
-- =====================================================================

-- Bài 4.1
-- Xóa tin nhắn kiểu "thu hồi": thêm cột thu_hoi_luc, và truy vấn lịch sử ẩn nội dung đã thu hồi.
ALTER TABLE tin_nhan ADD COLUMN thu_hoi_luc timestamptz;
UPDATE tin_nhan SET thu_hoi_luc = now() WHERE id = (SELECT min(id) FROM tin_nhan WHERE hoi_thoai_id = 1);
SELECT id, CASE WHEN thu_hoi_luc IS NULL THEN noi_dung ELSE '[Tin nhắn đã thu hồi]' END AS hien_thi FROM tin_nhan WHERE hoi_thoai_id = 1 ORDER BY id LIMIT 3;

-- Bài 4.2
-- Phân vùng bảng tin_nhan theo hash(hoi_thoai_id) để mở rộng. Tạo bảng phân vùng mẫu và nêu khi nào cần.
CREATE TABLE tin_nhan_p (id bigserial, hoi_thoai_id bigint NOT NULL, noi_dung text, PRIMARY KEY (hoi_thoai_id, id)) PARTITION BY HASH (hoi_thoai_id);
CREATE TABLE tin_nhan_p0 PARTITION OF tin_nhan_p FOR VALUES WITH (MODULUS 4, REMAINDER 0);
CREATE TABLE tin_nhan_p1 PARTITION OF tin_nhan_p FOR VALUES WITH (MODULUS 4, REMAINDER 1);
CREATE TABLE tin_nhan_p2 PARTITION OF tin_nhan_p FOR VALUES WITH (MODULUS 4, REMAINDER 2);
CREATE TABLE tin_nhan_p3 PARTITION OF tin_nhan_p FOR VALUES WITH (MODULUS 4, REMAINDER 3);
INSERT INTO tin_nhan_p (hoi_thoai_id, noi_dung) VALUES (1,'a'),(2,'b'),(3,'c');
EXPLAIN SELECT * FROM tin_nhan_p WHERE hoi_thoai_id = 1;
-- Giải thích: Mọi truy vấn lịch sử đều theo hoi_thoai_id nên partition pruning hiệu quả. Chỉ cần khi bảng đã rất lớn.

-- Bài 4.3
-- Ước lượng dung lượng: 10 triệu người, mỗi người 50 tin/ngày, 30 ngày. Tính số dòng và GB (dòng ~120 byte + index).
SELECT 10000000::bigint * 50 * 30 AS so_dong, round(10000000::numeric * 50 * 30 * 120 / 1024 / 1024 / 1024 * 2, 0) AS gb_uoc_tinh_ca_index;
-- Giải thích: Con số dẫn tới phân vùng/sharding và thời gian lưu trữ.

-- Bài 4.4
-- Tìm kiếm tin nhắn trong một hội thoại: dùng full-text search với tsvector và GIN (nêu lựa chọn).
CREATE INDEX idx_tn_fts ON tin_nhan USING gin (to_tsvector('simple', noi_dung));
SELECT id, noi_dung FROM tin_nhan WHERE hoi_thoai_id = 1 AND to_tsvector('simple', noi_dung) @@ plainto_tsquery('simple', 'tin') LIMIT 5;
-- Giải thích: Quy mô lớn dùng OpenSearch/Elasticsearch thay vì GIN trong PostgreSQL.

-- GHI CHÚ PHẦN 4:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 5 — BẪY: DỰ ĐOÁN TRƯỚC KHI CHẠY (15 phút)
-- Viết DỰ ĐOÁN của bạn vào comment TRƯỚC khi chạy, rồi chạy và ghi THỰC TẾ. Chỗ nào dự đoán sai chính là chỗ cần học.
-- =====================================================================

-- Bài 5.1
-- Dự đoán: sắp xếp lịch sử theo tao_luc thay vì id có vấn đề gì khi hai tin cùng timestamp?
SELECT tao_luc, count(*) FROM tin_nhan GROUP BY 1 HAVING count(*) > 1 LIMIT 3;
-- Giải thích: Cùng timestamp → thứ tự không xác định, phân trang trùng/thiếu; luôn thêm id làm tie-breaker.

-- Bài 5.2
-- Dự đoán: lưu read receipt mỗi (tin nhắn × người) trong nhóm 1000 người tạo ra bao nhiêu dòng cho 1 triệu tin?
SELECT 1000000::bigint * 1000 AS so_dong_neu_moi_tin_moi_nguoi;
-- Giải thích: Đó là lý do dùng con trỏ doc_den_id mỗi thành viên.

-- Bài 5.3
-- Dự đoán: gửi tin vào hội thoại không tồn tại sẽ gặp lỗi gì?
-- LỖI MONG ĐỢI: vi phạm khóa ngoại
INSERT INTO tin_nhan (hoi_thoai_id, nguoi_gui_id, ma_client, noi_dung) VALUES (999999, 1, gen_random_uuid(), 'x');

-- GHI CHÚ PHẦN 5:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 6 — SỬA LỖI: TÌM CHỖ SAI (5 phút)
-- Mỗi đề có một chỗ sai hoặc không tối ưu. Tìm ra và viết lại đúng.
-- =====================================================================

-- Bài 6.1
-- Sửa: UNIQUE (ma_client) toàn cục sẽ sai ở điểm nào? Viết khóa phạm vi đúng.
SELECT 'Đúng: UNIQUE (nguoi_gui_id, ma_client) — hai người có thể sinh trùng UUID ngẫu nhiên rất hiếm, nhưng nên giới hạn phạm vi theo người gửi' AS ket_luan;

-- GHI CHÚ PHẦN 6:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 7 — THỰC CHIẾN: BÀI TỔNG HỢP THEO LỘ TRÌNH (5 phút)
-- Bài tổng hợp đúng với "Đầu ra theo lộ trình". Làm xong là đã có sản phẩm để lưu vào sổ.
-- =====================================================================

-- Bài 7.1
-- Viết "query chính" của ứng dụng chat dưới dạng bảng: màn hình → SQL → index. Gồm: inbox, lịch sử, gửi tin, đánh dấu đã đọc, số chưa đọc.
SELECT * FROM (VALUES ('Inbox','LATERAL top-1 mỗi hội thoại','idx_tv_tai_khoan, idx_tn_hoi_thoai'),('Lịch sử','keyset theo id DESC','idx_tn_hoi_thoai'),('Gửi tin','INSERT ON CONFLICT (nguoi_gui_id, ma_client)','UNIQUE'),('Đã đọc','UPDATE GREATEST(doc_den_id, N)','PK thanh_vien'),('Chưa đọc','COUNT id > doc_den_id','idx_tn_hoi_thoai')) t(man_hinh, sql, index_dung);
-- Giải thích: ERD vẽ bằng công cụ của bạn từ DDL; sơ đồ sequence làm ở Ngày 137.

-- GHI CHÚ PHẦN 7:
--   (Tham khảo phần Giải thích ở từng bài phía trên.)


-- =====================================================================
-- PHẦN 8 — TỔNG KẾT (đầu ra theo lộ trình) (10 phút)
-- Tự trả lời bằng lời của bạn, ngắn gọn:
-- =====================================================================

-- 1. Điều quan trọng nhất bạn rút ra về "Case chat realtime: data model conversation, participant, message, read receipt" hôm nay là gì (tối đa 3 câu)?
--    ...

-- 2. Bài nào khó nhất và bạn tìm ra cách làm như thế nào?
--    ...

-- 3. Lỗi hoặc bẫy dễ gặp nhất ở chủ đề này và cách tránh?
--    ...

-- 4. Một lỗi sai bạn mắc trong lab này và cách bạn phát hiện ra nó:
--    ...

-- 5. Đầu ra theo lộ trình đã xong chưa? → ERD + query chính.
--    ...

-- GỢI Ý Ý CHÍNH (từ các bài trên):
--   • Read receipt dạng "đã đọc đến id N" gọn hơn một dòng mỗi tin nhắn mỗi người.
--   • ma_client do client sinh ra, là khóa idempotency khi retry.
--   • id tăng đơn điệu, duy nhất → keyset ổn định, không trùng thời điểm.


-- =====================================================================
-- PHẦN CUỐI — DỌN DẸP (chạy khi làm xong tất cả) (1 phút)
-- =====================================================================
DROP SCHEMA lab CASCADE;
RESET search_path;
