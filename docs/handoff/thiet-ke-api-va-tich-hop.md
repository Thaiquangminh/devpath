# thiet-ke-api-va-tich-hop

Status: complete. 4 weeks, 16 days, 4 weekly quizzes, final exam, 288 questions (14 per day, 16 per week).

Run for real (.NET 10 single-file apps, PostgreSQL 16 in a throwaway container):
- Every C# program printed in the lessons; the outputs shown come from those runs (request ids shortened, some lines condensed).
- SQL timings in day 3, 20-way parallel tests (days 4 and 7), crash and takeover (day 7), gRPC server/client, evolution and client load balancing with a killed server (days 9-10), webhook sender/receiver (days 11-12), fake bank (day 13), key rotation (day 14), mTLS cases (day 15), contract verifier and exclusion constraint (day 16), oasdiff (day 5).
- Exercise answers checked by running: 2B, 3B1, 4A3/B1/B2 failures, 5B2/C2, 6B, 7A2/A3/B2, 8A1/B1, 9B2, 10A2/A3/B4, 11B2, 13A/B1, 14A2/A3/B1, 15A2/A3.

Not run (written from knowledge or reasoning):
- Day 4 B1-B3 fixes, day 5 GitHub Actions step, day 8 B2-B3, day 9 B1 (Release) and B3, day 10 B2/B3, day 11 B1/B3, day 12 B, day 13 B2/B3, day 15 B (two CAs).
- Kubernetes, Envoy, buf and service mesh statements; the "real situation" stories are illustrative, not documented incidents.

Content loads with the e2e tool: 0 errors. Not loaded into the dev database, not committed.
