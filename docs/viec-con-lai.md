# Việc còn lại (chốt ngày 29/12/2026)

Số liệu lấy từ file trong `content/` sau khi tạm dừng các agent.

## 1. Viết trắc nghiệm ngày: 44 bài (352 câu)

| Xong | Khóa | Bài còn thiếu | Số bài | Trước đó giao cho phiên |
|---|---|---|---|---|
| [ ] | `co-so-du-lieu-chuyen-sau` | tuần 3–5 (`day-009` → `day-020`) | 12 | Tiến độ sinh bài học tuần 26 |
| [ ] | `dotnet-chuyen-sau` | cả 4 tuần (`day-001` → `day-016`) | 16 | Tiến độ sinh bài học tuần 26 |
| [ ] | `he-phan-tan-thuc-hanh` | cả 4 tuần (`day-001` → `day-016`) | 16 | Cách chạy backend DevPath |

Yêu cầu cho mỗi bài:
- 8 câu, đặt sau `<!-- quiz -->` ở cuối `day-NNN.md`. Định dạng: `docs/noi-dung.md`.
- Mỗi câu `## `, 4 lựa chọn, đúng 1 `- [x]`, có giải thích `>`.
- Đáp án đúng không nên thường xuyên là câu dài nhất.
- Không trùng tiêu đề câu hỏi trong cùng khóa.

Đã đủ trắc nghiệm ngày: 11 khóa còn lại (gồm `lo-trinh-6-thang` 182/182).
Cả 14 khóa đều đã có `quiz.md` tuần và file thi.

## 1b. Từng bài còn thiếu trắc nghiệm

Các file này đã có đủ lý thuyết, bài tập và đáp án, chỉ thiếu phần `<!-- quiz -->`. Không thấy file nào bị viết dở giữa chừng (đã kiểm đủ ba phần và cặp ```).

### `content/co-so-du-lieu-chuyen-sau/`

- [ ] `week-03/day-009.md`: MVCC và các mức cô lập
- [ ] `week-03/day-010.md`: Khóa, hàng đợi khóa và deadlock
- [ ] `week-03/day-011.md`: WAL, checkpoint và độ bền
- [ ] `week-03/day-012.md`: VACUUM, bloat và wraparound
- [ ] `week-04/day-013.md`: Đổi lược đồ không gián đoạn
- [ ] `week-04/day-014.md`: Sao lưu và khôi phục theo thời điểm
- [ ] `week-04/day-015.md`: Replication và chuyển đổi dự phòng
- [ ] `week-04/day-016.md`: Phân vùng, chia shard và quản lý kết nối
- [ ] `week-05/day-017.md`: Redis: cấu trúc dữ liệu trong bộ nhớ
- [ ] `week-05/day-018.md`: MongoDB và mô hình tài liệu
- [ ] `week-05/day-019.md`: Bản đồ các kho dữ liệu và cách chọn
- [ ] `week-05/day-020.md`: Dự án cuối: thiết kế, làm nhanh và vận hành một database

### `content/dotnet-chuyen-sau/`

- [ ] `week-01/day-001.md`: Từ C# đến mã máy: JIT, tiered compilation và AOT
- [ ] `week-01/day-002.md`: GC chuyên sâu: chế độ, LOH và cấu hình trong container
- [ ] `week-01/day-003.md`: Span, Memory, ArrayPool và stackalloc
- [ ] `week-01/day-004.md`: Đo hiệu năng đúng cách với BenchmarkDotNet
- [ ] `week-02/day-005.md`: Bên trong async/await
- [ ] `week-02/day-006.md`: Thread pool và hiện tượng cạn luồng
- [ ] `week-02/day-007.md`: Channel, xử lý nền và áp lực ngược
- [ ] `week-02/day-008.md`: Khóa, Interlocked và cấu trúc bất biến
- [ ] `week-03/day-009.md`: Bộ công cụ chẩn đoán và cách tiếp cận
- [ ] `week-03/day-010.md`: Săn rò rỉ bộ nhớ bằng dump
- [ ] `week-03/day-011.md`: CPU cao, treo và tranh khóa
- [ ] `week-03/day-012.md`: Quan sát với OpenTelemetry
- [ ] `week-04/day-013.md`: Gọi dịch vụ ngoài: HttpClient và khả năng chịu lỗi
- [ ] `week-04/day-014.md`: JSON, streaming và cache phản hồi
- [ ] `week-04/day-015.md`: Npgsql và EF Core ở tải cao
- [ ] `week-04/day-016.md`: Load test, tính sức chứa và dự án cuối

### `content/he-phan-tan-thuc-hanh/`

- [ ] `week-01/day-001.md`: Vì sao cần thông điệp và chọn loại nào
- [ ] `week-01/day-002.md`: RabbitMQ: exchange, ack, prefetch và hàng đợi lỗi
- [ ] `week-01/day-003.md`: Kafka: partition, offset và consumer group
- [ ] `week-01/day-004.md`: Thứ tự, phân chia lại và partition nóng
- [ ] `week-02/day-005.md`: Consumer idempotent
- [ ] `week-02/day-006.md`: Transactional outbox
- [ ] `week-02/day-007.md`: Saga và hành động bù trừ
- [ ] `week-02/day-008.md`: Chuỗi lỗi dây chuyền và cách chặn
- [ ] `week-03/day-009.md`: Thời gian và thứ tự sự kiện
- [ ] `week-03/day-010.md`: Sao chép, quorum và đồng thuận
- [ ] `week-03/day-011.md`: Khóa phân tán và fencing token
- [ ] `week-03/day-012.md`: CDC, CQRS và event sourcing
- [ ] `week-04/day-013.md`: Theo dõi luồng bất đồng bộ
- [ ] `week-04/day-014.md`: Tiến hóa hợp đồng thông điệp
- [ ] `week-04/day-015.md`: Giới hạn tốc độ và chia sẻ công bằng
- [ ] `week-04/day-016.md`: Thử làm hỏng và dự án cuối

## 2. Kiểm tra còn nợ

- [ ] Đọc đáp án `ddd-modular-monolith` (16 bài, 128 câu): **chưa ai kiểm lại**.
- [ ] Đọc đáp án của 44 bài ở mục 1 sau khi viết xong.
- [ ] Đối chiếu đáp án đọc hiểu mới trong `content/english/reading.json` với bài đọc (72 câu mới, mới đối chiếu 2 câu).
- [ ] Đọc phần mới thêm trong `content/english/dictation.json` và `writing.json`.
- [ ] Đọc lại các lựa chọn sai của `lo-trinh-6-thang` tuần 7–10 (đã viết lại sau lần kiểm).
- [ ] Lý thuyết, bài thực hành, code mẫu, đề thi: chưa được kiểm nội dung. Nhiều bài lý thuyết đã được viết dài thêm sau lần kiểm.

## 3. Hỏi lại trước khi làm

- [ ] Phần tiếng Anh: mới xong "đợt 1" (grammar, reading, dictation, writing). `vocab.json` và `toeic/` chưa đổi. Có cần đợt 2 không?

## 4. Chốt sau khi viết xong

- [ ] `cd backend && dotnet test` (unit 184/184 đã đạt ở lần chạy cuối; integration tôi chưa tự chạy).
- [ ] `cd frontend && npx tsc --noEmit && npx vite build && npm test` (tôi chưa chạy).
- [ ] Upload lại các khóa ở trang "Bài học" (`content/` chỉ tự nạp khi DB chưa có bài).
- [ ] Commit (đang có nhiều thay đổi chưa commit, gồm cả code backend). Message bằng tiếng Anh.

## Gợi ý để đỡ tốn limit

- Chạy **một** phiên viết, làm lần lượt từng tuần, thay vì 3–4 phiên song song.
- Chỉ kiểm sau mỗi khóa, không cần theo dõi liên tục.
- Kiểm nhanh nội dung: `cd backend && dotnet test tests/DevPath.UnitTests --filter "FullyQualifiedName~RealContentTests"`.

## Câu lệnh mở đầu cho phiên mới ngày mai

> Đọc `docs/viec-con-lai.md`, làm mục 1 lần lượt từng tuần, không chạy song song nhiều phiên. Xong mỗi khóa thì chạy `RealContentTests`, đọc lại đáp án rồi đánh dấu `[x]` trong file. Không commit.
