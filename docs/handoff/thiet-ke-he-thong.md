# Handoff: course `thiet-ke-he-thong` (order 16)

## Done
- `topic.md` (status ready), 4 weeks x 4 days (days 001-016), 4 week quizzes, final exam.
- 288 questions: 16 day quizzes x 14, 4 week quizzes x 16. No duplicate titles.
- Every day has theory (1,800+ words), exercises with answers and a common-mistakes section.
- Load check (copy of the e2e checker limited to this folder): 0 errors.
- Not committed by the author of the course.

## Run for real (own throwaway `postgres:16` container and Python)
Percentiles (day 1), table/index sizes (day 2), base62 and `ON CONFLICT` (day 3), `SKIP LOCKED` job queue (day 4), feed queries on 1M rows (day 5), `pgbench` single row vs slots (day 6), trigram search (day 7), message dedup and sequence gap (day 8), overselling and conditional update (day 9), idempotent ledger (day 10), scheduler tick and DST arithmetic (day 11), row level security (day 13), batch backfill, `NOT VALID`, lock queue and `lock_timeout` (day 14), M/M/1 simulation (day 15).

Timings and throughput come from one 8-core laptop; they illustrate ratios only.

## Not verified by running
- Day 2 log/chat sizing uses assumed inputs. Python/C# snippet in the day 3 answer.
- Claims about Redis (HLL, INCR, GETDEL), EF, Kubernetes CronJob, S3 POST policy, payment gateway behaviour.
- `EXCLUDE` constraint, `pg_stat_activity` queries, `VALIDATE CONSTRAINT`, `CONCURRENTLY`, the `set_config` variant.
- Day 8 exercise 2 sequence scenario, the two-servers claim on day 15, the merge SQL in day 11 exercise 1.
- Lessons were not opened in the web UI.
