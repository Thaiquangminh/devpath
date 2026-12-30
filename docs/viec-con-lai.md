# Remaining work (as of 29/12/2026)

Figures come from the files in `content/`.

## 1. Daily quizzes: 44 lessons (352 questions)

| Done | Course | Lessons missing a quiz | Count | Previously assigned to session |
|---|---|---|---|---|
| [x] | `co-so-du-lieu-chuyen-sau` | weeks 3–5 (`day-009` → `day-020`) | 12 | Tiến độ sinh bài học tuần 26 |
| [x] | `dotnet-chuyen-sau` | all 4 weeks (`day-001` → `day-016`) | 16 | Tiến độ sinh bài học tuần 26 |
| [x] | `he-phan-tan-thuc-hanh` | all 4 weeks (`day-001` → `day-016`) | 16 | Cách chạy backend DevPath |

Requirements per lesson:
- 8 questions, after `<!-- quiz -->` at the end of `day-NNN.md`. Format: `docs/noi-dung.md`.
- Each question `## `, 4 options, exactly 1 `- [x]`, with a `>` explanation.
- The correct answer should not usually be the longest one.
- No duplicate question titles within a course.

Daily quizzes were already complete in the other 11 courses (including `lo-trinh-6-thang` 182/182).
All 14 courses have weekly `quiz.md` and exam files.

## 1b. Lessons that were missing a quiz

These files already had theory, exercise and answer; only `<!-- quiz -->` was missing. No file was left half-written (all three sections and ``` pairs checked).

### `content/co-so-du-lieu-chuyen-sau/`

- [x] `week-03/day-009.md`: MVCC và các mức cô lập
- [x] `week-03/day-010.md`: Khóa, hàng đợi khóa và deadlock
- [x] `week-03/day-011.md`: WAL, checkpoint và độ bền
- [x] `week-03/day-012.md`: VACUUM, bloat và wraparound
- [x] `week-04/day-013.md`: Đổi lược đồ không gián đoạn
- [x] `week-04/day-014.md`: Sao lưu và khôi phục theo thời điểm
- [x] `week-04/day-015.md`: Replication và chuyển đổi dự phòng
- [x] `week-04/day-016.md`: Phân vùng, chia shard và quản lý kết nối
- [x] `week-05/day-017.md`: Redis: cấu trúc dữ liệu trong bộ nhớ
- [x] `week-05/day-018.md`: MongoDB và mô hình tài liệu
- [x] `week-05/day-019.md`: Bản đồ các kho dữ liệu và cách chọn
- [x] `week-05/day-020.md`: Dự án cuối: thiết kế, làm nhanh và vận hành một database

### `content/dotnet-chuyen-sau/`

- [x] `week-01/day-001.md`: Từ C# đến mã máy: JIT, tiered compilation và AOT
- [x] `week-01/day-002.md`: GC chuyên sâu: chế độ, LOH và cấu hình trong container
- [x] `week-01/day-003.md`: Span, Memory, ArrayPool và stackalloc
- [x] `week-01/day-004.md`: Đo hiệu năng đúng cách với BenchmarkDotNet
- [x] `week-02/day-005.md`: Bên trong async/await
- [x] `week-02/day-006.md`: Thread pool và hiện tượng cạn luồng
- [x] `week-02/day-007.md`: Channel, xử lý nền và áp lực ngược
- [x] `week-02/day-008.md`: Khóa, Interlocked và cấu trúc bất biến
- [x] `week-03/day-009.md`: Bộ công cụ chẩn đoán và cách tiếp cận
- [x] `week-03/day-010.md`: Săn rò rỉ bộ nhớ bằng dump
- [x] `week-03/day-011.md`: CPU cao, treo và tranh khóa
- [x] `week-03/day-012.md`: Quan sát với OpenTelemetry
- [x] `week-04/day-013.md`: Gọi dịch vụ ngoài: HttpClient và khả năng chịu lỗi
- [x] `week-04/day-014.md`: JSON, streaming và cache phản hồi
- [x] `week-04/day-015.md`: Npgsql và EF Core ở tải cao
- [x] `week-04/day-016.md`: Load test, tính sức chứa và dự án cuối

### `content/he-phan-tan-thuc-hanh/`

- [x] `week-01/day-001.md`: Vì sao cần thông điệp và chọn loại nào
- [x] `week-01/day-002.md`: RabbitMQ: exchange, ack, prefetch và hàng đợi lỗi
- [x] `week-01/day-003.md`: Kafka: partition, offset và consumer group
- [x] `week-01/day-004.md`: Thứ tự, phân chia lại và partition nóng
- [x] `week-02/day-005.md`: Consumer idempotent
- [x] `week-02/day-006.md`: Transactional outbox
- [x] `week-02/day-007.md`: Saga và hành động bù trừ
- [x] `week-02/day-008.md`: Chuỗi lỗi dây chuyền và cách chặn
- [x] `week-03/day-009.md`: Thời gian và thứ tự sự kiện
- [x] `week-03/day-010.md`: Sao chép, quorum và đồng thuận
- [x] `week-03/day-011.md`: Khóa phân tán và fencing token
- [x] `week-03/day-012.md`: CDC, CQRS và event sourcing
- [x] `week-04/day-013.md`: Theo dõi luồng bất đồng bộ
- [x] `week-04/day-014.md`: Tiến hóa hợp đồng thông điệp
- [x] `week-04/day-015.md`: Giới hạn tốc độ và chia sẻ công bằng
- [x] `week-04/day-016.md`: Thử làm hỏng và dự án cuối

## 2. Checks still owed

- [x] Review `ddd-modular-monolith` answers (16 lessons, 128 questions): no wrong answers; fixed the wording of one question in `day-016`.
- [x] Review answers of the 44 lessons in section 1.
- [x] Check the new reading comprehension answers in `content/english/reading.json` (72/72): none wrong; fixed one preposition error in `volunteer-shelter`.
- [x] Read the new parts of `content/english/dictation.json` and `writing.json`: nothing to fix.
- [x] Re-read the wrong options in `lo-trinh-6-thang` weeks 7–10 (334 questions): no change needed.
- [x] Theory, practice tasks, sample code, exam papers: reviewed; limits and open questions in `docs/kiem-noi-dung.md`.

## 3. Ask before doing

- [x] English section: `vocab.json` and `toeic/` proofread (round 2), see `docs/kiem-noi-dung.md`. No new content added.

## 4. Wrap-up

- [x] `cd backend && dotnet test`: passed, unit 184/184 and integration 111/111 (2026-12-29).
- [x] `cd frontend && npx tsc --noEmit && npx vite build && npm test`: passed, 74/74 tests.
- [x] Upload the courses again on the "Bài học" page (`content/` only loads automatically when the database has no lessons). (done 2026-12-29: written to the local dev database)
- [x] Commit, message in English.

## Left to do (2026-12-29)

- [ ] lo-trinh day 100: try on a real AWS account whether a missing object returns 403 or 404 with an `s3:prefix` condition.
- [ ] Run the labs listed as not run in `docs/kiem-noi-dung.md`, when you reach them.
- [ ] Open a pull request for `chore/content-review-english-docs` and merge it.
- [ ] Update the content on the deployed server, if there is one.

## Continuing on another machine

Lessons live in the database and `content/` only loads when the database has no lessons. Study progress is not in git.

- New database: start the backend, everything loads.
- Database with old lessons: upload each course again on the "Bài học" page, or run the command below and restart the backend. It removes every stored lesson, including courses that exist only in that database; progress is kept.

  ```bash
  docker compose exec -T db psql -U devpath -d devpath -c 'DELETE FROM content_files;'
  ```

## Saving usage limits

- Do not re-read what is already marked checked; review only the changes and a small sample.
- Quick content check: `cd backend && dotnet test tests/DevPath.UnitTests --filter "FullyQualifiedName~RealContentTests"`.
