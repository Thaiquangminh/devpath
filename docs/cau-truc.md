# Cấu trúc và cách hoạt động

Bảng "muốn sửa X thì mở file nào" nằm ở [CLAUDE.md](../CLAUDE.md). File này giải thích các phần ghép với nhau thế nào.

## Thư mục

    backend/                      Clean Architecture, một solution DevPath.sln
      src/DevPath.Domain/         kiểu dữ liệu của bài toán, không phụ thuộc gì
      src/DevPath.Application/    nghiệp vụ, mỗi mảng một thư mục (kèm Request/ và Response/)
        Abstractions/             interface mà nghiệp vụ cần: Persistence (repository), Content, Ai
        Common/Exceptions/        lỗi nghiệp vụ
      src/DevPath.Infrastructure/ phần chạm bên ngoài, cài đặt các interface ở trên
        Persistence/              tạo bảng, repository SQL (Npgsql, không EF)
        Content/                  bài học và nội dung tiếng Anh giữ trong bộ nhớ
        Ai/                       gọi Claude, Gemini
      src/DevPath.Api/            Program.cs, controller, cookie, header bảo mật, lỗi → mã HTTP; phục vụ luôn bản build của web
      tests/DevPath.UnitTests/    luật và cách tính điểm, dữ liệu trong bộ nhớ
      tests/DevPath.IntegrationTests/  gọi API thật với PostgreSQL tạm; RegressionTests = các lỗi cũ đã sửa
      tests/Shared/               dữ liệu mẫu dùng chung cho hai bộ test
    frontend/src/                 chia theo tính năng
      app/                        khung, menu, route
      features/tech/<tính năng>/  trang và phần riêng của môn Lập trình
      features/english/<tính năng>/   môn Tiếng Anh
      features/shared/<tính năng>/    dùng cho cả hai môn: đăng nhập, tìm kiếm, cài đặt, học hôm nay, đồng hồ tập trung
      api/                        kiểu dữ liệu và lệnh gọi server, mỗi mảng một file
      components/                 giao diện dùng chung (ui, miu, effects, charts…)
      hooks/, lib/, utils/        hook dùng chung; hạ tầng trình duyệt; hàm thuần
      styles/                     CSS (màu ở tokens.css)
    frontend/tests/               test chạy bằng node --test
    content/<chủ đề>/             bài lập trình gốc (định dạng: noi-dung.md)
    content/english/              từ vựng, bài đọc, ngữ pháp, nghe chép, đề TOEIC

## Luật phụ thuộc

Backend: mũi tên là "được dùng".

    Api ──→ Application ──→ Domain
     └────→ Infrastructure ──→ Application

- `Application` không biết SQL, HTTP hay nhà cung cấp AI nào: cần gì thì khai báo interface ở `Abstractions/`, `Infrastructure` cài đặt. Trình biên dịch giữ luật này, vì project không tham chiếu thì không gọi được.
- `Api` chỉ chạm vào `Infrastructure` lúc khởi động: đăng ký và nạp dữ liệu ở `Program.cs`, khóa ký cookie ở `AuthenticationExtensions.cs`. Controller không dùng tới.

Frontend: `app → features → (api, components, hooks, lib, utils)`, không đi ngược.

- Tính năng này dùng đồ của tính năng khác thì chỉ qua `index.ts` của nó. Trang không xuất ở `index.ts`, để mỗi trang vẫn là một file tải riêng; route và phần tải lười thì `import()` thẳng file.
- `frontend/tests/architecture.test.ts` kiểm tra các luật này.

## Đường đi của một request

    trang React → lib/http.ts (thêm X-DevPath, cache) → Controller → Service → Repository → PostgreSQL
                                                                         └→ Catalog (bộ nhớ)

- Đăng nhập bằng cookie `devpath`. Mỗi request kiểm lại tài khoản và `session_stamp`, nên đổi mật khẩu là các phiên cũ hết hiệu lực. Sai mật khẩu 10 lần trong 15 phút thì tên đăng nhập đó bị khóa tạm (`LoginThrottle`, đếm trong bộ nhớ).
- `lib/http.ts` nhớ kết quả GET. Có lệnh ghi hoặc đổi tài khoản thì quên hết, kể cả yêu cầu đang chờ trả lời.
- Service ném `BaseException` (BadRequest, Locked, Conflict…), `BaseExceptionHandler` đổi thành mã HTTP.

## Khóa bài

`LearningPath.Build` tính lại trạng thái từ `progress` và `quiz_attempts` mỗi lần gọi; **không lưu trạng thái khóa**. Lộ trình là một đường thẳng:

    day-1 … day-7 → week-1 → day-8 … → week-4 → big-4 → … → final

- Bài xong khi tick cả lý thuyết và thực hành; bài không có bài tập chỉ cần lý thuyết.
- Đạt test tuần thì mọi bài trong tuần tính là xong.
- Chặng đầu tiên chưa xong là `open`, mọi chặng chưa xong phía sau là `locked`.
- Đạt từ 70%. Thi vượt (test tuần của tuần đang học dở) cần 80%.

## Đề thi không lưu trong database

Đề dựng lại từ seed: `(chủ đề, mã test, lần thi)` cho test thường, `seed` cho thi thử. Lúc nộp, server dựng lại đề để chấm rồi lưu điểm, đáp án đã chọn và **danh sách câu sai** (cột `quiz_attempts.wrong`). Hệ quả:
- Đổi cách xáo trong `QuizBuilder`, `MockBuilder`, `EnglishTestBuilder` làm sai các đề đang làm dở. Có test chốt cho `QuizBuilder`.
- Mã câu hỏi tính từ nội dung câu (`w1-q19d3bd54`), không theo vị trí. Thêm, bớt, đổi chỗ câu trong `quiz.md` không làm lệch lịch sử; sửa chữ của câu hỏi hoặc đáp án thì thành câu mới.
- Dữ liệu cũ dùng mã theo vị trí (`w1-3`) được đổi sang mã mới lúc khởi động, sau khi upload và sau khi khôi phục sao lưu (`QuestionIdUpgrade`).

## Ôn tập ngắt quãng

Dùng chung cho câu hỏi, thẻ ghi nhớ, từ vựng và câu tiếng Anh từng sai (`Spaced.Next`): đúng thì ôn lại sau 1, 2, 4, 7, 15, 30, 60 ngày; sai thì về đầu và đến hạn ngay hôm nay. `review_cards.last_correct` giữ kết quả lần ôn cuối, để câu ôn lại đúng thì hết nằm trong "đang sai".

Câu tiếng Anh sai lưu ở `english_mistakes` dạng `(source, ref)`, không lưu chữ của câu: lúc ôn, `MistakeResolver` dựng lại câu từ nội dung đang có, câu nào nội dung đã bỏ thì không hiện. Trang "Học hôm nay" (`features/shared/daily-review/plan.ts`) chỉ gộp các danh sách đến hạn có sẵn, không có bảng riêng.

## Tin nhắn và theo dõi thời gian thực

    trang → POST /api/chats/… → ChatService → lưu PostgreSQL → LiveHub (bộ nhớ) → LiveSocket → WebSocket → lib/live.ts → onLive(…)

- Database là nguồn đúng, WebSocket chỉ để báo sớm. Mất kết nối thì `lib/live.ts` tự nối lại và phát sự kiện `open`; trang đang mở nghe sự kiện đó để tải bù.
- Trình duyệt nhận quá chậm (đầy 200 tin chờ) thì server đóng kết nối, để nó nối lại và tải bù.
- Cookie chỉ được kiểm lúc mở kết nối, nên `LiveSocket` kiểm lại `session_stamp` mỗi 25 giây: đổi mật khẩu hay xóa tài khoản thì kết nối cũ bị ngắt.
- "Đang có mặt" là có ít nhất một kết nối đang mở. Người đã chặn nhau không thấy nhau có mặt.
- `LiveHub` nằm trong bộ nhớ nên chỉ chạy được một server; muốn nhiều server thì chuyển tin qua `LISTEN/NOTIFY` của PostgreSQL.

## Khung chạy SQL

`features/tech/sql-lab/`: `SqlBox` (giao diện) → `client.ts` (một database dùng chung cho các khung đang mở, tắt khi đóng hết hoặc câu chạy quá 30 giây) → `worker.ts` → `engine.ts` (PGlite, tức PostgreSQL biên dịch sang WebAssembly). Dữ liệu tạo bằng SQL trong `sampleData.ts`, luôn giống nhau. Cần `'wasm-unsafe-eval'` trong CSP và kiểu file `.data` ở `SpaExtensions`.

## Dữ liệu lưu trong trình duyệt

| Khóa localStorage | Chứa | Riêng từng tài khoản |
|---|---|---|
| `devpath:prefs`, `devpath:timer` | tùy chọn hiển thị, đồng hồ | không, theo máy |
| `devpath:u<id>:quiz:…`, `mock:…`, `en-test`, `toeic:…`, `essay:…`, `writing:…`, `sql:…`, `interview`, `today`, `scroll:…` | bài đang làm dở, buổi phỏng vấn gần nhất, cỡ buổi học, chỗ đang đọc | có (`lib/own.ts`) |
| `devpath:badges:<id>` | huy hiệu đã báo | có |

Bài nháp chỉ nằm trên máy đó, không có trong sao lưu. Đồng hồ thi thử chạy theo giờ thật: đóng trang rồi quay lại thì thời gian vẫn trôi, hết giờ thì mở lại là tự nộp.

## Bảng dữ liệu

Tạo ở `DevPath.Infrastructure/Persistence/DatabaseInitializer.cs`. Không có migration: thêm bảng hoặc cột bằng lệnh `IF NOT EXISTS`.

| Bảng | Chứa | Có trong sao lưu |
|---|---|---|
| `users`, `data_protection_keys` | tài khoản; khóa ký cookie | không |
| `email_tokens`, `user_avatars` | link xác minh và đặt lại mật khẩu (chỉ lưu bản băm); ảnh đại diện | không |
| `test_points` | sổ điểm đua top, chỉ ghi khi server chấm bài | không, để không tự thêm điểm bằng file sao lưu |
| `content_files` | file bài lập trình | không (quản trị viên tải ở trang Bài học) |
| `progress` | tick, ghi chú, đánh dấu từng ngày | có |
| `quiz_attempts` | các lần thi, đáp án đã chọn, câu sai | có |
| `activity` | nhật ký học lập trình: chuỗi ngày, thống kê | có |
| `review_cards`, `mock_attempts` | lịch ôn câu hỏi; lịch sử thi thử | có |
| `cards`, `highlights` | thẻ ghi nhớ; đoạn tô sáng | có |
| `comments` | thảo luận dưới bài | không |
| `follows`, `blocks`, `messages` | theo dõi, chặn, tin nhắn riêng | không |
| `vocab_words`, `english_mistakes`, `english_log`, `english_tests`, `toeic_attempts` | phần tiếng Anh | có |

## Thêm một tính năng

1. Bảng ở `DatabaseInitializer` → kiểu dữ liệu ở `Domain` → interface repository ở `Application/Abstractions/Persistence`, cài đặt ở `Infrastructure/Persistence/Repositories` → service ở `Application` → controller ở `Api` → đăng ký ở `DependencyInjection.cs` của project tương ứng.
2. Bảng có `user_id`: xóa kèm ở `UserRepository.DeleteAsync`, ở `ResetTopicAsync` nếu thuộc một chủ đề, và thêm vào sao lưu.
3. Đụng tới bài học thì chặn bài khóa bằng `LessonAccess.RequireOpenAsync`.
4. Lệnh gọi ở `src/api/`, trang ở `features/<môn>/<tính năng>/`, route ở `app/routes.tsx`, menu ở `app/subjects.ts`.
5. Thêm test ở `DevPath.UnitTests` hoặc `DevPath.IntegrationTests`, dòng endpoint ở [api.md](api.md).
6. Nháp trong trình duyệt: dùng `readOwn`/`writeOwn`/`removeOwn` ở `lib/own.ts`, đừng gọi `localStorage` trực tiếp.
