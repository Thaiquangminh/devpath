# lo-trinh-6-thang: question round 3

- Done: all 26 weeks, +4 questions per day and +8 or more per weekly quiz (936 in total; check3.py reports 0 errors, content loader 4063 questions, 0 errors).
- Weeks 15-26 were appended while another session was editing explanation lines in the same files. Facts in these questions were not checked by running code.

## Quiz explanations, weeks 14–26 (2027-01-01)

- Added one sentence to the `>` line of 1,589 existing questions saying why the tempting wrong options are wrong.
- Titles, correct answers and wrong options were not changed, so question ids are unchanged. The diff removes only `>` lines.
- Questions appended to weeks 15–26 by the daily theory/quiz session during this pass were not touched.
- No wrong correct-answer was noticed while reading through. This was a reading review, not a lab verification.
- Load check: 3919 questions, 0 errors.

## Theory and lab expansion (weeks 1-13)

- Added to 28 days that had under about 1,350 words before the quiz: 015, 043, 048, 057, 058, 063, 066, 067, 069, 070, 073, 074, 075, 076, 078, 079, 080, 081, 082, 083, 084, 085-091.
- Per day: a deeper theory section, a break-and-fix exercise and its answer. Only additions; quizzes untouched; not committed.
- Not run as printed: most suggested fixes, the SAVEPOINT and JsonIgnore variants (066, 073), lessons' UI rendering.
- Weeks 14-26 were not touched by this work.

## Theory and lab expansion (weeks 14-26)

- Added to 81 days: 092-098, 103, 106, 108, 110 and 113-182. Each got one theory section, one exercise and its answer. Only additions; quizzes untouched; not committed.
- Word counts before the quiz are now at least about 720; 23 days are still under 900 (mostly weeks 24-26).
- Where a section reports measured output, it was run locally (.NET, PostgreSQL 16, Redis 7, Docker, Compose, Nginx). Numbers marked illustrative or assumed were not measured.
- Not run: most of the new "try it yourself" steps, and statements about AWS (ECS, Lambda, S3, IAM), GitHub Actions, SignalR and similar platform behaviour, which come from documentation knowledge and should be spot-checked.
- Load check for this course: 4063 questions, 0 errors.
