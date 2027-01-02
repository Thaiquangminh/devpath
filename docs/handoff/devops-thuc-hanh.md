# devops-thuc-hanh

Theory/labs expansion (theory, exercise, answer parts; additions only): **done for all 20 days**.
Extra questions: round 1 done (+4 per day, +8 per week, 120 questions).

How it was checked: outputs quoted in the lessons come from real runs (Docker, kind v0.33 / Kubernetes 1.37, Terraform 1.17, Helm 4.3, Prometheus, PostgreSQL 17) with a copy of the sample app. Timings are from one laptop.

Not run, written from documented behaviour:
- GitHub Actions snippets (cache, summary job, merge queue), OIDC trust conditions, S3 state locking, Argo CD settings.
- Day 2: `docker history` for the ENV case.
- Day 11 HPA notes (only the original lab text was measured); day 12 `ndots` cost estimate and the AND/OR policy example.
- Day 14 steps 8, 9 (`-lock-timeout`) and 11; day 15 `kiem.sh`; day 16 step 9 (prune script) and step 11.
- Day 17 step 8 (`metric_relabel_configs`).
