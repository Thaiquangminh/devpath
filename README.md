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

## Tài khoản
- Mỗi người có tài khoản riêng (đăng ký bằng tên đăng nhập và mật khẩu); tiến độ, ghi chú, kết quả test tách riêng theo từng người.
- **Người đăng ký đầu tiên là quản trị viên**: là người duy nhất được thêm, sửa, xóa bài học, và nhận toàn bộ tiến độ có từ trước khi app có tài khoản.
- Phiên đăng nhập lưu bằng cookie 30 ngày. Đổi mật khẩu thì các thiết bị khác bị đăng xuất. Đăng nhập/đăng ký bị giới hạn 20 lần mỗi phút.

## Tính năng
- **Tìm kiếm** mọi bài học không cần gõ dấu (`Ctrl K` hoặc `/`), kiêm bảng lệnh.
- **Thống kê**: chuỗi ngày học, lịch học 12 tháng, mục tiêu mỗi ngày, điểm test, hoạt động gần đây, 14 **huy hiệu**, **bảng xếp hạng** tuần giữa những người dùng.
- **Đồng hồ tập trung** (Pomodoro) ở thanh bên: chạy tiếp khi chuyển trang, báo khi hết giờ.
- **Ghi chú và đánh dấu**: ghi chú tự lưu trong từng bài, gom về một trang, lọc và xuất ra .md; ngôi sao để đánh dấu bài cần xem lại.
- **Ôn tập**: luyện lại câu hỏi đang sai, từng sai hoặc mọi câu đã học, xem đáp án ngay, không tính điểm.
- **Ôn tập ngắt quãng**: mỗi câu hỏi có hộp nhớ riêng, trả lời đúng thì lâu hơn mới gặp lại (1 đến 60 ngày), sai thì gặp lại ngay. Trang chủ nhắc số câu cần ôn hôm nay.
- **Thảo luận** dưới mỗi bài: mọi người dùng đã mở bài đó đều bình luận được; người viết hoặc quản trị viên xóa được.
- **Nghe bài học** bằng giọng đọc có sẵn của trình duyệt, chỉnh được tốc độ; app **nhớ chỗ đang đọc** dở của từng bài.
- **Tốc độ học và ngày dự kiến xong** từng chủ đề; **pháo giấy** khi xong bài hoặc đạt test, **thông báo** khi nhận huy hiệu mới.
- **Cài app** lên máy hoặc điện thoại (PWA) ở Cài đặt, mở như một ứng dụng riêng.
- **Làm test**: bảng chuyển câu, đồng hồ, lịch sử các lần thi, bài làm dở được giữ khi tải lại trang.
- **Đọc bài**: mục lục, thời gian đọc, nút chép code, chế độ tập trung, chỉnh cỡ chữ, in gọn.
- **Giao diện sáng/tối** (theo máy hoặc tự chọn), dùng tốt trên điện thoại.
- **Sao lưu/khôi phục** toàn bộ dữ liệu học ra file JSON; **học lại từ đầu** một chủ đề.
- **Phím tắt**: bấm `?` để xem.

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

App chạy HTTP thường. Nếu muốn mở cho người khác dùng qua mạng, hãy đặt sau một reverse proxy có HTTPS, nếu không mật khẩu sẽ đi qua mạng ở dạng đọc được.

Làm lại từ đầu: `docker compose down -v` (xóa toàn bộ tiến độ và bài đã upload).
