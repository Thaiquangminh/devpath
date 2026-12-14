# DevPath: app học theo lộ trình

React (frontend) · C# .NET 8 (backend) · PostgreSQL 16 (bài học và tiến độ học).

Bài học được upload ở trang **Quản lý bài học** (file .zip hoặc .md lẻ) và có hiệu lực ngay. Thư mục `content/` chỉ dùng để nạp lần đầu khi database chưa có bài nào.

## Chạy nhanh bằng Docker (chỉ cần Docker Desktop)

    docker compose --profile full up --build

Mở http://localhost:8080

## Chạy để sửa code

Cần: .NET SDK 8, Node 22 trở lên, Docker (cho Postgres).

1. Database: `docker compose up -d db`
2. Backend: `cd backend/DevPath.Api` rồi `dotnet run` (chạy ở http://localhost:5080)
3. Frontend (cửa sổ khác): `cd frontend`, `npm install`, `npm run dev`
4. Mở http://localhost:5173

### Dùng PostgreSQL đã cài sẵn thay cho Docker
Chạy trong psql bằng tài khoản quản trị:

    CREATE USER devpath PASSWORD 'devpath';
    CREATE DATABASE devpath OWNER devpath;

Sau đó đổi `Port=5433` thành cổng của bạn (thường là 5432) trong `backend/DevPath.Api/appsettings.json`. Bảng được tạo tự động khi backend chạy.

## Luật học
- Một ngày xong khi tick cả **Lý thuyết** và **Thực hành**. Chưa xong thì các bài sau bị khóa (server chặn, không chỉ ẩn trên giao diện).
- Hết 7 ngày có **test tuần**: 10 câu, đạt từ 70%.
- Sau mỗi 4 tuần có **test lớn**: 30 câu trộn của 4 tuần, đạt từ 70%, kèm phần thực hành tự chấm có đáp án.
- Sau tuần 26 có **test cuối khóa**: 40 câu.
- **Thi vượt**: đã học rồi thì thi test của tuần hiện tại, đạt từ 80% thì cả tuần được tính là xong.

## Cấu trúc

    content/            bài học mẫu (.md, .sql), nạp vào database ở lần chạy đầu
    backend/DevPath.Api API C#
      Controllers/      nhận request, trả response
      Application/      nghiệp vụ, mỗi mảng một thư mục (Topics, Days, Quizzes, Learning, Library)
      Models/           kiểu dữ liệu
      Data/             phân tích nội dung (Catalog) và truy vấn DB (Repository)
      DatabaseContext/  tạo bảng
      Exceptions/       lỗi nghiệp vụ và đổi thành mã HTTP
      Extensions/       phục vụ giao diện đã build
    frontend/           React + Vite
    docs/               định dạng nội dung, API

App dành cho một người dùng trên máy cá nhân: **không có đăng nhập**, đừng mở ra internet.

Làm lại từ đầu: `docker compose down -v` (xóa toàn bộ tiến độ và bài đã upload).
