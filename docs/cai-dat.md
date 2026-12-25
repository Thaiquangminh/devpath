# Cài đặt và chạy

## Cần có

| Cách chạy | Cần |
|---|---|
| Chỉ dùng | Docker Desktop |
| Sửa code | .NET SDK 8 trở lên (kèm runtime 8), Node 22.18 trở lên, Docker (cho PostgreSQL) |

## 1. Chỉ dùng

    docker compose --profile full up --build

Mở http://localhost:8080. **Người đăng ký đầu tiên là quản trị viên.**

## 2. Sửa code

    docker compose up -d db                      # PostgreSQL ở cổng 5433
    cd backend/DevPath.Api && dotnet run         # API ở http://localhost:5080
    cd frontend && npm install && npm run dev    # mở http://localhost:5173

Bảng tạo tự động. Bài học trong `content/` chỉ được nạp khi database **chưa có bài nào**; sau đó thêm chủ đề bằng cách nén thư mục thành zip rồi upload ở trang Bài học. Riêng `content/english/` đọc lại mỗi lần khởi động server.

Không dùng Docker: tạo database rồi sửa `ConnectionStrings:Default` trong `backend/DevPath.Api/appsettings.json`.

    CREATE USER devpath PASSWORD 'devpath';
    CREATE DATABASE devpath OWNER devpath;

## 3. Cấu hình

Đặt bằng biến môi trường (`__` thay cho `:`) hoặc trong `backend/DevPath.Api/appsettings.Local.json` (không lên git, và **được ưu tiên hơn** biến môi trường).

| Khóa | Mặc định | Việc |
|---|---|---|
| `ConnectionStrings__Default` | localhost:5433 | kết nối PostgreSQL |
| `ContentDir` | `../../content` | thư mục bài học |
| `Urls` | `http://localhost:5080` | địa chỉ server lắng nghe |
| `Anthropic__ApiKey`, `Anthropic__Model` | trống, `claude-haiku-5-5` | trợ lý Claude |
| `Gemini__ApiKey`, `Gemini__Model` | trống, `gemini-3.5-flash-lite` | dùng khi không có khóa Anthropic |
| `Anthropic__PerHour` | 60 | số lượt hỏi AI mỗi giờ của một người (áp dụng cả khi dùng Gemini) |
| `Anthropic__PerDay` | 500 | số lượt hỏi AI mỗi ngày của **cả server**, mọi tài khoản cộng lại; 0 là không giới hạn. Đếm trong bộ nhớ nên khởi động lại là đếm từ đầu |
| `Auth__AllowRegister` | `true` | `false`: không ai tạo thêm tài khoản được (người đầu tiên vẫn đăng ký được) |
| `ASPNETCORE_FORWARDEDHEADERS_ENABLED` | tắt | đặt `true` khi đứng sau reverse proxy |

Ví dụ `appsettings.Local.json`: `{ "Gemini": { "ApiKey": "..." } }`. Với Docker, đặt `ANTHROPIC_API_KEY`, `GEMINI_API_KEY`, `AI_PER_DAY`, `ALLOW_REGISTER` trong file `.env` cạnh `docker-compose.yml`.

## 4. Đưa lên mạng

1. Dùng `Dockerfile` (gồm cả web và API) và một PostgreSQL. Đặt `Urls=http://0.0.0.0:8080` và `ConnectionStrings__Default`. Image không kèm `content/`: gắn thư mục đó vào và đặt `ContentDir`, thiếu thì phần tiếng Anh không có nội dung.
2. Đặt sau proxy có HTTPS và bật `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true`. Thiếu biến này thì cookie không có cờ `Secure`, không có HSTS và giới hạn đăng nhập tính chung cho mọi người. Đừng bật khi không có proxy.
3. Đăng ký tài khoản đầu tiên ngay, vì đó là quản trị viên.
4. Đủ người rồi thì đặt `Auth__AllowRegister=false`. Nếu để đăng ký mở, giữ `Anthropic__PerDay` ở mức bạn chịu được và đặt thêm hạn mức chi ở trang của nhà cung cấp AI.
5. Đọc [review.md](review.md) để biết các giới hạn còn lại.

Server tự gửi các header bảo mật (CSP, `nosniff`, chặn nhúng khung). CSP chỉ cho chạy mã của chính trang: muốn nhúng script, ảnh hay font từ nơi khác thì sửa `Extensions/SecurityHeadersExtensions.cs`.

### Nâng cấp từ bản cũ

Chạy bản mới là đủ: lần khởi động đầu tự thêm cột và đổi mã câu hỏi trong lịch sử thi sang mã mới, điểm cũ giữ nguyên. Nên sao lưu trước:

    docker compose exec db pg_dump -U devpath -Fc devpath > devpath.dump

Đã nâng cấp thì đừng chạy lại bản cũ trên cùng database: bản cũ không hiểu mã câu hỏi mới nên phần "câu sai" sẽ lệch.

## 5. Test

    cd backend/DevPath.Tests && dotnet test                       # tất cả
    dotnet test --filter "FullyQualifiedName~Unit"                # chỉ phần không cần database, dưới 1 giây
    dotnet test --filter "FullyQualifiedName~Integration"         # chỉ phần gọi API thật, khoảng 15 giây
    cd frontend && npm test                                       # chấm nghe chép, bài nháp, bộ nhớ đệm, tô sáng, TOEIC
    cd frontend && npx tsc --noEmit && npx vite build             # kiểu và bản build

Lỗi đã biết mà chưa sửa thì viết test với `[KnownBug("mã")]`: test bị bỏ qua, trừ khi chạy `DEVPATH_KNOWN_BUGS=1 dotnet test`. Hiện không có test nào như vậy.

Test tích hợp tự bật một PostgreSQL tạm bằng Docker rồi xóa đi, không đụng database đang dùng và không gọi AI thật. Không có Docker thì chúng tự bỏ qua, hoặc đặt `DEVPATH_TEST_DB` trỏ tới một database riêng (tên phải có chữ `test`, **sẽ bị xóa sạch**).

## Lỗi hay gặp

| Hiện tượng | Nguyên nhân |
|---|---|
| Backend báo không kết nối được cổng 5433 | chưa chạy `docker compose up -d db` |
| Sửa file trong `content/` mà bài không đổi | bài lập trình nằm trong database: upload lại ở trang Bài học |
| Lệnh ghi bằng curl trả 400 "Yêu cầu không hợp lệ" | thiếu header `X-DevPath: 1` |
| Nút hỏi AI báo chưa bật (503) | chưa đặt khóa, hoặc chưa khởi động lại backend |
| Đăng nhập báo "Sai mật khẩu quá nhiều lần" | sai 10 lần trong 15 phút; đợi hết 15 phút hoặc khởi động lại backend |
| Màn đăng nhập không có nút Đăng ký | `Auth__AllowRegister` đang là `false` |
| Micro không chạy | cần Chrome, Edge hoặc Safari, trên HTTPS hoặc localhost |

Làm lại từ đầu: `docker compose down -v` (**xóa toàn bộ** tài khoản, tiến độ và bài đã upload).
