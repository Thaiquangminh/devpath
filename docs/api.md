# API

## General conventions

- Base: `/api`, JSON (uploads use `multipart/form-data`). Sign-in via the `devpath` cookie.
- Write requests need the header `X-DevPath: 1`.
- Errors are ProblemDetails `{status, title, detail}`; `detail` is a Vietnamese sentence to show the user.

| Status | When |
|---|---|
| 400 | bad data, or missing `X-DevPath` header |
| 401 | not signed in, or wrong password at login |
| 403 | lesson locked, administrator-only action, or registration closed |
| 404 | not found |
| 409 | username taken, or paper already submitted |
| 429 | over 20 logins/registrations per minute from one address, 10 wrong passwords in 15 minutes for one name, or AI quota used up (yours this hour, or the server's today) |
| 502, 503 | AI service error; AI key not configured |

Try with curl:

    curl -c jar -H 'X-DevPath: 1' -H 'Content-Type: application/json' \
      -d '{"username":"ten","password":"mat-khau","remember":true}' http://localhost:5080/api/auth/login
    curl -b jar http://localhost:5080/api/topics

## Programming, accounts and shared data

| Method | Path | Purpose |
|---|---|---|
| GET | /api/auth/me | `{user, hasUsers, canRegister, canEmail}`; `user` is null when signed out; `canEmail` is false when SMTP is not configured; `canRegister` is false when registration is closed |
| POST | /api/auth/register | `{username, displayName, password, email?}`; with an email a verification link is sent; registering signs you in; 403 when registration is closed (`Auth:AllowRegister`) |
| POST | /api/auth/login | `{username, password, remember}`; `username` is the username or a verified email |
| POST | /api/auth/logout | |
| POST | /api/auth/logout-others | signs out every other device; this one gets a new cookie |
| PUT | /api/auth/email | `{email, password}`; empty `email` removes it; a new email must be verified again |
| POST | /api/auth/email/resend | resend the verification link; 1 minute apart, at most 6 mails per 24 hours per address (429) |
| POST | /api/auth/email/verify | `{token}`; no sign-in needed; 409 if another account already verified this email |
| POST | /api/auth/password/forgot | `{account}`; no sign-in; always 204, never reveals whether the account exists |
| POST | /api/auth/password/reset | `{token, password}`; no sign-in; single-use link valid 1 hour; signs out every device |
| PUT | /api/auth/avatar | multipart `file`: PNG, JPEG or WebP, up to 1 MB and 1024 × 1024 |
| DELETE | /api/auth/avatar | remove the avatar |
| GET | /api/users/{id}/avatar?v= | avatar; 404 if none |
| PUT | /api/auth/profile | `{displayName, bio?}`; `bio` up to 160 characters, unchanged if omitted |
| PUT | /api/auth/password | `{current, next}`; signs out other sessions, this one keeps its "remember me" choice |
| DELETE | /api/auth/account | `{password}`; deletes the account and all its study data |
| GET | /api/leaderboard?period=&subject=&offset= | leaderboard by test points; `period`: week, month, all; `subject`: tech, english or empty. Returns `{endsAt, players, entries (top 50), me, previous (top 3 last period)}` |
| GET | /api/topics | topics and progress |
| GET | /api/topics/{topic} | path and the state of each step |
| GET | /api/topics/{topic}/days/{n} | one day's content (403 if locked) |
| PUT | /api/topics/{topic}/days/{n}/progress | `{theory?, practice?, note?, bookmarked?}` |
| GET | /api/topics/{topic}/quizzes/{id} | test paper: `day-3` (daily quiz, 404 if the lesson has none), `week-1`, `big-4`, `final`. Each question has a `body` (Markdown, may be empty) |
| POST | /api/topics/{topic}/quizzes/{id} | `{attemptNo, answers}`; returns score and explanations; 409 if already submitted (reload for a new paper) |
| GET | /api/topics/{topic}/review | questions to review (completed or tested weeks) with answers, wrong count, memory box and due date |
| POST | /api/topics/{topic}/review/{questionId} | `{correct, today}`: record one review; returns `{box, due}` |
| GET | /api/review/summary?today= | questions to review today (due, new) per topic |
| GET | /api/topics/{topic}/days/{n}/comments | latest 200 comments on the lesson (403 if locked) |
| POST | /api/topics/{topic}/days/{n}/comments | `{body}` (1–2000 characters) |
| DELETE | /api/comments/{id} | author or administrator |
| GET | /api/people?q= | find people by display name (accent-insensitive) or exact username, up to 30; empty `q` suggests people you do not follow. Never returns others' username or email |
| GET | /api/people/following, /followers, /blocked | my lists |
| GET | /api/people/{id} | `{id, displayName, bio, avatar, following, followsMe, blocked, canMessage, online, followers}` |
| PUT/DELETE | /api/people/{id}/follow | follow, unfollow; returns that person; 403 if either blocked the other |
| PUT/DELETE | /api/people/{id}/block | block (removes follows both ways), unblock |
| GET | /api/chats | conversations: other person, last message, unread count |
| GET | /api/chats/unread | `{unread}` |
| GET | /api/chats/{person}/messages?before=&after= | 50 messages, oldest first; `before`/`after` are message ids for older pages or catching up |
| POST | /api/chats/{person}/messages | `{body}` (1–2000 characters); 403 if blocked |
| PUT | /api/chats/{person}/read | `{upTo}`: read up to this message |
| POST | /api/chats/{person}/typing | typing notice, not stored |
| GET | /api/live | WebSocket, see "Real time" below |
| DELETE | /api/topics/{topic}/progress | delete the topic's progress, attempts and log (lessons stay) |
| GET | /api/search?q= | search all lessons, accent-insensitive; locked lessons have `locked: true` |
| GET | /api/stats?offset= | streak, freezes left, calendar, test scores, badges, study pace and expected finish per topic; `offset` = `Date.getTimezoneOffset()` |
| GET | /api/notes | lessons with notes or bookmarks |
| GET | /api/cards?today= | my flashcards (with due count) |
| GET | /api/cards/summary?today= | `{due, total}` |
| POST | /api/cards | `{topicId, day, front, back, today}` (front ≤ 500, back ≤ 2000 characters, at most 2000 cards) |
| POST | /api/cards/{id}/review | `{correct, today}`: spaced review of one card; returns `{box, due}` |
| DELETE | /api/cards/{id} | delete a card |
| GET | /api/highlights | all highlights with topic and lesson names |
| GET/POST | /api/topics/{topic}/days/{n}/highlights | read/add: `{quote, occurrence, color}`; colours `yellow, green, blue, pink`; `occurrence` is which appearance of the text in the lesson (from 0) |
| DELETE | /api/highlights/{id} | remove a highlight |
| GET | /api/topics/{topic}/mock | completed weeks available for a mock exam, with attempt history |
| POST | /api/topics/{topic}/mock/start | `{weeks, count}`: random paper (5–60 questions), returns `{seed, minutes, questions}`; only questions from completed weeks |
| POST | /api/topics/{topic}/mock/submit | `{seed, weeks, count, answers, seconds, today}`: rebuilds the paper from `seed`, grades, returns total and per-week scores; wrong answers go into review; resubmitting the same `seed` returns 409 |
| GET | /api/mistakes | every question ever wrong in any topic (currently wrong and often wrong first); answering correctly in review clears "currently wrong" (`stillWrong`) |
| GET | /api/ai/status | `{enabled, model}`; `enabled=false` without an Anthropic or Gemini key |
| POST | /api/ai/ask | `{topicId, day, selection, mode, question}`; `mode` = `simpler, example, explain, custom`; returns `{answer}` (Markdown) |
| POST | /api/ai/ask/stream | as above plus `history: [{question, answer}]` (up to 6 earlier turns on the same selection); streams NDJSON: many `{"text"}` lines, last `{"done":true}` or `{"error"}`. Errors before the first text still use HTTP status |
| GET | /api/interview | mock interview topics and maximum questions: `{tracks:[{id,title,description}], questions}` |
| POST | /api/interview/turn | `{track, level: junior\|middle\|senior, language: vi\|en, history:[{role:"ai"\|"user", text}]}` → `{reply, fixes, done}`. The browser keeps the history; the server stores nothing |
| POST | /api/interview/report | same body, needs at least 2 answers → score 1–10, feedback, suggested answers |
| POST | /api/ai/grade | `{topicId, day, answer}`: grade an essay against the model answer; returns `{score, verdict, good[], missing[], advice, review[]}`; `review` (`{severity, where, problem, fix}`) is filled when the answer contains code |
| POST | /api/ai/card | `{topicId, day, selection}`: draft a card; returns `{front, back}` (not saved) |
| GET | /api/backup | download study data as JSON (no lessons, comments or accounts) |
| POST | /api/backup | restore from that file (replaces the sections present in it); a bad file returns 400 and changes nothing |
| GET | /api/library | topics in the database |
| POST | /api/library/upload | form `files` (zip or .md/.sql), optional `topicId` |
| GET | /api/library/{topic}/download | download a topic (`.zip`, or `.md` if uploaded as one file); administrators only, since files contain test answers |
| DELETE | /api/library/{topic} | delete the topic's lessons (progress stays) |

Every API except `/api/auth/me`, `register`, `login`, `logout`, `email/verify`, `password/forgot`, `password/reset` needs sign-in (`devpath` cookie), otherwise 401. Study data (progress, notes, attempts, log, backup) belongs to the signed-in user. Upload, download and deletion of lessons are for administrators only (403 for others).

Every write (non-GET) needs `X-DevPath: 1` against CSRF (`RequireAppHeaderAttribute`, registered for all controllers).

The `activity` table records each theory/practice part the first time it is ticked (unticking and ticking again does not count) and each test submission; statistics and streaks come from it.

Locking rules are in `DevPath.Application/Learning/`, paper generation in `DevPath.Application/Quizzes/`.

Real time (`/api/live`): a send-only WebSocket, one JSON `{type, data}` per message: `message` `{message, name}`, `read` `{by, peer, upTo}`, `typing` `{id}`, `presence` `{id, online}`, `follow` `{id, name}`, and `ping` every 25 seconds (`Live:PingSeconds`). Writes still go through the normal API. A page whose `Origin` differs from `Host` is refused (403). Messages sent while you are away are not queued: after reconnecting, catch up with `messages?after=`. Messaging, following and typing share a limit of 120 per minute per user (429).

Spaced repetition (`DevPath.Application/Quizzes/Spaced.cs`): FSRS-5 with default parameters and two grades (correct = Good, wrong = Again), target retention 90%, interval 1–365 days; wrong is due immediately. `box` counts consecutive correct answers (max 6). "Today" is sent by the browser (user's clock); the server accepts at most one day's difference from UTC.

Claude assistant (`DevPath.Application/Ai/`): the server calls Anthropic `POST /v1/messages` with the key from the `Anthropic` settings (`ApiKey`, `Model`, `BaseUrl`, `PerHour`, `PerDay`); with no Anthropic key but a Gemini key it calls Gemini. Only for unlocked lessons; selection up to 2500 characters, question 500, essay 6000. Lesson text and your work are wrapped in separate tags and the model is told to treat them as data and not follow instructions inside. No key: 503; over 60 requests per hour per user, or 500 per day for the server: 429; Anthropic error: 502.

Mock exam (`DevPath.Application/Mock/`): the paper is built from `seed` (questions and answers shuffled with `Random(seed)`), so the server stores no paper; each `(user, topic, seed)` can be submitted once. Wrong answers are written to `review_cards` at box 0, due today, so they also appear in `/api/mistakes`.

Backup (`/api/backup`) contains `progress`, `attempts`, `activity`, `cards`, `highlights`, question review schedule (`reviewCards`), mock exams (`mockAttempts`) and the English part (`vocab`, `englishLog`, `englishTests`, `toeic`); when an old backup file lacks a section, restoring leaves that data unchanged.

## English (`/api/english`)

| Method | Path | Notes |
|---|---|---|
| GET | /api/english/summary?today=&offset= | word count, due words, streak, practice today, average reading score (`offset` = Date.getTimezoneOffset, minutes) |
| GET | /api/english/progress?today=&offset= | progress page: streak, days studied, daily calendar, 6 skill scores (average of last 10), word stats (new, learning, known, added per week), last 20 test scores, counts by type |
| POST | /api/english/log | record a browser-graded vocabulary quiz `{kind:"vocab-quiz",score}` |
| GET | /api/english/vocab?today= | my words |
| POST | /api/english/vocab | add a word `{word,pos,meaning,example,source,today}`; a duplicate returns 204 |
| POST | /api/english/vocab/{id}/review | `{correct,today}` schedule review (FSRS, like flashcards) |
| DELETE | /api/english/vocab/{id} | delete a word |
| GET | /api/english/decks, /decks/{id} | built-in word sets (`content/english/vocab.json`) |
| GET | /api/english/decks/search?q= | Up to 30 words from all built-in sets matching the word or meaning (2–60 characters), with `added` |
| POST | /api/english/decks/{id}/add | add a whole set, returns how many were new |
| GET | /api/english/passages, /passages/{id} | reading passages (`content/english/reading.json`) |
| POST | /api/english/passages/{id}/answers | grade comprehension questions `{answers:{id:index}}` |
| POST | /api/english/passages/{id}/read | record read-aloud score `{accuracy,seconds}` (computed by the browser) |
| GET | /api/english/grammar, /grammar/{id} | grammar topics (`grammar.json`); exercises come without answers |
| POST | /api/english/grammar/{id}/answers | `{answers:{id:"2" or "typed text"}}` → right/wrong per question, answers, explanations |
| GET | /api/english/dictation, /dictation/{id} | dictation and shadowing sets (`dictation.json`) |
| POST | /api/english/dictation/{id}/log | `{mode:"dictation"|"shadowing",score}` (graded in the browser) |
| POST | /api/english/test/start | new mock test: `{seed,minutes,parts:[{kind,title,passage,questions:[{id,text,options,audio}]}]}` |
| POST | /api/english/test/submit | `{seed,answers:{id:index},seconds}` → score per part, answers, explanations; same seed again returns 409 |
| GET | /api/english/test/history | last 30 tests |
| GET | /api/english/mistakes?today= | past English mistakes: `{due, total, items}` (up to 40 due, with answers and explanations) |
| POST | /api/english/mistakes/review | `{source, ref, correct, today}`: record a review, reschedule |
| GET | /api/english/writing, /writing/{id} | writing prompts (`writing.json`) with best score; one prompt includes hints and a sample |
| POST | /api/english/writing/{id}/check | `{text}` (15 words or more, up to 3000 characters) → AI grading: score, mistakes, rewrite |
| GET | /api/english/scenarios | conversation scenarios |
| POST | /api/english/define | Claude explains a word in context `{word,context}` |
| POST | /api/english/chat | one conversation turn `{scenario,history}`; returns `reply`, `vi`, `corrections`, `tip`. The browser keeps the history (up to 16 turns) |
| POST | /api/english/chat/report | session summary `{scenario,history}` (needs at least 2 learner turns) → fluency, grammar, vocabulary scores (1–10), feedback, words to learn |

The mock test is rebuilt from the seed by `EnglishTestBuilder` (8 vocabulary, 8 grammar, 1 passage, 4 listen-for-the-missing-word), so the server stores no paper; part scores are saved in `english_tests`. The listening part sends the original sentence (`audio`) for the browser to read.

Speech recognition and reading aloud use the browser's Web Speech API (`frontend/src/lib/voice.ts`), not the server. Needs Chrome, Edge or Safari; Firefox can only read and type. Capacitor's iOS WebView has no speech recognition, so use the PWA in Safari to practise speaking. Submitting grammar, reading, quick test and TOEIC also accepts an optional `today` to schedule mistake review; blank answers are not recorded.

`define`, `chat`, `chat/report`, `writing/{id}/check` and `/api/interview` share the Claude assistant's key and limits.

## TOEIC

| Method | Path | Description |
|---|---|---|
| GET | `/api/english/toeic` | Tests with best score (990 scale, estimated) |
| GET | `/api/english/toeic/{id}?mode=full\|listening\|reading\|part1..part7` | Paper for the mode, without answers; listening includes transcripts for the browser to read |
| POST | `/api/english/toeic/{id}/submit` | `{ mode, token, answers: {"question number": index}, seconds }`; resubmitting the same token returns the earlier result |
| GET | `/api/english/toeic/history` | Last 50 attempts |
| GET | `/api/english/toeic/attempts/{id}` | One attempt's result with answers and explanations |

Tests are in `content/english/toeic/*.json` (one 200-question test per file). The `toeic_attempts` table is in the backup.

## IELTS

| Method | Path | Description |
|---|---|---|
| GET | `/api/english/ielts` | Tests with attempt count and best Listening and Reading band |
| GET | `/api/english/ielts/{id}?mode=listening\|reading\|l1..l4\|r1..r3` | Paper for the mode, without answers; listening includes transcripts for the browser to read |
| GET | `/api/english/ielts/{id}/papers` | Writing tasks and Speaking prompts |
| POST | `/api/english/ielts/{id}/submit` | `{ mode, token, answers: {"question number": "text"}, seconds, today }`; resubmitting the same token returns the earlier result. Wrong Reading answers go into spaced review |
| POST | `/api/english/ielts/{id}/writing/{task}` | `{ text }` (at least 50 words); AI marks the four criteria (bands are indicative) |
| GET | `/api/english/ielts/history` | Last 50 attempts |
| GET | `/api/english/ielts/attempts/{id}` | One attempt with answers, explanations, transcripts and passages |

Tests are in `content/english/ielts/*.json` (original content: 40 Listening, 40 Reading, two Writing tasks, three Speaking parts). The `ielts_attempts` table is in the backup.
