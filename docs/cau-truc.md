# Cấu trúc và cách hoạt động

Bảng "muốn sửa X thì mở file nào" nằm ở [CLAUDE.md](../CLAUDE.md). File này giải thích các phần ghép với nhau thế nào.

## Thư mục

    backend/DevPath.Api/      API C#, phục vụ luôn bản build của web
      Controllers/            nhận request, gọi service (tiếng Anh ở Controllers/English/)
      Application/<Mảng>/     nghiệp vụ, kèm Request/ và Response/
      Data/Repository/        SQL (Npgsql, không EF)
      Data/Catalog/           bài lập trình giữ trong bộ nhớ, nạp từ bảng content_files
      Data/English/           nội dung tiếng Anh giữ trong bộ nhớ, đọc từ content/english/
      Models/                 kiểu dữ liệu
      DatabaseContext/        tạo bảng khi khởi động
      Exceptions/, Extensions/  lỗi → mã HTTP; phục vụ web, chống CSRF, header bảo mật
    backend/DevPath.Tests/    test
      Unit/                   luật và cách tính điểm, dữ liệu trong bộ nhớ
      Integration/            gọi API thật với PostgreSQL tạm; RegressionTests = các lỗi cũ đã sửa
      Support/                chủ đề mẫu, repository giả, server test
    frontend/src/
      app/                    khung, menu, route, đăng nhập, tìm kiếm
      components/             thành phần dùng chung, Miu
      lib/                    gọi API, cài đặt, bài nháp, giọng nói, âm thanh
      features/tech|english|settings/   các trang theo môn
      styles/                 CSS (màu ở tokens.css)
    frontend/tests/           test chạy bằng node --test
    content/<chủ đề>/         bài lập trình gốc (định dạng: noi-dung.md)
    content/english/          từ vựng, bài đọc, ngữ pháp, nghe chép, đề TOEIC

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

Dùng chung cho câu hỏi, thẻ ghi nhớ và từ vựng (`Spaced.Next`): đúng thì ôn lại sau 1, 2, 4, 7, 15, 30, 60 ngày; sai thì về đầu và đến hạn ngay hôm nay. `review_cards.last_correct` giữ kết quả lần ôn cuối, để câu ôn lại đúng thì hết nằm trong "đang sai".

## Dữ liệu lưu trong trình duyệt

| Khóa localStorage | Chứa | Riêng từng tài khoản |
|---|---|---|
| `devpath:prefs`, `devpath:timer` | tùy chọn hiển thị, đồng hồ | không, theo máy |
| `devpath:u<id>:quiz:…`, `mock:…`, `en-test`, `toeic:…`, `essay:…`, `scroll:…` | bài đang làm dở, chỗ đang đọc | có (`lib/own.ts`) |
| `devpath:badges:<id>` | huy hiệu đã báo | có |

Bài nháp chỉ nằm trên máy đó, không có trong sao lưu. Đồng hồ thi thử chạy theo giờ thật: đóng trang rồi quay lại thì thời gian vẫn trôi, hết giờ thì mở lại là tự nộp.

## Bảng dữ liệu

Tạo ở `DatabaseContext/DatabaseInitializer.cs`. Không có migration: thêm bảng hoặc cột bằng lệnh `IF NOT EXISTS`.

| Bảng | Chứa | Có trong sao lưu |
|---|---|---|
| `users`, `data_protection_keys` | tài khoản; khóa ký cookie | không |
| `content_files` | file bài lập trình | không (quản trị viên tải ở trang Bài học) |
| `progress` | tick, ghi chú, đánh dấu từng ngày | có |
| `quiz_attempts` | các lần thi, đáp án đã chọn, câu sai | có |
| `activity` | nhật ký học lập trình: chuỗi ngày, thống kê, xếp hạng | có |
| `review_cards`, `mock_attempts` | lịch ôn câu hỏi; lịch sử thi thử | có |
| `cards`, `highlights` | thẻ ghi nhớ; đoạn tô sáng | có |
| `comments` | thảo luận dưới bài | không |
| `vocab_words`, `english_log`, `english_tests`, `toeic_attempts` | phần tiếng Anh | có |

## Thêm một tính năng

1. Bảng ở `DatabaseInitializer` → model → repository → service → controller → đăng ký ở `RegisterService`.
2. Bảng có `user_id`: xóa kèm ở `UserRepository.DeleteAsync`, ở `ResetTopicAsync` nếu thuộc một chủ đề, và thêm vào sao lưu.
3. Đụng tới bài học thì chặn bài khóa bằng `LessonAccess.RequireOpenAsync`.
4. Trang ở `features/<môn>/pages/`, route ở `app/routes.tsx`, menu ở `app/subjects.ts`.
5. Thêm test ở `Unit/` hoặc `Integration/`, dòng endpoint ở [api.md](api.md).
6. Nháp trong trình duyệt: dùng `readOwn`/`writeOwn`/`removeOwn` ở `lib/own.ts`, đừng gọi `localStorage` trực tiếp.
