# Miu: bản đồ cho AI viết code

Đọc file này trước, đừng quét cả repo. Mỗi mục chỉ ra file cần mở. Trả lời người dùng bằng **tiếng Việt**. Chỉ `git commit`/`git push` khi người dùng bảo.

## Là gì
App học có linh vật là chú mèo **Miu**, hai môn:
- **Lập trình**: bài học Markdown trong PostgreSQL (upload ở trang "Bài học"), học xong bài trước mới mở bài sau, test tuần/lớn/cuối khóa, ôn tập ngắt quãng, thẻ ghi nhớ, highlight, thi thử, trợ lý Claude.
- **Tiếng Anh** (B1–B2): từ vựng có lịch ôn, ngữ pháp, đọc to có chấm phát âm, nghe chép và nói theo, nói chuyện với AI (có tổng kết), thi thử 20 phút, trang tiến bộ.

Stack: React 19 + Vite + TS (`frontend/`), ASP.NET Core 8 + Npgsql thuần, không EF (`backend/DevPath.Api/`), PostgreSQL 16. Backend phục vụ luôn bản build của frontend (`wwwroot`), nên chỉ một địa chỉ cho web và API. Tên trong code vẫn là `DevPath` (namespace, header `X-DevPath`, khóa localStorage `devpath:*`); chỉ tên hiển thị là Miu. Đừng đổi các tên nội bộ đó: sẽ mất đăng nhập, cài đặt và sao lưu cũ.

## Chạy và kiểm tra
- DB: `docker compose up -d db` (cổng 5433). Backend: `cd backend/DevPath.Api && dotnet run` (http://localhost:5080). Frontend: `cd frontend && npm i && npm run dev` (http://localhost:5173, proxy `/api`).
- Kiểm tra frontend: `cd frontend && npx tsc --noEmit && npx vite build` (`noUnusedLocals` đang bật). Backend: `dotnet build` (0 lỗi, 0 cảnh báo).
- Test: `cd backend/DevPath.Tests && dotnet test` (xUnit; `Unit/` không cần gì, `Integration/` tự bật Postgres tạm bằng Docker, không đụng DB dev). Chỉ phần nhanh: `--filter "FullyQualifiedName~Unit"`. Frontend: `cd frontend && npm test` (`node --test`, chỉ thử được file trong `lib/` và `*.ts` không có JSX; import giữa các file đó phải ghi đuôi `.ts`). Sửa luật khóa bài, test, chấm điểm thì chạy và bổ sung test.
- Giới hạn đã biết: `docs/review.md`. Lỗi tìm ra mà chưa sửa: thêm mục ở đó và test gắn `[KnownBug("mã")]` (bị bỏ qua trừ khi `DEVPATH_KNOWN_BUGS=1`). Sửa xong: đổi thành `[Fact]`/`[DbFact]` và xóa mục trong file. Test của lỗi cũ nằm ở `Integration/RegressionTests.cs`.
- Thử tay bằng curl: header `X-DevPath: 1` cho lệnh ghi, kèm cookie đăng nhập.
- Bảng DB tạo tự động, idempotent, ở `DatabaseContext/DatabaseInitializer.cs` (`CREATE TABLE IF NOT EXISTS`). Thêm bảng/cột: sửa file này, không có migration.

## Backend: `backend/DevPath.Api/`
Luồng: `Controllers/` (mỏng, chỉ gọi service) → `Application/<Mảng>/` (nghiệp vụ, `I<X>Service` + `<X>Service` + `Request/` + `Response/`) → `Data/Repository/` (SQL), `Data/Catalog/` (bài lập trình trong bộ nhớ), `Data/English/` (nội dung tiếng Anh trong bộ nhớ) → `Models/`.

| Việc | Mở file |
|---|---|
| Đăng ký DI mọi service/repo | `Application/RegisterService.cs` (`AddDevPathServices`) |
| Cấu hình, cookie, rate limit, filter | `Program.cs` |
| Lỗi nghiệp vụ → HTTP | `Exceptions/BaseException.cs` (BadRequest 400, Unauthorized 401, Forbidden 403, NotFound 404, Conflict 409, Locked, TooManyRequests 429, Upstream 502, Unavailable 503) |
| Lệnh ghi bắt buộc header `X-DevPath: 1` (chống CSRF) | `Extensions/RequireAppHeaderAttribute.cs` |
| Header bảo mật (CSP, HSTS…) | `Extensions/SecurityHeadersExtensions.cs` |
| Dọn chữ người dùng gửi (`\0`, emoji hỏng) | `Extensions/CleanStringConverter.cs` |
| Khóa tạm khi sai mật khẩu, tắt đăng ký | `Application/Auth/LoginThrottle.cs`, `AuthOptions.cs` (mục `Auth`) |
| Người đang đăng nhập (`user.Id`, `IsAdmin`) | `Application/Auth/ICurrentUser.cs` |
| Luật khóa bài, trạng thái từng chặng | `Application/Learning/LearningStateService.cs`, `LearningPath.cs` |
| Chặn bài đang khóa (dùng cho tính năng mới) | `Application/Learning/LessonAccess.cs` (`RequireOpenAsync`) |
| Ra đề test (xác định theo seed, không lưu đề) | `Application/Quizzes/QuizBuilder.cs` |
| Ôn tập: lịch ngắt quãng, hộp nhớ, câu "đang sai" | `Application/Quizzes/Spaced.cs`, `QuizService` (`ReviewPool`, `StillWrong`) |
| Mã câu hỏi (băm nội dung), đổi mã cũ sang mới | `Data/Catalog/ContentLoader.cs`, `Application/Quizzes/QuestionIdUpgrade.cs` |
| Thi thử lập trình, câu sai | `Application/Mock/`, `QuizService.GetMistakesAsync`, route `GET /api/mistakes` ở `Controllers/MeController.cs` |
| Thẻ ghi nhớ, highlight | `Application/Study/`, `Controllers/StudyController.cs` |
| Trợ lý Claude cho bài lập trình (hỏi, chấm, soạn thẻ) | `Application/Ai/`, cấu hình mục `Anthropic` trong `appsettings.json`. Gọi AI kèm hạn mức: `AiCaller.cs`, `AiLimiter.cs`; đọc JSON AI trả về, escape chữ gửi đi: `AiText.cs` |
| Đọc/ghi nội dung bài (md) | `Data/Catalog/ContentLoader.cs`, `Application/Library/UploadReader.cs` |
| Sao lưu/khôi phục (gồm cả lịch ôn, thi thử, phần tiếng Anh), xóa tiến độ chủ đề | `Application/Backup/`, `Data/Repository/UserDataRepository.cs` |
| Thống kê, huy hiệu | `Application/Stats/StatsService.cs` |
| Tìm kiếm | `Application/Search/` |

### Tiếng Anh: `Application/English/`, controller ở `Controllers/English/`
| Việc | File |
|---|---|
| Từ vựng của người học, bộ từ có sẵn | `Vocabulary/VocabService.cs`, `Data/Repository/VocabRepository.cs` (bảng `vocab_words`) |
| Bài đọc, đọc to, câu hỏi đọc hiểu | `Reading/ReadingService.cs` |
| Ngữ pháp (server chấm, không gửi đáp án trước) | `Grammar/GrammarService.cs` (`Check`: câu chọn so chỉ số, câu điền so sau `EnglishText.Normalize`) |
| Nghe chép, nói theo (trình duyệt chấm, server ghi điểm) | `Listening/ListeningService.cs` |
| Thi thử tiếng Anh (đề theo seed, mỗi đề nộp một lần) | `Test/EnglishTestBuilder.cs`, `Test/EnglishTestService.cs`, `Data/Repository/EnglishTestRepository.cs` (bảng `english_tests`) |
| Tổng kết trang chủ, trang tiến bộ, nhật ký | `Progress/ProgressService.cs`, `Data/Repository/EnglishLogRepository.cs` (bảng `english_log`, loại ở `Models/English/English.cs` → `LogKind`) |
| Trợ lý: tra từ, hội thoại, tổng kết buổi nói | `Ai/EnglishAiService.cs` (tình huống ở mảng `Scenarios`) |
| Nạp nội dung `content/english/*.json` | `Data/English/EnglishCatalog.cs` |
| So khớp chữ người học gõ, điểm tốt nhất | `EnglishText.cs` |

Quy ước:
- SQL dùng `NpgsqlDataSource.CreateCommand("... $1 ...")` (tham số theo vị trí), nhiều câu thì `NpgsqlBatch`. Luôn lọc theo `user_id`.
- Mọi API cần đăng nhập, trừ chỗ có `[AllowAnonymous]` (ở `AuthController`).
- Ngày "hôm nay" do trình duyệt gửi (`today`), server kiểm tra lệch tối đa 1 ngày bằng `Application/Study/ClientDate.cs`. Ngày theo giờ người dùng tính từ `offset` (Date.getTimezoneOffset).
- Thêm tính năng mới: model (`Models/`) → repo (interface + class) → service + request/response → controller → đăng ký ở `RegisterService.cs` → bảng ở `DatabaseInitializer.cs` → xóa kèm trong `UserRepository.DeleteAsync` (và `UserDataRepository.ResetTopicAsync` nếu thuộc một chủ đề) → thêm vào sao lưu nếu cần (`BackupData`, thêm trường tùy chọn, giữ `Version = 1`) → ghi vào `docs/api.md`.
- Chuỗi hiển thị cho người dùng (thông báo lỗi) viết tiếng Việt.

## Frontend: `frontend/src/`
```
main.tsx            điểm vào: font, CSS, service worker, render
app/                khung app: App.tsx (phím tắt, bố cục), routes.tsx (mọi route, tải lười), subjects.ts (danh sách môn: menu, tab, trang chủ),
                    layout/ (Sidebar, BottomNav, MoreSheet, ModeMenu = nút "Miu | môn" để đổi môn, ToTop), auth.tsx, search.tsx
components/         dùng chung: ui.tsx (useLoad, Page, Loading, Failed, Empty, Result, Bar, Tile, Icon…), Miu.tsx (linh vật), Hello.tsx (lời chào có Miu),
                    charts.tsx (LineChart, ColumnChart, DataTable), Heatmap.tsx, markdown.tsx, effects.tsx (toast, pháo giấy, huy hiệu)
lib/                không có giao diện: http.ts (fetch, cache, header CSRF), api.ts (kiểu + lệnh gọi phần lập trình và tài khoản), prefs.ts,
                    own.ts (bài nháp theo từng tài khoản), random.ts (shuffle), clock.ts, highlight.ts (tìm chỗ tô sáng),
                    voice.ts (đọc to, nhận giọng, alignReading), speech.ts (đọc bài lập trình), sound.ts (âm thanh đúng/sai)
features/tech/      phần Lập trình: pages/ (Home, Roadmap, DayPage, QuizPage, Review, Cards, Mistakes, Mock, Notes, Stats, Library), study.tsx, timer.tsx, comments.tsx
features/english/   phần Tiếng Anh: api.ts (object `en`), components.tsx (Speak, WordSheet), pages/ (EnHome, Vocab, Grammar, Reading, Dictation, Talk, EnTest, Progress)
features/settings/  Settings.tsx (dùng chung hai môn)
styles/             index.css nhập theo thứ tự: tokens → base → components → miu → layout → pages → study → english
```

| Việc | File |
|---|---|
| Thêm trang | file trong `features/<môn>/pages/`, khai báo ở `app/routes.tsx`, thêm vào menu/tab trong `app/subjects.ts` |
| Thêm môn học mới | một mục trong `app/subjects.ts`, giá trị mới cho `Prefs['mode']` (`lib/prefs.ts`), route trong `app/routes.tsx`, `subjectOfPath` |
| Gọi API phần lập trình | `lib/api.ts` (`get` có cache, `send` không cache, `write` xóa cache; helper `json()`) |
| Gọi API tiếng Anh | `features/english/api.ts` (object `en`) |
| Lưu nháp trong trình duyệt | `lib/own.ts` (`readOwn`, `writeOwn`, `removeOwn`); đừng gọi `localStorage` trực tiếp, sẽ lẫn giữa các tài khoản |
| Màn kết quả có Miu và pháo giấy | `Result` + `toneOf(score, total)` trong `components/ui.tsx` |
| Trạng thái trống hoặc lỗi có Miu | `Empty` (lỗi tải trang: `Failed`) |
| Tâm trạng và chuyển động của Miu | `components/Miu.tsx` (mood: idle, happy, cheer, sleep, think, sad, talk, wave) + `styles/miu.css` |
| Sau mỗi câu trả lời | gọi `answered(đúng/sai)` ở `lib/feedback.ts`: phát âm thanh và báo cho Miu cổ vũ (`components/MiuCheer.tsx`, đếm chuỗi câu đúng) |
| Âm thanh riêng lẻ | `lib/sound.ts` (`sfx.right/wrong/done/combo`; tắt trong Cài đặt) |
| Phụ kiện của Miu (mở theo chuỗi ngày) | `components/miuGear.ts` (danh sách `gears`, `useMiuUnlock` gọi trong `Hello`), hình vẽ ở `components/Miu.tsx`, tủ đồ ở `features/settings/Settings.tsx` |
| Icon | object `paths` trong `components/ui.tsx` |

CSS: màu chỉ lấy từ biến ở `styles/tokens.css`. `--accent` cho viền, chữ nhấn, nét biểu đồ; `--accent-fill` cho nền nút chữ trắng; màu trạng thái có bản `-text` (`--ok-text`, `--bad-text`, `--sun-text`) cho chữ nhỏ. Kiểu "khối có gờ": viền 2px + bóng đặc phía dưới (`box-shadow:0 3px 0 …`), bấm thì `translateY` lún xuống. Font Nunito (`--font`). Dark mode = `[data-theme=dark]` chỉ đổi biến. Điểm gãy: ≥1024px có thanh bên; dưới đó thanh tab đáy; ≤600px một cột.

Quy ước:
- Tiếng Việt cho mọi chữ hiển thị. Không thêm thư viện UI/state; dùng React thuần + `useLoad`.
- Lệnh ghi qua `lib/http.ts` mới có header `X-DevPath`; đừng `fetch` trực tiếp.
- Trang mới: thân trang bọc `<Page>`; lỗi dùng `<Failed>`, chờ dùng `<Loading>`, trống dùng `<Empty>`, xong bài dùng `<Result>`.
- Điện thoại: chạm ≥44px, `font-size:16px` cho input, chừa `env(safe-area-inset-*)`, popup dạng bottom sheet.
- Chuyển động chỉ dùng transform/opacity; luôn có `prefers-reduced-motion` (đã chặn chung ở `styles/base.css`).
- Lớp CSS bắt đầu bằng `miu-` dành cho hình Miu: SVG của Miu tự mang lớp `miu-<tâm trạng>` (miu-cheer, miu-talk…), nên đừng đặt tên lớp khác trùng các tên đó.

## Nội dung
- Bài lập trình (`content/<chủ đề>/`): định dạng ở `docs/noi-dung.md`. Mỗi chủ đề có `topic.md`, `week-NN/week.md`, `day-NNN.md` (`<!-- theory -->`, `<!-- exercise -->`, `<!-- answer -->`), `quiz.md`, `big-exam.md`, `final-exam.md`. Chỉ nạp khi DB chưa có bài; sau đó quản lý bằng upload.
- Tiếng Anh (`content/english/`): `vocab.json` (bộ từ), `reading.json` (bài đọc + câu hỏi), `grammar.json` (chủ điểm: rules + exercises loại `choice`/`gap`), `dictation.json` (bộ câu). Sửa rồi khởi động lại server.

## Ứng dụng điện thoại
Capacitor bọc trang đã deploy: `frontend/capacitor.config.js` (biến `MIU_URL`, tên cũ `DEVPATH_URL` vẫn nhận; appId `com.miuhoc.app`), hướng dẫn `docs/mobile-app.md`. Icon và màn chờ ở `frontend/resources/` và `frontend/public/`. Chưa có thư mục `ios/` `android/` (tạo bằng `npx cap add`).

## Tài liệu khác
`README.md` (giới thiệu, tính năng, luật học), `docs/cai-dat.md` (cài, cấu hình, deploy, test), `docs/cau-truc.md` (cách các phần hoạt động, bảng DB), `docs/api.md` (endpoint, cập nhật khi thêm API), `docs/review.md` (lỗi đã biết). Chỉ mở file cần cho việc đang làm.

## Lưu ý bẫy
- Sandbox của AI không `git push` được; người dùng tự push.
- `ContentDir` trong `appsettings.json` trỏ `../../content`.
- Highlight lưu `(quote, occurrence)` chứ không lưu vị trí; khi sửa cách hiển thị bài, giữ cách gộp khoảng trắng ở `lib/highlight.ts` (`mapChunks`, `collapse`) khớp với lúc lưu.
- `QuizBuilder`, `MockBuilder` và `EnglishTestBuilder` phải giữ xác định theo seed (chỉ dùng `new Random(seed)`, không dùng `Random.Shared` bên trong), nếu không chấm bài sẽ sai.
- Mã câu hỏi là băm của chữ trong câu và đáp án: đừng đổi công thức băm, sẽ mất liên kết với lịch sử thi và lịch ôn.
- Trang thêm script, ảnh, font từ nơi khác sẽ bị CSP chặn trên bản build (dev server của Vite thì không): nhớ thử bằng bản build.
- Hàm chờ mạng hoặc chờ đọc xong rồi mới bật micro, phát tiếng: sau mỗi `await` phải kiểm tra trang còn mở (xem `turn` trong `Talk.tsx`).
- Nhận giọng nói (Web Speech API) không có trong Firefox và trong WebView iOS của Capacitor; luôn có đường lui gõ phím.

## TOEIC
- Backend: `Application/English/Toeic/` (ToeicService, ToeicScore quy đổi ước tính), `Data/Repository/ToeicRepository.cs`, bảng `toeic_attempts` (token chống nộp trùng).
- Frontend: `features/english/toeic/` (ToeicHome, ToeicExam: nghe phát liền + đọc đếm ngược + tự lưu nháp `toeic:<id>:<mode>` qua `lib/own.ts`, ToeicReview). Giọng nhiều người: `speakLines` trong `lib/voice.ts`.
- Đề: `content/english/toeic/test-NN.json`, dựng từ DSL Python (Part 1–7, đáp án đúng ghi đầu, trình dựng xáo vị trí).
- Từ vựng: `vocab.json` có trường `group` (50 bộ TOEIC + bộ giao tiếp).
