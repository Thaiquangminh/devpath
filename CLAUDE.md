# Miu: bản đồ cho AI viết code

Đọc file này trước, đừng quét cả repo. Mỗi mục chỉ ra file cần mở. Trả lời người dùng bằng **tiếng Việt**. Chỉ `git commit`/`git push` khi người dùng bảo. Commit, PR và review code viết bằng **tiếng Anh** (xem mục dưới).

## Ngôn ngữ khi dùng AI
- **Tiếng Anh**: commit message (tiêu đề và nội dung), tên nhánh, tiêu đề và mô tả PR, comment và tóm tắt khi review code (kể cả review tự động trong CI).
- **Tiếng Việt**: trả lời người dùng trong chat, chữ hiển thị trong app, nội dung bài học và tài liệu.

## Là gì
App học có linh vật là chú mèo **Miu**, hai môn:
- **Lập trình**: bài học Markdown trong PostgreSQL (upload ở trang "Bài học"), học xong bài trước mới mở bài sau, test tuần/lớn/cuối khóa, ôn tập ngắt quãng, thẻ ghi nhớ, highlight, thi thử, trợ lý Claude.
- **Tiếng Anh** (B1–B2): từ vựng có lịch ôn, ngữ pháp, đọc to có chấm phát âm, nghe chép và nói theo, nói chuyện với AI (có tổng kết), thi thử 20 phút, trang tiến bộ.

Stack: React 19 + Vite + TS (`frontend/`), ASP.NET Core 8 + Npgsql thuần, không EF (`backend/`), PostgreSQL 16. Backend phục vụ luôn bản build của frontend (`wwwroot`), nên chỉ một địa chỉ cho web và API. Tên trong code vẫn là `DevPath` (namespace, header `X-DevPath`, khóa localStorage `devpath:*`); chỉ tên hiển thị là Miu. Đừng đổi các tên nội bộ đó: sẽ mất đăng nhập, cài đặt và sao lưu cũ.

## Chạy và kiểm tra
- DB: `docker compose up -d db` (cổng 5433). Backend: `cd backend/src/DevPath.Api && dotnet run` (http://localhost:5080). Frontend: `cd frontend && npm i && npm run dev` (http://localhost:5173, proxy `/api`).
- Kiểm tra frontend: `cd frontend && npx tsc --noEmit && npx vite build` (`noUnusedLocals` đang bật). Backend: `cd backend && dotnet build` (0 lỗi, 0 cảnh báo).
- Test: `cd backend && dotnet test` (xUnit; `tests/DevPath.UnitTests` không cần gì, `tests/DevPath.IntegrationTests` tự bật Postgres tạm bằng Docker, không đụng DB dev). Chỉ phần nhanh: `dotnet test tests/DevPath.UnitTests`. Frontend: `cd frontend && npm test` (`node --test`, chỉ thử được file `*.ts` không có JSX; import giá trị giữa các file đó phải là đường dẫn tương đối có đuôi `.ts`, `import type` thì dùng `@/` được). Sửa luật khóa bài, test, chấm điểm thì chạy và bổ sung test.
- Giới hạn đã biết: `docs/review.md`. Lỗi tìm ra mà chưa sửa: thêm mục ở đó và test gắn `[KnownBug("mã")]` (bị bỏ qua trừ khi `DEVPATH_KNOWN_BUGS=1`). Sửa xong: đổi thành `[Fact]`/`[DbFact]` và xóa mục trong file. Test của lỗi cũ nằm ở `tests/DevPath.IntegrationTests/RegressionTests.cs`.
- Thử tay bằng curl: header `X-DevPath: 1` cho lệnh ghi, kèm cookie đăng nhập.
- Bảng DB tạo tự động, idempotent, ở `DevPath.Infrastructure/Persistence/DatabaseInitializer.cs` (`CREATE TABLE IF NOT EXISTS`). Thêm bảng/cột: sửa file này, không có migration.

## Backend: `backend/src/` (Clean Architecture)
| Project | Chứa | Được tham chiếu |
|---|---|---|
| `DevPath.Domain` | kiểu dữ liệu (`Auth`, `Catalog`, `Learning`, `Study`, `Social`, `English`) | không gì cả |
| `DevPath.Application` | nghiệp vụ `<Mảng>/` (`I<X>Service` + `<X>Service` + `Request/` + `Response/`), interface ở `Abstractions/{Persistence,Content,Ai}` | Domain |
| `DevPath.Infrastructure` | `Persistence/Repositories/` (SQL), `Content/` (bài học, tiếng Anh trong bộ nhớ), `Ai/` (gọi Claude, Gemini) | Application |
| `DevPath.Api` | `Controllers/` (mỏng, chỉ gọi service), `Program.cs`, cookie, filter, lỗi → HTTP | Application, Infrastructure (chỉ lúc khởi động) |

Luồng: Controller → Service → interface ở `Abstractions` ← Repository. `Application` không được dùng Npgsql, HTTP hay ASP.NET MVC. Trong bảng dưới, đường dẫn không ghi project là ở `DevPath.Application/`; `Api/…` và `Infrastructure/…` là project tương ứng.

| Việc | Mở file |
|---|---|
| Đăng ký DI mọi service/repo | `DependencyInjection.cs` (`AddApplication`), `Infrastructure/DependencyInjection.cs` (`AddInfrastructure`) |
| Cấu hình, filter, thứ tự middleware | `Api/Program.cs` |
| Email xác minh, quên mật khẩu, ảnh đại diện | `Auth/AuthService.cs`, `Auth/ImageCheck.cs`, `Email/AccountEmails.cs` (nội dung thư), `Infrastructure/Email/SmtpOutbox.cs` (gửi nền), `AccountRepository.cs` (bảng `email_tokens`, `user_avatars`) |
| Cookie đăng nhập, rate limit | `Api/Extensions/AuthenticationExtensions.cs` |
| Lỗi nghiệp vụ → HTTP | `Common/Exceptions/BaseException.cs`, đổi sang mã ở `Api/ExceptionHandling/BaseExceptionHandler.cs` (BadRequest 400, Unauthorized 401, Forbidden 403, NotFound 404, Conflict 409, Locked, TooManyRequests 429, Upstream 502, Unavailable 503) |
| Lệnh ghi bắt buộc header `X-DevPath: 1` (chống CSRF) | `Api/Filters/RequireAppHeaderAttribute.cs` |
| Header bảo mật (CSP, HSTS…) | `Api/Extensions/SecurityHeadersExtensions.cs` |
| Dọn chữ người dùng gửi (`\0`, emoji hỏng) | `Api/Serialization/CleanStringConverter.cs` |
| Khóa tạm khi sai mật khẩu, tắt đăng ký | `Auth/LoginThrottle.cs`, `AuthOptions.cs` (mục `Auth`) |
| Người đang đăng nhập (`user.Id`, `IsAdmin`) | `Auth/ICurrentUser.cs`. Quản trị viên mở được mọi bài; cột `users.is_admin` chỉ sửa tay trong DB, **không viết code ghi cột này** |
| Luật khóa bài, trạng thái từng chặng | `Learning/LearningStateService.cs`, `LearningPath.cs` |
| Chặn bài đang khóa (dùng cho tính năng mới) | `Learning/LessonAccess.cs` (`RequireOpenAsync`) |
| Ra đề test (xác định theo seed, không lưu đề) | `Quizzes/QuizBuilder.cs` |
| Trắc nghiệm từng ngày (mã `day-N`, phần `<!-- quiz -->` của `day-NNN.md`) | `Library/ContentLoader.cs` (`AddQuestions`, câu của ngày cũng vào `Week.Quiz`), `QuizBuilder.Pool`, `DayService` (chỉ trả số câu và điểm, không trả `Day.Quiz` vì có đáp án); web: `DayPage.tsx`, `QuizPage.tsx`, đề câu hỏi ở `components/Question.tsx` |
| Ôn tập: lịch ngắt quãng, hộp nhớ, câu "đang sai" | `Quizzes/Spaced.cs`, `QuizService` (`ReviewPool`, `StillWrong`) |
| Mã câu hỏi (băm nội dung), đổi mã cũ sang mới | `Library/ContentLoader.cs`, `Quizzes/QuestionIdUpgrade.cs` |
| Thi thử lập trình, câu sai | `Mock/`, `QuizService.GetMistakesAsync`, route `GET /api/mistakes` ở `Api/Controllers/MeController.cs` |
| Phỏng vấn thử với AI (không lưu ở server) | `Interview/InterviewService.cs`, `Api/Controllers/InterviewController.cs` |
| Trả lời AI gửi dần | `AiCaller.StreamAsync`, `Api/Extensions/NdjsonExtensions.cs`, `Infrastructure/Ai/ServerSentEvents.cs`; phía web: `sendStream` ở `lib/http.ts` |
| Thẻ ghi nhớ, highlight | `Study/`, `Api/Controllers/StudyController.cs` |
| Trợ lý Claude cho bài lập trình (hỏi, chấm, soạn thẻ) | `Ai/`, cấu hình mục `Anthropic` trong `appsettings.json`. Nơi gọi mạng: `Infrastructure/Ai/` (`IAiClient`). Gọi AI kèm hạn mức: `AiCaller.cs`, `AiLimiter.cs`; đọc JSON AI trả về, escape chữ gửi đi: `AiText.cs` |
| Đọc/ghi nội dung bài (md) | `Library/ContentLoader.cs`, `Library/UploadReader.cs` |
| Sao lưu/khôi phục (gồm cả lịch ôn, thi thử, phần tiếng Anh), xóa tiến độ chủ đề | `Backup/`, `Infrastructure/Persistence/Repositories/UserDataRepository.cs` |
| Thống kê, huy hiệu | `Stats/StatsService.cs` |
| Đua top: luật điểm, ghi điểm khi chấm bài, bảng xếp hạng | `Leaderboard/PointRules.cs` (đổi thì sửa cả bảng luật ở `features/shared/leaderboard/Leaderboard.tsx`), `ScoreBook.cs`, `LeaderboardService.cs` (bảng `test_points`, không cho vào sao lưu). Bài test mới: gọi `ScoreBook` sau khi lưu lần thi |
| Tìm kiếm | `Search/` |
| Theo dõi, chặn, nhắn tin | `Social/PeopleService.cs`, `ChatService.cs`, `Infrastructure/Persistence/Repositories/{SocialRepository,MessageRepository}.cs` (bảng `follows`, `blocks`, `messages`) |
| Gửi ngay xuống trình duyệt (WebSocket `/api/live`) | `Social/LiveHub.cs` (`hub.Send(userId, new LiveEvent(...))`), `Api/Live/LiveSocket.cs`; phía web: `onLive` ở `lib/live.ts` |

### Tiếng Anh: `DevPath.Application/English/`, controller ở `Api/Controllers/English/`
| Việc | File |
|---|---|
| Từ vựng của người học, bộ từ có sẵn | `Vocabulary/VocabService.cs`, `Infrastructure/Persistence/Repositories/VocabRepository.cs` (bảng `vocab_words`) |
| Bài đọc, đọc to, câu hỏi đọc hiểu | `Reading/ReadingService.cs` |
| Ngữ pháp (server chấm, không gửi đáp án trước) | `Grammar/GrammarService.cs` (`Check`: câu chọn so chỉ số, câu điền so sau `EnglishText.Normalize`) |
| Nghe chép, nói theo (trình duyệt chấm, server ghi điểm) | `Listening/ListeningService.cs` |
| Thi thử tiếng Anh (đề theo seed, mỗi đề nộp một lần) | `Test/EnglishTestBuilder.cs`, `Test/EnglishTestService.cs`, `Infrastructure/Persistence/Repositories/EnglishTestRepository.cs` (bảng `english_tests`) |
| Câu sai vào lịch ôn (chỉ lưu mã, dựng lại từ nội dung) | `Mistakes/EnglishMistakeService.cs`, `MistakeResolver.cs`, `Infrastructure/Persistence/Repositories/EnglishMistakeRepository.cs` (bảng `english_mistakes`) |
| Luyện viết | `Writing/WritingService.cs`, đề ở `content/english/writing.json` |
| Tổng kết trang chủ, trang tiến bộ, nhật ký | `Progress/ProgressService.cs`, `Infrastructure/Persistence/Repositories/EnglishLogRepository.cs` (bảng `english_log`, loại ở `DevPath.Domain/English/English.cs` → `LogKind`) |
| Trợ lý: tra từ, hội thoại, tổng kết buổi nói | `Ai/EnglishAiService.cs` (tình huống ở mảng `Scenarios`) |
| Nạp nội dung `content/english/*.json` | `Infrastructure/Content/EnglishCatalog.cs` |
| So khớp chữ người học gõ, điểm tốt nhất | `EnglishText.cs` |

Quy ước:
- SQL dùng `NpgsqlDataSource.CreateCommand("... $1 ...")` (tham số theo vị trí), nhiều câu thì `NpgsqlBatch`. Luôn lọc theo `user_id`.
- Mọi API cần đăng nhập, trừ chỗ có `[AllowAnonymous]` (ở `AuthController`).
- Ngày "hôm nay" do trình duyệt gửi (`today`), server kiểm tra lệch tối đa 1 ngày bằng `DevPath.Application/Study/ClientDate.cs`. Ngày theo giờ người dùng tính từ `offset` (Date.getTimezoneOffset).
- Thêm tính năng mới: model (`Domain`) → interface repo (`Application/Abstractions/Persistence`) + cài đặt (`Infrastructure/Persistence/Repositories`) → service + request/response (`Application`) → controller (`Api`) → đăng ký ở `DependencyInjection.cs` của từng project → bảng ở `DatabaseInitializer.cs` → xóa kèm trong `UserRepository.DeleteAsync` (và `UserDataRepository.ResetTopicAsync` nếu thuộc một chủ đề) → thêm vào sao lưu nếu cần (`BackupData`, thêm trường tùy chọn, giữ `Version = 1`) → ghi vào `docs/api.md`.
- Chuỗi hiển thị cho người dùng (thông báo lỗi) viết tiếng Việt.

## Frontend: `frontend/src/` (chia theo tính năng)
```
main.tsx            điểm vào: font, CSS, service worker, render
app/                khung app: App.tsx (phím tắt, bố cục), routes.tsx (mọi route, tải lười), subjects.ts (danh sách môn: menu, tab, trang chủ),
                    layout/ (Sidebar, BottomNav, MoreSheet, ModeMenu = nút "Miu | môn" để đổi môn, ToTop)
features/tech/      home, lessons (Roadmap, DayPage, components/, tô sáng), quizzes (QuizPage, Review, Mistakes, Mock), flashcards, interview, notes, stats, library, sql-lab
features/english/   home, vocabulary, grammar, reading, dictation, speaking (Talk), writing, quick-test, toeic, progress
features/shared/    dùng cho cả hai môn: auth (đăng nhập, link trong email), profile (hồ sơ, cắt ảnh), leaderboard, search, settings, focus-timer, daily-review (Học hôm nay: Today, TodayCard, items, plan = cách chia buổi, Drill = khung hỏi đáp, EnglishMistakes)
api/                kiểu dữ liệu + lệnh gọi server, mỗi mảng một file (`lessonsApi`, `cardsApi`…), tiếng Anh ở api/english/, địa chỉ có cache ở urls.ts
components/         giao diện dùng chung: ui/ (Avatar, PasswordField, Page, Loading, Failed, Empty, Result, Bar, Tile, Icon…), miu/ (Miu, Hello, MiuCheer, gear), effects/ (toast, pháo giấy),
                    charts/ (charts, Heatmap), markdown.tsx, Highlight.tsx, Speak.tsx
hooks/              useLoad, useTitle, useKeys
lib/                hạ tầng trình duyệt: http.ts (fetch, cache, header CSRF), own.ts (bài nháp theo tài khoản), prefs.ts, session.ts (người đang đăng nhập),
                    voice.ts (đọc to, nhận giọng, alignReading), speech.ts (đọc bài lập trình), sound.ts, feedback.ts
utils/              hàm thuần: clock, date, text, random, englishText, file, node (tên và đường dẫn của một chặng)
styles/             index.css nhập theo thứ tự: tokens → base → components → miu → layout → pages → study → english
```

Luật phụ thuộc (có test ở `frontend/tests/architecture.test.ts`): `app → features → (api, components, hooks, lib, utils)`, không đi ngược. Tính năng này dùng đồ của tính năng khác chỉ qua `index.ts` của nó; `index.ts` không xuất trang, để trang vẫn tải lười. Import bằng `@/` (= `src/`), trong cùng thư mục thì `./`.

| Việc | File |
|---|---|
| Thêm trang | file trong `features/<môn>/<tính năng>/`, khai báo ở `app/routes.tsx`, thêm vào menu/tab trong `app/subjects.ts` |
| Thêm môn học mới | một mục trong `app/subjects.ts`, giá trị mới cho `Prefs['mode']` (`lib/prefs.ts`), route trong `app/routes.tsx`, `subjectOfPath` |
| Gọi API | thêm vào file đúng mảng trong `api/`, dùng `get` (có cache), `send` (không cache), `write` (xóa cache), `json()` của `lib/http.ts` |
| Lưu nháp trong trình duyệt | `lib/own.ts` (`readOwn`, `writeOwn`, `removeOwn`); đừng gọi `localStorage` trực tiếp, sẽ lẫn giữa các tài khoản |
| Khung chạy SQL (PGlite trong worker) | `features/tech/sql-lab/`: SqlBox → client → worker → engine, dữ liệu mẫu `sampleData.ts`, tách câu `sqlText.ts` |
| Màn kết quả có Miu và pháo giấy | `Result` + `toneOf(score, total)` trong `components/ui/Result.tsx` |
| Trạng thái trống hoặc lỗi có Miu | `Empty` (lỗi tải trang: `Failed`) |
| Tâm trạng và chuyển động của Miu | `components/miu/Miu.tsx` (mood: idle, happy, cheer, sleep, think, sad, talk, wave) + `styles/miu.css` |
| Sau mỗi câu trả lời | gọi `answered(đúng/sai)` ở `lib/feedback.ts`: phát âm thanh và báo cho Miu cổ vũ (`components/miu/MiuCheer.tsx`, đếm chuỗi câu đúng) |
| Âm thanh riêng lẻ | `lib/sound.ts` (`sfx.right/wrong/done/combo`; tắt trong Cài đặt) |
| Phụ kiện của Miu (mở theo chuỗi ngày) | `components/miu/gear.ts` (danh sách `gears`, `useMiuUnlock` gọi trong `Hello`), hình vẽ ở `components/miu/Miu.tsx`, tủ đồ ở `features/shared/settings/Settings.tsx` |
| Icon | object `paths` trong `components/ui/Icon.tsx` |

CSS: màu chỉ lấy từ biến ở `styles/tokens.css`. `--accent` cho viền, chữ nhấn, nét biểu đồ; `--accent-fill` cho nền nút chữ trắng; màu trạng thái có bản `-text` (`--ok-text`, `--bad-text`, `--sun-text`) cho chữ nhỏ. Kiểu "khối có gờ": viền 2px + bóng đặc phía dưới (`box-shadow:0 3px 0 …`), bấm thì `translateY` lún xuống. Font Nunito (`--font`). Dark mode = `[data-theme=dark]` chỉ đổi biến. Điểm gãy: ≥1024px có thanh bên; dưới đó thanh tab đáy; ≤600px một cột.

Quy ước:
- Tiếng Việt cho mọi chữ hiển thị. Không thêm thư viện UI/state; dùng React thuần + `useLoad`.
- Lệnh ghi qua `lib/http.ts` mới có header `X-DevPath`; đừng `fetch` trực tiếp.
- Trang mới: thân trang bọc `<Page>`; lỗi dùng `<Failed>`, chờ dùng `<Loading>`, trống dùng `<Empty>`, xong bài dùng `<Result>`.
- Điện thoại: chạm ≥44px, `font-size:16px` cho input, chừa `env(safe-area-inset-*)`, popup dạng bottom sheet.
- Chuyển động chỉ dùng transform/opacity; luôn có `prefers-reduced-motion` (đã chặn chung ở `styles/base.css`).
- Lớp CSS bắt đầu bằng `miu-` dành cho hình Miu: SVG của Miu tự mang lớp `miu-<tâm trạng>` (miu-cheer, miu-talk…), nên đừng đặt tên lớp khác trùng các tên đó.

## Nội dung
- Bài lập trình (`content/<chủ đề>/`): định dạng ở `docs/noi-dung.md`. Mỗi chủ đề có `topic.md`, `week-NN/week.md`, `day-NNN.md` (`<!-- theory -->`, `<!-- exercise -->`, `<!-- answer -->`, `<!-- quiz -->`), `quiz.md`, `big-exam.md`, `final-exam.md`. Chỉ nạp khi DB chưa có bài; sau đó quản lý bằng upload.
- Tiếng Anh (`content/english/`): `vocab.json` (bộ từ), `reading.json` (bài đọc + câu hỏi), `grammar.json` (chủ điểm: rules + exercises loại `choice`/`gap`), `dictation.json` (bộ câu), `writing.json` (đề luyện viết). Sửa rồi khởi động lại server.

## Ứng dụng điện thoại
Capacitor bọc trang đã deploy: `frontend/capacitor.config.js` (biến `MIU_URL`, tên cũ `DEVPATH_URL` vẫn nhận; appId `com.miuhoc.app`), hướng dẫn `docs/mobile-app.md`. Icon và màn chờ ở `frontend/resources/` và `frontend/public/`. Chưa có thư mục `ios/` `android/` (tạo bằng `npx cap add`).

## Tài liệu khác
`README.md` (giới thiệu, tính năng, luật học), `docs/cai-dat.md` (cài, cấu hình, deploy, test), `docs/cau-truc.md` (cách các phần hoạt động, bảng DB), `docs/api.md` (endpoint, cập nhật khi thêm API), `docs/review.md` (lỗi đã biết). Chỉ mở file cần cho việc đang làm.

## Lưu ý bẫy
- Khung SQL cần `'wasm-unsafe-eval'` trong CSP và kiểu `.data` ở `Api/Extensions/SpaExtensions.cs`; bỏ một trong hai thì chỉ hỏng ở bản build.
- Mã câu trong `reading/grammar/toeic` là khóa của `english_mistakes`: đổi mã thì câu đang ôn của người học biến mất.
- Sandbox của AI không `git push` được; người dùng tự push.
- `ContentDir` trong `appsettings.json` trỏ `../../../content` (tính từ `backend/src/DevPath.Api`).
- Highlight lưu `(quote, occurrence)` chứ không lưu vị trí; khi sửa cách hiển thị bài, giữ cách gộp khoảng trắng ở `features/tech/lessons/highlight.ts` (`mapChunks`, `collapse`) khớp với lúc lưu.
- `QuizBuilder`, `MockBuilder` và `EnglishTestBuilder` phải giữ xác định theo seed (chỉ dùng `new Random(seed)`, không dùng `Random.Shared` bên trong), nếu không chấm bài sẽ sai.
- `/api/live` so `Origin` với `Host`: proxy (kể cả Vite) phải giữ nguyên `Host` và cho WebSocket đi qua, nếu không chat chỉ cập nhật khi tải lại trang.
- Mã câu hỏi là băm của chữ trong câu và đáp án: đừng đổi công thức băm, sẽ mất liên kết với lịch sử thi và lịch ôn.
- Trang thêm script, ảnh, font từ nơi khác sẽ bị CSP chặn trên bản build (dev server của Vite thì không): nhớ thử bằng bản build.
- Hàm chờ mạng hoặc chờ đọc xong rồi mới bật micro, phát tiếng: sau mỗi `await` phải kiểm tra trang còn mở (xem `turn` trong `Talk.tsx`).
- Nhận giọng nói (Web Speech API) không có trong Firefox và trong WebView iOS của Capacitor; luôn có đường lui gõ phím.

## TOEIC
- Backend: `DevPath.Application/English/Toeic/` (ToeicService, ToeicScore quy đổi ước tính), `Infrastructure/Persistence/Repositories/ToeicRepository.cs`, bảng `toeic_attempts` (token chống nộp trùng).
- Frontend: `features/english/toeic/` (ToeicHome, ToeicExam: nghe phát liền + đọc đếm ngược + tự lưu nháp `toeic:<id>:<mode>` qua `lib/own.ts`, ToeicReview). Giọng nhiều người: `speakLines` trong `lib/voice.ts`.
- Đề: `content/english/toeic/test-NN.json`, dựng từ DSL Python (Part 1–7, đáp án đúng ghi đầu, trình dựng xáo vị trí).
- Từ vựng: `vocab.json` có trường `group` (50 bộ TOEIC + bộ giao tiếp).
