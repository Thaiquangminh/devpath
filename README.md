# Miu: learn programming and English with Miu the cat

React (frontend), C# .NET 8 (backend), PostgreSQL 16 (lessons and progress). The mascot is Miu, an orange cat: it greets you on the home page, celebrates when you get things right, and gets sleepy when it is late and you have not studied. The name inside the source code is still DevPath. The app's interface and lessons are in Vietnamese.

Lessons are uploaded on the **Bài học** (Lessons) page as a .zip or single .md files and take effect immediately. The `content/` folder is only used for the first load, when the database has no lessons yet.

## Quick start with Docker (only Docker Desktop needed)

    docker compose --profile full up --build

Open http://localhost:8080

## Running for development

You need: .NET SDK 8 or later, Node 22.18 or later, Docker (for Postgres). Details, configuration and common problems: [docs/cai-dat.md](docs/cai-dat.md).

1. Database: `docker compose up -d db`
2. Backend: `cd backend/src/DevPath.Api`, then `dotnet run` (runs at http://localhost:5080)
3. Frontend (another terminal): `cd frontend`, `npm install`, `npm run dev`
4. Open http://localhost:5173
5. Tests: `cd backend` then `dotnet test`; `cd frontend` then `npm test`

### Using an installed PostgreSQL instead of Docker
Run in psql with an administrator account:

    CREATE USER devpath PASSWORD 'devpath';
    CREATE DATABASE devpath OWNER devpath;

Then change `Port=5433` to your port (usually 5432) in `backend/src/DevPath.Api/appsettings.json`. Tables are created automatically when the backend starts.

## Claude assistant (optional)
Questions, essay grading and automatic flashcards call the Anthropic API from the server; the key is never sent to the browser. Without a key these buttons say "chưa bật" (not enabled) and everything else still works.

- Gemini (free key at https://aistudio.google.com): paste the key into `backend/src/DevPath.Api/appsettings.Local.json` (not committed to git) or set `Gemini__ApiKey` (Docker: `GEMINI_API_KEY`). If both keys are set, Claude is used.
- Or create a key at https://console.anthropic.com and set the environment variable `Anthropic__ApiKey` (Docker: `ANTHROPIC_API_KEY=... docker compose --profile full up`).
- The default model is `claude-haiku-5-5` (fast, cheap); change it with `Anthropic__Model`. Each request is billed by the amount of text sent and received.
- Each user gets at most 60 requests per hour (`Anthropic__PerHour`) and the whole server at most 500 per day (`Anthropic__PerDay`), so cost stays under control. You can only ask about unlocked lessons.
- Lesson content and your answers are sent to Anthropic (or Google with a Gemini key) only when you press ask or grade.

## Two subjects: Programming and English

Tap **Miu | subject name** in the top left to switch. Each subject has its own menu, home page and daily goal.

English (level B1–B2):
- **Vocabulary**: more than 90 built-in word sets (50 TOEIC sets by topic, the rest conversational), your own words (Claude looks up the meaning in context), spaced repetition, search across all sets, "learn 10 new words", a word–meaning matching game, three quiz types (pick the meaning, listen and pick, listen and spell). One "word of the day".
- **Grammar**: 19 topics Vietnamese learners often get wrong (present perfect, future, conditionals, passive, relative clauses, reported speech, modals, V-ing/to V, articles…), short theory, playable examples, 8 exercises graded instantly with explanations.
- **Read aloud**: read a passage into the microphone; mispronounced words are underlined red, skipped words orange; tap a word to hear and save it; comprehension questions.
- **Dictation and shadowing**: listen to a sentence and type it exactly, or repeat it to have your pronunciation graded.
- **Talk with AI**: 6 scenarios (IT interview, daily standup, coffee shop, travel, debate, free talk), corrections under each sentence you say, translation, read aloud, hands-free mode; press **Tổng kết** (Summary) to get a score and words to learn.
- **Mock test**: 20 minutes, 23 questions, 4 parts (vocabulary, grammar, reading, listening), a new paper every time.
- **TOEIC practice**: 200-question timed tests like the real exam (or one part at a time), browser speech for listening, estimated score on the 990 scale, review of transcripts and explanations.
- **Writing**: 14 situations (email, message, paragraph); the AI points out mistakes, suggests more natural wording and rewrites; sample answers to compare with when no AI key is set.
- **IELTS practice** (Academic format, original tests): choose the TOEIC or IELTS track on the English home page; Listening and Reading with estimated bands, Writing marked by AI, Speaking practice with AI feedback; after a test you can redo the wrong questions before seeing answers, see accuracy per question type, and look up words from the passages; set an exam date to get a daily task and a calendar reminder, drill one question type across tests, mark guesses, and replay sentences you missed.
- **Past mistakes**: wrong answers in grammar, reading, quick tests, TOEIC and IELTS reading go into the spaced review schedule.
- **Progress**: score per skill, test score chart, words learned, study calendar.

Conversation, word lookup, summaries and writing feedback need an Anthropic or Gemini key; the rest works without one. Add word sets, reading passages, grammar topics and listening sets by editing the files in `content/english/` and restarting the server. Speech recognition uses the Web Speech API: Chrome, Edge, Safari.

While you practise, Miu peeks in from the edge of the screen to praise correct answers, encourage you after wrong ones and jump for joy at 3, 5 and 10 in a row. Studying several days in a row unlocks items for Miu (scarf 3 days, glasses 7, headphones 14, graduation cap 30, crown 60); pick them in **Cài đặt → Tủ đồ của Miu** (Settings → Miu's wardrobe).

Right/wrong sounds, Miu's cheering and each subject's daily goal are set in **Cài đặt** (Settings). The backup (Cài đặt → Sao lưu) includes vocabulary, practice scores and English mock tests.

## Mobile app
The web app already works well on phones (bottom navigation) and can be installed as a PWA. For a real iOS/Android app, see [docs/mobile-app.md](docs/mobile-app.md).

## Accounts
- Everyone has their own account (username and password); progress, notes and test results are separate per person.
- **Administrators** can add, edit, delete and download lesson files (which contain test answers) and can open every lesson regardless of order. The role is granted only by hand in the `users.is_admin` database column, see [docs/cai-dat.md](docs/cai-dat.md#granting-administrator-rights).
- The first person to register receives all progress recorded before the app had accounts.
- Sessions are kept in a cookie for 30 days. Changing the password signs out other devices. Login/registration is limited to 20 per minute; after 10 wrong passwords that username must wait 15 minutes.
- To close registration: set `Auth__AllowRegister=false`.
- When several people share one computer, each sees only their own drafts.

## Features
- **Study today**: one 10–15 minute session with everything due for review in both subjects (questions, cards, vocabulary, English sentences you got wrong).
- **Run SQL inside a lesson**: PostgreSQL runs in the browser with a small TPC-H dataset, nothing to install (about 6 MB on first load). It has fewer rows than the sf=1 set the lessons mention; exercises needing two concurrent sessions must still be done locally.
- **AI mock interview**: 6 topics, 3 levels, Vietnamese or English, typed or spoken; a score and suggested answers at the end.
- **Search** all lessons without typing diacritics (`Ctrl K` or `/`), also a command palette.
- **Statistics**: study streak (every 7 study days earns a freeze, at most 2, used automatically when a day is missed), 12-month calendar, daily goal, test scores, recent activity, 14 **badges**.
- **Leaderboard**: weekly, monthly and all time, from test scores in both subjects.
- **Profile**: avatar, email verification, sign in by email, forgotten password, sign out other devices.
- **Focus timer** (Pomodoro) in the sidebar: keeps running across pages and alerts when time is up.
- **Notes and bookmarks**: notes save automatically per lesson, are gathered on one page, can be filtered and exported to .md; a star marks lessons to revisit.
- **Practice**: redo questions you currently get wrong, ever got wrong, or all learned ones, with instant answers and no score.
- **Spaced repetition**: each item keeps its own FSRS memory state; correct answers push it further out (up to a year), wrong ones bring it straight back. The home page shows how many are due today.
- **Study aids** (select text in the theory to use them):
  - **Highlights** in 4 colours, per user, collected under Notes > Highlights.
  - **Ask Claude** about the selection: "explain more simply", "give another example" or your own question; the answer streams in and you can follow up (needs an API key, see above).
  - **Flashcards**: select text and press Create card (Claude drafts it or you write it). Reviewed on the Flashcards page with spaced repetition.
  - **Essay grading**: on the Practice tab, paste your work; Claude compares it with the model answer and lists what is missing.
  - **Mock exam**: a random paper from completed weeks, countdown timer, score per week to show weak spots, wrong answers go into review.
  - **My mistakes**: every question you ever got wrong in any topic (tests, review, mock) for focused practice.
- **Discussion** under each lesson: any user who has unlocked it can comment; the author or an administrator can delete.
- **Community and messages**: find study partners, follow, send private messages with live updates (typing, seen, online), block people.
- **Listen to lessons** with the browser's voice, adjustable speed; the app **remembers where you were reading**.
- **Study pace and expected finish date** per topic; **confetti** when you finish a lesson or pass a test, a **notification** for new badges.
- **Install** on a computer or phone (PWA) from Settings.
- **Taking tests**: question navigator, timer, attempt history, unfinished work survives a reload (including mock exams and TOEIC).
- **Reading**: table of contents, reading time, copy-code button, focus mode, font size, compact printing.
- **Light/dark theme** (follow the system or choose), good on phones.
- **Backup/restore** your study data as JSON (including review schedules and mock history); **restart a topic**.
- **Keyboard shortcuts**: press `?`.

## Study rules
- A day is complete when both **Lý thuyết** (Theory) and **Thực hành** (Practice) are ticked. Until then later lessons are locked (enforced by the server, not just hidden).
- Lessons with a **daily quiz** show it below the lesson, graded, pass at 70%, unlimited retries. It is not required to unlock the next lesson; wrong answers go into review.
- After 7 days comes the **weekly test**: 40 questions, pass at 70%.
- Every 4 weeks there is a **big test**: 100 mixed questions, pass at 70%, plus self-graded practical work with model answers.
- After week 26 there is the **final test**: 120 questions.
- **Test out**: if you already know the material, take the current week's test; 80% or more marks the whole week complete.

## Documentation

| File | Contents |
|---|---|
| [docs/cai-dat.md](docs/cai-dat.md) | setup, configuration, deployment, tests, common problems |
| [docs/cau-truc.md](docs/cau-truc.md) | folders, lesson locking and test generation, tables, adding features |
| [docs/api.md](docs/api.md) | every endpoint |
| [docs/noi-dung.md](docs/noi-dung.md) | lesson file format for upload |
| [docs/review.md](docs/review.md) | known limitations and untested areas |
| [docs/mobile-app.md](docs/mobile-app.md) | iOS and Android app |
| [CLAUDE.md](CLAUDE.md) | code map for AI: which file to open for which change |

The app serves plain HTTP. To let others use it over a network, put it behind an HTTPS reverse proxy and set `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true` (see [docs/cai-dat.md](docs/cai-dat.md)), otherwise passwords travel in readable form.

Start over: `docker compose down -v` (deletes all progress and uploaded lessons).
