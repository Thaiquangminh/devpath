# Miu: map for AI writing code

Read this file first; do not scan the whole repo. Each entry points to the file to open. Answer the user in **Vietnamese**. Only `git commit`/`git push` when the user asks. Commits, PRs and code reviews are written in **English** (see below).

## Language when using AI
- **English**: commit messages (title and body), branch names, PR titles and descriptions, code review comments and summaries (including automated CI review), project documentation (`CLAUDE.md`, `README.md`, `AGENTS.md`, `docs/`).
- **Vietnamese**: chat replies to the user, text shown in the app, lesson content (`content/`).

## What it is
A learning app with a cat mascot, **Miu**, and two subjects:
- **Programming**: Markdown lessons in PostgreSQL (uploaded on the "Bài học" page), finish a lesson to unlock the next, weekly/big/final tests, spaced repetition, flashcards, highlights, mock exams, Claude assistant.
- **English** (B1–B2): vocabulary with review schedule, grammar, read-aloud with pronunciation scoring, dictation and shadowing, AI conversation (with summary), 20-minute mock test, progress page.

Stack: React 19 + Vite + TS (`frontend/`), ASP.NET Core 8 + plain Npgsql, no EF (`backend/`), PostgreSQL 16. The backend also serves the frontend build (`wwwroot`), so one address serves web and API. The name in code is still `DevPath` (namespaces, header `X-DevPath`, localStorage keys `devpath:*`); only the displayed name is Miu. Do not rename those internal names: logins, settings and old backups would be lost.

## Run and check
- DB: `docker compose up -d db` (port 5433). Backend: `cd backend/src/DevPath.Api && dotnet run` (http://localhost:5080). Frontend: `cd frontend && npm i && npm run dev` (http://localhost:5173, proxies `/api`).
- Check frontend: `cd frontend && npx tsc --noEmit && npx vite build` (`noUnusedLocals` is on). Backend: `cd backend && dotnet build` (0 errors, 0 warnings).
- Tests: `cd backend && dotnet test` (xUnit; `tests/DevPath.UnitTests` needs nothing, `tests/DevPath.IntegrationTests` starts a temporary Postgres with Docker and does not touch the dev DB). Fast part only: `dotnet test tests/DevPath.UnitTests`. Frontend: `cd frontend && npm test` (`node --test`, only `*.ts` files without JSX; value imports between those files must be relative paths with `.ts`, `import type` may use `@/`). When changing lesson locking, tests or scoring, run and extend the tests.
- Known limits: `docs/review.md`. A bug found but not fixed: add an entry there and a test marked `[KnownBug("code")]` (skipped unless `DEVPATH_KNOWN_BUGS=1`). Once fixed: make it `[Fact]`/`[DbFact]` and delete the entry. Tests for old bugs are in `tests/DevPath.IntegrationTests/RegressionTests.cs`.
- Manual curl testing: header `X-DevPath: 1` for writes, plus the login cookie.
- DB tables are created automatically and idempotently in `DevPath.Infrastructure/Persistence/DatabaseInitializer.cs` (`CREATE TABLE IF NOT EXISTS`). To add a table/column edit this file; there are no migrations.

## Backend: `backend/src/` (Clean Architecture)
| Project | Contains | May reference |
|---|---|---|
| `DevPath.Domain` | data types (`Auth`, `Catalog`, `Learning`, `Study`, `Social`, `English`) | nothing |
| `DevPath.Application` | business logic `<Area>/` (`I<X>Service` + `<X>Service` + `Request/` + `Response/`), interfaces in `Abstractions/{Persistence,Content,Ai}` | Domain |
| `DevPath.Infrastructure` | `Persistence/Repositories/` (SQL), `Content/` (lessons, English, in memory), `Ai/` (calls Claude, Gemini) | Application |
| `DevPath.Api` | `Controllers/` (thin, only call services), `Program.cs`, cookies, filters, errors → HTTP | Application, Infrastructure (startup only) |

Flow: Controller → Service → interface in `Abstractions` ← Repository. `Application` must not use Npgsql, HTTP or ASP.NET MVC. In the table below, paths without a project are under `DevPath.Application/`; `Api/…` and `Infrastructure/…` are those projects.

| Task | Open |
|---|---|
| DI registration of services/repos | `DependencyInjection.cs` (`AddApplication`), `Infrastructure/DependencyInjection.cs` (`AddInfrastructure`) |
| Configuration, filters, middleware order | `Api/Program.cs` |
| Email verification, password reset, avatar | `Auth/AuthService.cs`, `Auth/ImageCheck.cs`, `Email/AccountEmails.cs` (mail text), `Infrastructure/Email/SmtpOutbox.cs` (background sending), `AccountRepository.cs` (tables `email_tokens`, `user_avatars`) |
| Login cookie, rate limit | `Api/Extensions/AuthenticationExtensions.cs` |
| Business errors → HTTP | `Common/Exceptions/BaseException.cs`, mapped in `Api/ExceptionHandling/BaseExceptionHandler.cs` (BadRequest 400, Unauthorized 401, Forbidden 403, NotFound 404, Conflict 409, Locked, TooManyRequests 429, Upstream 502, Unavailable 503) |
| Writes require header `X-DevPath: 1` (CSRF) | `Api/Filters/RequireAppHeaderAttribute.cs` |
| Security headers (CSP, HSTS…) | `Api/Extensions/SecurityHeadersExtensions.cs` |
| Cleaning user text (`\0`, broken emoji) | `Api/Serialization/CleanStringConverter.cs` |
| Temporary lock on wrong password, registration off | `Auth/LoginThrottle.cs`, `AuthOptions.cs` (section `Auth`) |
| Current user (`user.Id`, `IsAdmin`) | `Auth/ICurrentUser.cs`. Admins can open every lesson; column `users.is_admin` is edited by hand in the DB only, **never write code that sets it** |
| Lesson locking rules, step states | `Learning/LearningStateService.cs`, `LearningPath.cs` |
| Blocking locked lessons (use for new features) | `Learning/LessonAccess.cs` (`RequireOpenAsync`) |
| Test generation (deterministic by seed, not stored) | `Quizzes/QuizBuilder.cs` |
| Daily quiz (id `day-N`, `<!-- quiz -->` part of `day-NNN.md`) | `Library/ContentLoader.cs` (`AddQuestions`, day questions also go into `Week.Quiz`), `QuizBuilder.Pool`, `DayService` (returns only count and score, not `Day.Quiz`, which has answers); web: `DayPage.tsx`, `QuizPage.tsx`, question rendering in `components/Question.tsx` |
| Review: FSRS schedule (`memory` column), `box` streak, "currently wrong" | `Quizzes/Spaced.cs`, `QuizService` (`ReviewPool`, `StillWrong`) |
| Question id (content hash), old → new ids | `Library/ContentLoader.cs`, `Quizzes/QuestionIdUpgrade.cs` |
| Programming mock exam, wrong answers | `Mock/`, `QuizService.GetMistakesAsync`, route `GET /api/mistakes` in `Api/Controllers/MeController.cs` |
| AI mock interview (nothing stored server-side) | `Interview/InterviewService.cs`, `Api/Controllers/InterviewController.cs` |
| Streaming AI replies | `AiCaller.StreamAsync`, `Api/Extensions/NdjsonExtensions.cs`, `Infrastructure/Ai/ServerSentEvents.cs`; web: `sendStream` in `lib/http.ts` |
| Flashcards, highlights | `Study/`, `Api/Controllers/StudyController.cs` |
| Claude assistant for programming (ask, grade, draft cards) | `Ai/`, section `Anthropic` in `appsettings.json`. Network calls: `Infrastructure/Ai/` (`IAiClient`). AI calls with quota: `AiCaller.cs`, `AiLimiter.cs`; reading AI JSON, escaping sent text: `AiText.cs` |
| Reading/writing lesson content (md) | `Library/ContentLoader.cs`, `Library/UploadReader.cs` |
| Backup/restore (incl. review, mock, English), reset topic progress | `Backup/`, `Infrastructure/Persistence/Repositories/UserDataRepository.cs` |
| Statistics, badges | `Stats/StatsService.cs` |
| Leaderboard: point rules, recording on grading | `Leaderboard/PointRules.cs` (if changed, also update the rules table in `features/shared/leaderboard/Leaderboard.tsx`), `ScoreBook.cs`, `LeaderboardService.cs` (table `test_points`, excluded from backup). New test types: call `ScoreBook` after saving the attempt |
| Search | `Search/` |
| Follow, block, messaging | `Social/PeopleService.cs`, `ChatService.cs`, `Infrastructure/Persistence/Repositories/{SocialRepository,MessageRepository}.cs` (tables `follows`, `blocks`, `messages`) |
| Push to browser (WebSocket `/api/live`) | `Social/LiveHub.cs` (`hub.Send(userId, new LiveEvent(...))`), `Api/Live/LiveSocket.cs`; web: `onLive` in `lib/live.ts` |

### English: `DevPath.Application/English/`, controllers in `Api/Controllers/English/`
| Task | File |
|---|---|
| Learner vocabulary, built-in sets | `Vocabulary/VocabService.cs`, `Infrastructure/Persistence/Repositories/VocabRepository.cs` (table `vocab_words`) |
| Reading, read-aloud, comprehension | `Reading/ReadingService.cs` |
| Grammar (server grades, answers not sent in advance) | `Grammar/GrammarService.cs` (`Check`: choice compares index, gap compares after `EnglishText.Normalize`) |
| Dictation, shadowing (browser grades, server records) | `Listening/ListeningService.cs` |
| English mock test (seeded, each submitted once) | `Test/EnglishTestBuilder.cs`, `Test/EnglishTestService.cs`, `Infrastructure/Persistence/Repositories/EnglishTestRepository.cs` (table `english_tests`) |
| Wrong answers into review (ids only, rebuilt from content) | `Mistakes/EnglishMistakeService.cs`, `MistakeResolver.cs`, `Infrastructure/Persistence/Repositories/EnglishMistakeRepository.cs` (table `english_mistakes`) |
| Writing practice | `Writing/WritingService.cs`, prompts in `content/english/writing.json` |
| Home summary, progress page, log | `Progress/ProgressService.cs`, `Infrastructure/Persistence/Repositories/EnglishLogRepository.cs` (table `english_log`, types in `DevPath.Domain/English/English.cs` → `LogKind`) |
| Assistant: word lookup, conversation, session summary | `Ai/EnglishAiService.cs` (scenarios in array `Scenarios`) |
| Loading `content/english/*.json` | `Infrastructure/Content/EnglishCatalog.cs` |
| Matching typed text, best score | `EnglishText.cs` |

Conventions:
- SQL uses `NpgsqlDataSource.CreateCommand("... $1 ...")` (positional parameters), `NpgsqlBatch` for several. Always filter by `user_id`.
- Every API requires sign-in except `[AllowAnonymous]` ones (in `AuthController`).
- "Today" is sent by the browser (`today`); the server allows at most 1 day difference via `DevPath.Application/Study/ClientDate.cs`. User-local days are computed from `offset` (Date.getTimezoneOffset).
- New feature: model (`Domain`) → repo interface (`Application/Abstractions/Persistence`) + implementation (`Infrastructure/Persistence/Repositories`) → service + request/response (`Application`) → controller (`Api`) → register in each project's `DependencyInjection.cs` → table in `DatabaseInitializer.cs` → delete in `UserRepository.DeleteAsync` (and `UserDataRepository.ResetTopicAsync` if per topic) → add to backup if needed (`BackupData`, optional field, keep `Version = 1`) → document in `docs/api.md`.
- User-facing strings (error messages) are in Vietnamese.

## Frontend: `frontend/src/` (organised by feature)
```
main.tsx            entry: fonts, CSS, service worker, render
app/                shell: App.tsx (shortcuts, layout), routes.tsx (all routes, lazy), subjects.ts (subjects: menu, tabs, home),
                    layout/ (Sidebar, BottomNav, MoreSheet, ModeMenu = "Miu | subject" switcher, ToTop)
features/tech/      home, lessons (Roadmap, DayPage, components/, highlighting), quizzes (QuizPage, Review, Mistakes, Mock), flashcards, interview, notes, stats, journey (senior skill radar; new courses must be listed in `utils/skills.ts`), library, sql-lab
features/english/   home, vocabulary, grammar, reading, dictation, speaking (Talk), writing, quick-test, toeic, progress
features/shared/    both subjects: auth (login, email links), profile (profile, avatar crop), leaderboard, search, settings, focus-timer, daily-review (Today, TodayCard, items, plan = session split, Drill = Q&A frame, EnglishMistakes)
api/                types + server calls, one file per area (`lessonsApi`, `cardsApi`…), English in api/english/, cached URLs in urls.ts
components/         shared UI: ui/ (Avatar, PasswordField, Page, Loading, Failed, Empty, Result, Bar, Tile, Icon…), miu/ (Miu, Hello, MiuCheer, gear), effects/ (toast, confetti),
                    charts/ (charts, Heatmap), markdown.tsx, Highlight.tsx, Speak.tsx
hooks/              useLoad, useTitle, useKeys
lib/                browser infrastructure: http.ts (fetch, cache, CSRF header), own.ts (per-account drafts), prefs.ts, session.ts (current user),
                    voice.ts (speech out/in, alignReading), speech.ts (reading programming lessons), sound.ts, feedback.ts
utils/              pure functions: clock, date, text, random, englishText, file, node (step name and path)
styles/             index.css imports in order: tokens → base → components → miu → layout → pages → study → english
```

Dependency rules (tested in `frontend/tests/architecture.test.ts`): `app → features → (api, components, hooks, lib, utils)`, never backwards. A feature uses another feature only through its `index.ts`; `index.ts` does not export pages, so pages stay lazy. Import with `@/` (= `src/`), `./` within a folder.

| Task | File |
|---|---|
| Add a page | file in `features/<subject>/<feature>/`, declare in `app/routes.tsx`, add to menu/tabs in `app/subjects.ts` |
| Add a subject | entry in `app/subjects.ts`, new value for `Prefs['mode']` (`lib/prefs.ts`), route in `app/routes.tsx`, `subjectOfPath` |
| Call an API | add to the right file in `api/`, use `get` (cached), `send` (uncached), `write` (clears cache), `json()` from `lib/http.ts` |
| Browser drafts | `lib/own.ts` (`readOwn`, `writeOwn`, `removeOwn`); never call `localStorage` directly, accounts would mix |
| SQL sandbox (PGlite in worker) | `features/tech/sql-lab/`: SqlBox → client → worker → engine, sample data `sampleData.ts`, statement splitting `sqlText.ts` |
| Result screen with Miu and confetti | `Result` + `toneOf(score, total)` in `components/ui/Result.tsx` |
| Empty or error state with Miu | `Empty` (page load error: `Failed`) |
| Miu's mood and animation | `components/miu/Miu.tsx` (mood: idle, happy, cheer, sleep, think, sad, talk, wave) + `styles/miu.css` |
| After each answer | call `answered(right/wrong)` in `lib/feedback.ts`: plays sound and makes Miu cheer (`components/miu/MiuCheer.tsx`, counts streaks) |
| Individual sounds | `lib/sound.ts` (`sfx.right/wrong/done/combo`; off in Settings) |
| Miu accessories (unlocked by streak) | `components/miu/gear.ts` (`gears` list, `useMiuUnlock` called in `Hello`), drawings in `components/miu/Miu.tsx`, wardrobe in `features/shared/settings/Settings.tsx` |
| Icons | object `paths` in `components/ui/Icon.tsx` |

CSS: colours only from variables in `styles/tokens.css`. `--accent` for borders, emphasis text, chart lines; `--accent-fill` for button backgrounds with white text; status colours have `-text` variants (`--ok-text`, `--bad-text`, `--sun-text`) for small text. "Raised block" style: 2px border + solid bottom shadow (`box-shadow:0 3px 0 …`), pressing sinks with `translateY`. Font Nunito (`--font`). Dark mode = `[data-theme=dark]` changes variables only. Breakpoints: ≥1024px sidebar; below that bottom tab bar; ≤600px one column.

Conventions:
- Vietnamese for all displayed text. No extra UI/state libraries; plain React + `useLoad`.
- Writes go through `lib/http.ts` to get the `X-DevPath` header; do not `fetch` directly.
- New page: wrap the body in `<Page>`; errors use `<Failed>`, loading `<Loading>`, empty `<Empty>`, completion `<Result>`.
- Phones: touch targets ≥44px, `font-size:16px` for inputs, respect `env(safe-area-inset-*)`, popups as bottom sheets.
- Animation only with transform/opacity; always honour `prefers-reduced-motion` (handled globally in `styles/base.css`).
- CSS classes starting with `miu-` are reserved for the Miu drawing: its SVG carries `miu-<mood>` classes (miu-cheer, miu-talk…), so do not reuse those names.

## Content
- Programming lessons (`content/<topic>/`): format in `docs/noi-dung.md`. Each topic has `topic.md`, `week-NN/week.md`, `day-NNN.md` (`<!-- theory -->`, `<!-- exercise -->`, `<!-- answer -->`, `<!-- quiz -->`), `quiz.md`, `big-exam.md`, `final-exam.md`. Loaded only when the DB has no lessons; afterwards managed by upload.
- English (`content/english/`): `vocab.json` (word sets), `reading.json` (passages + questions), `grammar.json` (topics: rules + `choice`/`gap` exercises), `dictation.json` (sentence sets), `writing.json` (writing prompts). Edit and restart the server.

## Mobile app
Capacitor wraps the deployed site: `frontend/capacitor.config.js` (variable `MIU_URL`, old name `DEVPATH_URL` still accepted; appId `com.miuhoc.app`), guide `docs/mobile-app.md`. Icons and splash in `frontend/resources/` and `frontend/public/`. No `ios/` `android/` folders yet (create with `npx cap add`).

## Other documents
`README.md` (overview, features, study rules), `docs/cai-dat.md` (install, configure, deploy, test), `docs/cau-truc.md` (how parts work, DB tables), `docs/api.md` (endpoints, update when adding APIs), `docs/review.md` (known limits). Open only what the current task needs.

## Traps
- The SQL sandbox needs `'wasm-unsafe-eval'` in CSP and the `.data` type in `Api/Extensions/SpaExtensions.cs`; removing either breaks only the production build.
- Question ids in `reading/grammar/toeic` are keys of `english_mistakes`: changing an id removes the learner's pending reviews.
- The AI sandbox cannot `git push`; the user pushes.
- `ContentDir` in `appsettings.json` points to `../../../content` (relative to `backend/src/DevPath.Api`).
- Highlights store `(quote, occurrence)`, not positions; when changing lesson rendering keep whitespace collapsing in `features/tech/lessons/highlight.ts` (`mapChunks`, `collapse`) consistent with saving.
- `QuizBuilder`, `MockBuilder` and `EnglishTestBuilder` must stay deterministic by seed (only `new Random(seed)`, never `Random.Shared` inside), or grading breaks.
- `/api/live` compares `Origin` with `Host`: proxies (including Vite) must keep `Host` and pass WebSocket, otherwise chat only updates on reload.
- Question ids are hashes of question and answer text: do not change the hash formula, or links to test history and review are lost.
- Scripts, images or fonts from elsewhere are blocked by CSP in the production build (not in the Vite dev server): test with the build.
- Functions that await the network or speech before turning on the mic or playing audio: after each `await` check the page is still open (see `turn` in `Talk.tsx`).
- Speech recognition (Web Speech API) is missing in Firefox and Capacitor's iOS WebView; always offer typing.

## IELTS
- Backend: `DevPath.Application/English/Ielts/` (IeltsService, IeltsBand estimated conversion, AI writing marking), `Infrastructure/Persistence/Repositories/IeltsRepository.cs`, table `ielts_attempts`.
- Frontend: `features/english/ielts/` (home, exam, review, writing, speaking; draft `ielts:<id>:<mode>`). Track choice TOEIC/IELTS: `enTrack` in `lib/prefs.ts`.
- Tests: `content/english/ielts/test-NN.json`. An option question accepts exactly one option string; a gap question lists accepted spellings. `RealContentTests` checks counts and that gap answers occur in the text. Wrong Reading answers are keyed `test:passage:number` in `english_mistakes`.

## TOEIC
- Backend: `DevPath.Application/English/Toeic/` (ToeicService, ToeicScore estimated conversion), `Infrastructure/Persistence/Repositories/ToeicRepository.cs`, table `toeic_attempts` (token against double submission).
- Frontend: `features/english/toeic/` (ToeicHome, ToeicExam: continuous listening + reading countdown + autosaved draft `toeic:<id>:<mode>` via `lib/own.ts`, ToeicReview). Multiple voices: `speakLines` in `lib/voice.ts`.
- Tests: `content/english/toeic/test-NN.json`, built from a Python DSL (Parts 1–7, correct answer written first, builder shuffles positions).
- Vocabulary: `vocab.json` has a `group` field (50 TOEIC sets + conversational sets).
