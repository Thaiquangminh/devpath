# Structure and how it works

The "to change X, open which file" table is in [CLAUDE.md](../CLAUDE.md). This file explains how the parts fit together.

## Folders

    backend/                      Clean Architecture, one solution DevPath.sln
      src/DevPath.Domain/         data types of the problem, no dependencies
      src/DevPath.Application/    business logic, one folder per area (with Request/ and Response/)
        Abstractions/             interfaces the logic needs: Persistence (repositories), Content, Ai
        Common/Exceptions/        business errors
      src/DevPath.Infrastructure/ everything touching the outside, implements those interfaces
        Persistence/              table creation, SQL repositories (Npgsql, no EF)
        Content/                  lessons and English content held in memory
        Ai/                       calls to Claude and Gemini
      src/DevPath.Api/            Program.cs, controllers, cookies, security headers, error → HTTP status; also serves the web build
      tests/DevPath.UnitTests/    rules and scoring, in-memory data
      tests/DevPath.IntegrationTests/  real API calls with a temporary PostgreSQL; RegressionTests = previously fixed bugs
      tests/Shared/               sample data shared by both test projects
    frontend/src/                 organised by feature
      app/                        shell, menu, routes
      features/tech/<feature>/    pages and parts specific to Programming
      features/english/<feature>/     the English subject
      features/shared/<feature>/      used by both: login, search, settings, study today, focus timer
      api/                        types and server calls, one file per area
      components/                 shared UI (ui, miu, effects, charts…)
      hooks/, lib/, utils/        shared hooks; browser infrastructure; pure functions
      styles/                     CSS (colours in tokens.css)
    frontend/tests/               tests run with node --test
    content/<topic>/              source programming lessons (format: noi-dung.md)
    content/english/              vocabulary, reading, grammar, dictation, TOEIC and IELTS tests

## Dependency rules

Backend: arrows mean "uses".

    Api ──→ Application ──→ Domain
     └────→ Infrastructure ──→ Application

- `Application` knows nothing about SQL, HTTP or any AI provider: it declares interfaces in `Abstractions/` and `Infrastructure` implements them. The compiler enforces this, since a project that is not referenced cannot be called.
- `Api` touches `Infrastructure` only at startup: registration and data loading in `Program.cs`, the cookie signing keys in `AuthenticationExtensions.cs`. Controllers never use it.

Frontend: `app → features → (api, components, hooks, lib, utils)`, never the other way.

- A feature may use another feature only through its `index.ts`. Pages are not exported from `index.ts`, so each page stays a separately loaded file; routes and lazy parts `import()` the file directly.
- `frontend/tests/architecture.test.ts` checks these rules.

## Path of a request

    React page → lib/http.ts (adds X-DevPath, cache) → Controller → Service → Repository → PostgreSQL
                                                                           └→ Catalog (memory)

- Sign-in uses the `devpath` cookie. Every request re-checks the account and `session_stamp`, so changing the password invalidates old sessions. 10 wrong passwords in 15 minutes temporarily lock that username (`LoginThrottle`, counted in memory).
- `lib/http.ts` remembers GET results. Any write or account change clears everything, including requests still in flight.
- Services throw `BaseException` (BadRequest, Locked, Conflict…); `BaseExceptionHandler` turns it into an HTTP status.

## Lesson locking

`LearningPath.Build` recomputes state from `progress` and `quiz_attempts` on every call; **lock state is not stored**. The path is a straight line:

    day-1 … day-7 → week-1 → day-8 … → week-4 → big-4 → … → final

- A lesson is complete when theory and practice are both ticked; a lesson without an exercise needs only theory.
- Passing the weekly test marks every lesson of that week complete.
- The first incomplete step is `open`; every incomplete step after it is `locked`.
- Passing score is 70%. Testing out (the weekly test of a week in progress) needs 80%.

## Test papers are not stored

A paper is rebuilt from a seed: `(topic, test id, attempt)` for normal tests, `seed` for mock exams. On submission the server rebuilds it, grades it and saves the score, chosen answers and the **list of wrong questions** (`quiz_attempts.wrong`). Consequences:
- Changing the shuffling in `QuizBuilder`, `MockBuilder` or `EnglishTestBuilder` breaks papers in progress. A test pins `QuizBuilder`.
- A question id is derived from its content (`w1-q19d3bd54`), not its position. Adding, removing or reordering questions in `quiz.md` does not disturb history; editing the text of a question or answer makes it a new question.
- Old data used position ids (`w1-3`), converted to new ids at startup, after upload and after restoring a backup (`QuestionIdUpgrade`).

## Spaced repetition

Shared by questions, flashcards, vocabulary and English mistakes (`Spaced.Next`, FSRS-5): each item stores `memory` = stability, difficulty and last review date; correct answers schedule the next review when recall is expected to drop to 90%, wrong ones are due today. Items without `memory` (older data, or just failed in a test) are seeded from `box`. `review_cards.last_correct` keeps the last review result, so a question answered correctly leaves the "currently wrong" list.

English mistakes are stored in `english_mistakes` as `(source, ref)`, not as question text: at review time `MistakeResolver` rebuilds the question from current content, and questions removed from the content are not shown. The "study today" page (`features/shared/daily-review/plan.ts`) only merges existing due lists and has no table of its own.

## Messages and following in real time

    page → POST /api/chats/… → ChatService → save to PostgreSQL → LiveHub (memory) → LiveSocket → WebSocket → lib/live.ts → onLive(…)

- The database is the source of truth; WebSocket only notifies early. When the connection drops `lib/live.ts` reconnects and emits `open`; the open page listens and fetches what it missed.
- If a browser reads too slowly (200 messages queued) the server closes the connection so it reconnects and catches up.
- The cookie is checked only when the connection opens, so `LiveSocket` re-checks `session_stamp` every 25 seconds: changing the password or deleting the account cuts old connections.
- "Online" means at least one open connection. People who blocked each other do not see each other online.
- `LiveHub` is in memory, so only one server works; for several, relay through PostgreSQL `LISTEN/NOTIFY`.

## SQL sandbox

`features/tech/sql-lab/`: `SqlBox` (UI) → `client.ts` (one database shared by open boxes, shut down when all close or a query runs over 30 seconds) → `worker.ts` → `engine.ts` (PGlite, PostgreSQL compiled to WebAssembly). Data is created by SQL in `sampleData.ts` and is always the same. Needs `'wasm-unsafe-eval'` in CSP and the `.data` file type in `SpaExtensions`.

## Data kept in the browser

| localStorage key | Contents | Per account |
|---|---|---|
| `devpath:prefs`, `devpath:timer` | display options, timer | no, per device |
| `devpath:u<id>:quiz:…`, `mock:…`, `en-test`, `toeic:…`, `ielts:…`, `ielts-writing:…`, `essay:…`, `writing:…`, `sql:…`, `interview`, `today`, `scroll:…` | work in progress, last interview, session size, reading position | yes (`lib/own.ts`) |
| `devpath:badges:<id>` | badges already announced | yes |

Drafts stay on that device and are not in the backup. The mock exam clock runs on real time: close the page and return and time has passed; if it ran out, the paper submits itself on reopening.

## Tables

Created in `DevPath.Infrastructure/Persistence/DatabaseInitializer.cs`. No migrations: add tables or columns with `IF NOT EXISTS` statements.

| Table | Contents | In backup |
|---|---|---|
| `users`, `data_protection_keys` | accounts; cookie signing keys | no |
| `email_tokens`, `user_avatars` | verification and reset links (hashes only); avatars | no |
| `test_points` | leaderboard points, written only when the server grades | no, so points cannot be added through a backup file |
| `content_files` | programming lesson files | no (administrators download on the Bài học page) |
| `progress` | ticks, notes, bookmarks per day | yes |
| `quiz_attempts` | attempts, chosen answers, wrong questions | yes |
| `activity` | programming study log: streaks, statistics | yes |
| `review_cards`, `mock_attempts` | question review schedule; mock history | yes |
| `cards`, `highlights` | flashcards; highlights | yes |
| `comments` | lesson discussion | no |
| `follows`, `blocks`, `messages` | follows, blocks, private messages | no |
| `vocab_words`, `english_mistakes`, `english_log`, `english_tests`, `toeic_attempts`, `ielts_attempts` | English section | yes |

## Adding a feature

1. Table in `DatabaseInitializer` → types in `Domain` → repository interface in `Application/Abstractions/Persistence`, implementation in `Infrastructure/Persistence/Repositories` → service in `Application` → controller in `Api` → registration in that project's `DependencyInjection.cs`.
2. A table with `user_id`: delete it in `UserRepository.DeleteAsync`, in `ResetTopicAsync` if it belongs to a topic, and add it to the backup.
3. If it touches lessons, block locked ones with `LessonAccess.RequireOpenAsync`.
4. Calls in `src/api/`, page in `features/<subject>/<feature>/`, route in `app/routes.tsx`, menu in `app/subjects.ts`.
5. Add a test in `DevPath.UnitTests` or `DevPath.IntegrationTests` and the endpoint line in [api.md](api.md).
6. Browser drafts: use `readOwn`/`writeOwn`/`removeOwn` from `lib/own.ts`; do not call `localStorage` directly.
