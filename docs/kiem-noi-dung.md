# Content review log

Maintained by the coordinator session. Baseline: `git diff 6226e26e2c2227a25717c0a38c00f6b56167a378 -- content` shows every fix made during this review.
`[x]` means the reviewer reported it and the coordinator checked the fixes. Do not re-read a checked item.

## Done

### dotnet-chuyen-sau (16 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all 16 lessons, `topic.md`, every `week.md`, weekly quizzes, final exam. Daily quiz explanations were not re-read as a separate pass.
- Verified: 24 C# snippets compile on .NET 8; log order (day 5), `Batch` (day 7), leak test (day 10), JSON (day 14), SQL (day 7) and two Npgsql functions (day 15, temporary Postgres 17) were run.
- Not run: bash, k6 and Polly snippets. No online documentation was consulted.
- Fixed `week-04/day-014.md`: the claim that every new `JsonSerializerOptions` rebuilds the type cache is wrong since .NET 7. Updated theory, exercise 4, answer 4 and one quiz question.
- Fixed final exam question 3: it asked for two consequences but the code has only one.

### co-so-du-lieu-chuyen-sau (20 lessons, reviewer 23bba2)

- Read: theory, labs and answers of all 20 lessons, 5 weekly quizzes, 2 exams, `topic.md`, `week.md`. Daily quizzes: questions, correct answers and explanations only; wrong options not read closely in this pass.
- Verified: the course SQL ran on a temporary Postgres 17; expected results of days 8, 11 (step 1) and 12 match. Expected results of other days not compared.
- Not run (Docker off): pgbench, pg_dump/PITR, replication, PgBouncer, Redis, MongoDB, DuckDB labs. No online documentation consulted.
- Fixed `week-01/day-004.md`: noted that .NET `Guid.CreateVersion7()` is only millisecond-ordered.
- Fixed `week-04/day-013.md`: added the missing NOT NULL step before `ADD PRIMARY KEY USING INDEX`, which otherwise scans the table under an exclusive lock.

### he-phan-tan-thuc-hanh (16 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all 16 lessons, 4 weekly quizzes, final exam, `topic.md`, `week.md`. Daily quizzes of days 1–8: questions, correct answers and explanations; days 9–16 were written by this reviewer and checked earlier by the coordinator.
- Verified: 14 C# snippets compile on .NET 8; all SQL ran on a temporary Postgres and matches the answers. The RabbitMQ 4.4 `basic.nack` claim (day 2) was checked by the coordinator against the official quorum queue docs.
- Not run: anything needing a broker (RabbitMQ, Kafka, docker compose).
- Fixed `week-02/day-007.md` (coordinator): answer 1 allows cancel after payment, contradicting "payment is the pivot"; added one sentence saying the pivot then moves to shipment hand-over.

### ddd-modular-monolith (16 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all 16 lessons, final exam, `topic.md`, `week.md`. Weekly and daily quizzes: questions, correct answers and explanations (daily quiz wrong options were reviewed earlier by the coordinator).
- Verified: C# snippets compile on .NET 8 except illustrative use-case code (day 10) that lacks its dependencies; SQL matches on a temporary Postgres, except two illustrations (days 9, 12) using tables the learner creates.
- Not run: C# behaviour tests. No online documentation consulted.
- Fixed `week-04/final-exam.md`: the answer section gave two conflicting scoring scales.

### phong-van-backend-dotnet (24 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all lessons, weekly quizzes, big exam and final exam. Daily quizzes: questions, correct answers and explanations only (week 3: answers only). `week.md`/`topic.md` not reviewed for weeks 3–6.
- Run: week 1 prediction snippets, SQL of week 3 and days 19, 24 on temporary Postgres; main C# snippets compile on .NET 8.
- Not run: timing figures, Docker lab (day 21), 2-million-row experiment (day 10), breaker simulation (day 20), Postgres/EF experiments of days 7–8.
- Fixed: day 2 (Java field initialisation), day 3 (lab 5B outcome), day 5 (missing `UseAuthorization`, one quiz question), day 9 (answer 4 missing a row), day 21 (`docker stop -t 5`).

### thuat-toan-phong-van (24 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all lessons, weekly quizzes, big and final exams. Daily quizzes: questions, correct answers and explanations only. `week.md` not reviewed.
- Verified: main solutions of all 24 lessons matched brute force on 3,000 random cases (.NET 8); quoted figures match.
- Not re-measured: timing and memory tables.
- Nothing to fix.

### aws-chuyen-sau (32 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all lessons, weekly quizzes, big exam, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read. No AWS resources were created to try the labs.
- Fixed: days 6, 7, 8, 9 (and week 3 quiz), 10, 12, 13, 14, 16, 17, 20, 21, 22, 23, 25, 26, 28, 30, 31. One daily quiz question of day 9 reworded.
- Fixed by coordinator: duplicated numbering in the week 4 big exam rubric; day 30 workflow built an x86 image for an ARM64 task, now runs on an ARM runner.

### devops-thuc-hanh (20 lessons, reviewer 23bba2)

- Read: theory, labs and answers of all lessons, weekly quizzes, big exam, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read.
- Verified: SHAs of 5 GitHub actions match their tags; `Program.cs` and `Metrics.cs` compile and run (on .NET 8).
- Not run: Docker, kind, Terraform, Prometheus and actionlint labs (Docker off, tools not installed).
- Fixed: day 6 step 1 (wrong file name), day 20 expected row count (only true on an empty volume).

### bao-mat-co-ban (20 lessons, reviewer 23bba2)

- Read: theory, labs and answers of all lessons, weekly quizzes, big exam, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read.
- Verified: C#, Python and SQL snippets that run locally (.NET 8, temporary Postgres); week 5 Semgrep rules.
- Not run: labs needing Docker or a browser (Keycloak, Juice Shop, ZAP, Trivy, gitleaks).
- Fixed: day 3 (openssl fallback command), day 12 (schema name), day 14 (two grep commands), day 15 (non-root low ports), day 18 (Decree 13/2023 replaced by Decree 356/2025), big and final exam (missing "extension" headings).
- Coordinator: day 18, limited the 72-hour notification deadline to the cases defined by law. Exact scope should be confirmed against the original legal text.

### mang-may-tinh (20 lessons, reviewer 23bba2)

- Read: theory, labs and answers of all lessons, weekly quizzes, big exam, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read.
- Verified: C# of days 3, 6, 7, 8, 12, 13 (.NET 8). The nginx 1.29.7 upstream keepalive default was confirmed by the coordinator against the nginx blog.
- Not run: Docker labs.
- Fixed: day 10 lab (curl variable fails in zsh), day 13 (nginx default changed), big and final exam (missing "extension" headings), day 20 grading command (port 8443).

### he-dieu-hanh-linux (20 lessons, reviewer 23bba2)

- Read: theory, labs and answers of all lessons, weekly quizzes, big exam, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read.
- Verified: figures of the day 3 log lab.
- Not run: Linux labs (Docker off, machine is macOS).
- Fixed: day 20 release script (a failed first release created a self-referencing symlink), day 19 answer (timing stated more loosely).

### du-lieu-va-ai (20 lessons, reviewer 23bba2)

- Read: theory, labs and answers of all lessons, 5 weekly quizzes, big exam, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read.
- Verified: Python lab code of all 20 lessons (figures in the answers match); the day 18 ONNX C# class compiles.
- Not run: real Anthropic API calls, uvicorn + curl, pgvector.
- Nothing wrong. Cosmetic, not changed: exercise numbering jumps into the "extension" part (days 6, 8, 17).

### design-doc-va-dan-dat-ky-thuat (8 lessons, reviewer 23bba2)

- Read: theory, exercises and answers of all lessons, 2 weekly quizzes, final exam. Daily quizzes: questions, correct answers and explanations only. `week.md` not read.
- Verified: all calculations recomputed; day 3 C# code run.
- Fixed `week-01/day-003.md`: 17.5 days should be 17.4 (also where the figure is reused).

### english (reviewer 23bba2)

- Read: grammar (rules and every item), dictation, reading (passages, questions, explanations), writing (prompts and samples), vocabulary (1737 words: word, part of speech, meaning, example), `toeic/test-01` (200 questions, transcripts, explanations). No ids changed.
- Fixed: grammar item `mo15` (the expected answer duplicated "to work"), the example of the word "sense" in `vocab.json`, one preposition in `reading.json` (earlier pass).

## lo-trinh-6-thang

All 26 weeks reviewed, split between several reviewers. The notes per week say what was not read or not run. All 184 unit tests passed after the last week; integration tests and Docker labs were not run.

### Reviewer e20673: lo-trinh-6-thang

- [x] week-01 (lessons, quiz, `topic.md`, `week.md`, comments and expected results in `.sql` read; answer queries run on Postgres 17 TPC-H sf=1 and DuckDB. Fixed two answer queries that did not finish, one schema mismatch, references to nonexistent files, and the "three groups" average in day 3)
- [x] week-02 (days 008–014, weekly quiz, `week.md` read, repeated theory of days 012–014 skimmed; answer SQL run on TPC-H sf=1; big answers not compared with every task; fixed: two `NOT IN` queries that ran for hours, a join claim in day 012, hash memory note in day 011, selectivity wording in day 010)
- [x] week-03 (days 015–021, weekly quiz, `week.md` read; all .big SQL and notebook 016 run on a temporary Postgres; .task.sql only run, C# and figures only read; fixed: broken blocks in days 016 and 020, concurrency token in day 018, lab answer of day 019, impossible figure in day 021, SQL answers of days 015, 016, 018)
- [x] week-04 (days 022–028, weekly quiz, big exam, `week.md` read; four C# samples built on .NET 8; wrong options of daily quizzes not checked; no technical errors, code block labels fixed, one also in day 034)
- [x] week-05 (lessons, exercises, answers, day 032 SQL read; SQL of days 029, 030 and 032 run on a temporary Postgres with reduced data; performance figures not rebuilt; wrong options of daily quizzes not checked; fixed: broken k6 script block in day 029)
- [x] week-06 (days 036–042 and weekly quiz read; a few StackExchange.Redis snippets compiled, Redis commands, figures and labs not run; fixed: rate limit not partitioned by IP in day 040, HybridCache version requirement in days 037 and 039)
- [x] week-07 (days 043–049 and weekly quiz read; day 049 importer, day 046 temp-table SQL and `Task.WhenAll` error order run, performance tables and S3 mini code not run; fixed: resume answer of day 049, COPY failing on bad rows in day 046, presigned upload URL claim in day 047)
- [x] week-08 (lessons, exercises, answers, `week.md`, weekly quiz read; wrong options of daily quizzes not checked; labs not rebuilt; fixed: a wrong estimate in a quiz explanation of day 050; big exam read)
- [x] week-09 (lessons, exercises, answers, `week.md`, weekly quiz read; wrong options of daily quizzes not checked; labs not rebuilt; fixed: `IPNetwork` ambiguity in day 057, lab values in days 059 and 060)
- [x] week-10 (lessons, exercises, answers, `week.md`, weekly quiz read; wrong options of daily quizzes not checked; labs not rebuilt; fixed: unpinned `RabbitMQ.Client` version in day 064, missing `ConfirmSelect` and column names in day 067)
- [x] week-11 (days 71–77 and quiz read; regex growth and `Path.GetFullPath` tried; RLS/GRANT audit parts read only. Fixed days 73 and 75)
- [x] week-12 (days 78–84, quiz and big exam read; calculations checked by hand, no code or SQL run. Fixed a wrong figure in big exam 6c and a reversed string-comparison point in day 81)
- [x] week-13 (days 85–91 and quiz read; JSON behaviour tried on .NET, k6 and Testcontainers not run. Fixed days 86 and 88, plus week 12 big exam answer 9)
- [x] week-14 (days 092–098 and quiz read; Docker/Nginx figures not re-measured; fixed: `IPNetwork` ambiguity and missing HTTPS port in day 096, gitleaks token and a wrong 150 s calculation in day 097)
- [x] week-15 (days 099–105 and quiz read; costs recomputed by hand, AWS not called and price lists not re-checked; fixed: GitHub OIDC `sub` format and App Runner closure in days 100 and 102 (both checked on the web), ALB 503 condition in day 101, break-even figure in day 102)
- [x] week-16 (days 106–112, weekly quiz, big exam and day 107 SQL read, SQL answer run on a temporary Postgres with empty stand-in tables; LocalStack/S3/SQS not run; fixed: App Runner in day 106, missing COMMIT in day 107, upload confirmation flow in day 108, missing NOT NULL in big exam question 9, column dropped too early in day 107 answer 7.1)
- [x] week-17 (days 113–119, weekly quiz and day 115 SQL read; SQL files run on a temporary Postgres with empty stand-in tables; quorum and nested-retry C# run, saga, Lamport and Redis code only read; fixed: retry wording in day 114, primary key in day 115, missing transaction in day 115 answer 7.1, advisory lock claim in day 116)
- [x] week-18 (lessons, exercises, answers and quiz read; nothing to fix)
- [x] week-19 (lessons, exercises, answers and quiz read; fixed the answer to day 128 lab 3.3 (not idempotent, session not updated), added the missing `uploaded` status, and dead file references)
- [x] week-20 (lessons, exercises, answers, quiz and exams read; fixed: day 137 answer 3.6 measured only one side, day 135 lab INSERT lacked a column list)
- [x] week-21 (lessons, exercises, answers, quiz and exams read; nothing to fix)
- [x] week-22 (theory, exercises, answers and quiz read, summary parts only skimmed; no content errors)
- [x] week-23 (theory, exercises, answers and quiz read, day 160 SQL answer run; summary parts not read; no content errors)
- [x] week-24 (lessons, exercises, answers, quiz, exams and `week.md` read; quick summaries not read; no content errors)
- [x] week-25 (lessons, exercises, answers, quiz, exams and `week.md` read; quick summaries not read; fixed: answer 2 of day 170 expected an approved row, day 171 lab 3 used a different spread formula from its theory)
- [x] week-26 (lessons, exercises, answers, quiz, exams and `week.md` read; quick summaries not read; no content errors)

### Reviewer 23bba2: other courses


`week.md` of weeks 18–26 and `topic.md` were read after those weeks were ticked.

Code blocks wrongly labelled `sql` in days 036, 037, 039–042 and 149 were relabelled afterwards.

## Open questions

- lo-trinh days 008–012: the labs expect primary keys named `pk_orders`, `pk_customer`, …; no TPC-H loading instructions with those names were found (searched only, setup docs not read in full).

- lo-trinh day 061: the summary puts retry inside the circuit breaker, while the standard pipeline of `Microsoft.Extensions.Http.Resilience` puts retry outside. Both work.
- lo-trinh day 069: theory says `uploading -> processing`, the answer says `uploaded -> processing`.

- lo-trinh day 100: the policy limits `s3:ListBucket` with an `s3:prefix` condition, yet lab step 4d and the quiz say a missing object returns 404 once `ListBucket` is granted. With that condition, `GetObject` on a missing key may still return 403. Not tested on AWS.

- `co-so-du-lieu-chuyen-sau` day 17, lab step 5: expects `SET` to fail with OOM right after switching to `noeviction`; may still return OK if memory is just under `maxmemory`. Needs a real Redis to check.
- `phong-van-backend-dotnet` day 1: measured figures depend on method (32 MB/4 MB holds only with preallocated capacity; reviewer measured 41/8 MB with plain `Add`, and 4.8 MB against 6.4 MB stated for struct keys). Not changed.
- `phong-van-backend-dotnet` day 21 lab step 3: with a shell-form ENTRYPOINT, newer Debian `/bin/sh` may exec the command directly, showing no difference. Needs Docker to check.
- `phong-van-backend-dotnet` day 9 (ROWS/RANGE averages 20.0 and 25.0) uses a `sales` table with no data given; day 20 breaker figures 200/176 assume 200 requests but the lesson does not say so.
- `aws-chuyen-sau` day 12: says an integration timeout returns 504; an HTTP API may return 503. No firm source found yet.
- `aws-chuyen-sau` day 32: the exercise assumes 2 TB of CloudFront egress while the theory estimates about 60 TB a month at a similar scale. Left as a separate assumption.
- `he-dieu-hanh-linux` day 13: claims `systemd-analyze security` drops below 3 (OK) after the lab hardening; the reviewer suspects 3–4. Needs a Linux machine to check.
- `lo-trinh-6-thang` day 75: the API runs on localhost:5000, which AirPlay Receiver often occupies on macOS. Not changed.
- `lo-trinh-6-thang` day 128: the two schemas use different status names (`processing`/`failed` versus `rejected`). Not changed.
