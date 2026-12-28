# Miu: học lập trình và tiếng Anh cùng chú mèo Miu

React (frontend), C# .NET 8 (backend), PostgreSQL 16 (bài học và tiến độ học). Linh vật là Miu, một chú mèo cam: chào bạn ở trang chủ, mừng khi bạn làm đúng, buồn ngủ khi khuya mà chưa học. Tên trong mã nguồn vẫn là DevPath.

Bài học được upload ở trang **Bài học** (file .zip hoặc .md lẻ) và có hiệu lực ngay. Thư mục `content/` chỉ dùng để nạp lần đầu khi database chưa có bài nào.

## Chạy nhanh bằng Docker (chỉ cần Docker Desktop)

    docker compose --profile full up --build

Mở http://localhost:8080

## Chạy để sửa code

Cần: .NET SDK 8 trở lên, Node 22.18 trở lên, Docker (cho Postgres). Chi tiết, cấu hình và lỗi hay gặp: [docs/cai-dat.md](docs/cai-dat.md).

1. Database: `docker compose up -d db`
2. Backend: `cd backend/src/DevPath.Api` rồi `dotnet run` (chạy ở http://localhost:5080)
3. Frontend (cửa sổ khác): `cd frontend`, `npm install`, `npm run dev`
4. Mở http://localhost:5173
5. Chạy test: `cd backend` rồi `dotnet test`; `cd frontend` rồi `npm test`

### Dùng PostgreSQL đã cài sẵn thay cho Docker
Chạy trong psql bằng tài khoản quản trị:

    CREATE USER devpath PASSWORD 'devpath';
    CREATE DATABASE devpath OWNER devpath;

Sau đó đổi `Port=5433` thành cổng của bạn (thường là 5432) trong `backend/src/DevPath.Api/appsettings.json`. Bảng được tạo tự động khi backend chạy.

## Trợ lý Claude (tùy chọn)
Hỏi đáp, chấm bài tự luận và tạo thẻ tự động gọi API của Anthropic từ server; khóa không bao giờ gửi xuống trình duyệt. Không có khóa thì các nút này báo "chưa bật", mọi thứ khác vẫn chạy.

- Dùng Gemini (khóa miễn phí ở https://aistudio.google.com): dán khóa vào `backend/src/DevPath.Api/appsettings.Local.json` (file này không lên git) hoặc đặt `Gemini__ApiKey` (Docker: `GEMINI_API_KEY`). Có cả hai khóa thì dùng Claude.
- Hoặc tạo khóa ở https://console.anthropic.com rồi đặt biến môi trường `Anthropic__ApiKey` (Docker: `ANTHROPIC_API_KEY=... docker compose --profile full up`).
- Mô hình mặc định `claude-haiku-5-5` (nhanh, rẻ); đổi bằng `Anthropic__Model`. Mỗi lượt hỏi tính tiền theo lượng chữ gửi đi và nhận về.
- Mỗi người tối đa 60 lượt mỗi giờ (`Anthropic__PerHour`), cả server tối đa 500 lượt mỗi ngày (`Anthropic__PerDay`) để chi phí không vượt tầm kiểm soát. Chỉ hỏi được về bài đã mở khóa.
- Nội dung bài và bài làm chỉ được gửi tới Anthropic (hoặc Google nếu dùng khóa Gemini) khi bạn bấm hỏi hoặc chấm.

## Hai môn: Lập trình và Tiếng Anh

Bấm vào **Miu | tên môn** ở góc trên bên trái để đổi môn. Mỗi môn có menu, trang chủ và mục tiêu hằng ngày riêng.

Tiếng Anh (trình độ B1–B2):
- **Từ vựng**: hơn 90 bộ từ có sẵn (50 bộ TOEIC theo chủ đề, còn lại là giao tiếp), thêm từ riêng (Claude tra nghĩa theo ngữ cảnh), ôn theo lịch ngắt quãng, kiểm tra 3 kiểu (chọn nghĩa, nghe chọn từ, nghe rồi gõ đúng chính tả). Mỗi ngày có một "từ của ngày".
- **Ngữ pháp**: 19 chủ điểm người Việt hay sai (hiện tại hoàn thành, tương lai, câu điều kiện, bị động, mệnh đề quan hệ, câu tường thuật, động từ khuyết thiếu, V-ing/to V, mạo từ…), lý thuyết ngắn, ví dụ nghe được, 8 câu luyện chấm ngay có giải thích.
- **Đọc to**: đọc đoạn văn bằng micro, từ đọc sai gạch đỏ, bỏ sót gạch cam; chạm từ để nghe lại và lưu; câu hỏi đọc hiểu.
- **Nghe chép và nói theo**: nghe một câu rồi gõ lại đúng từng chữ, hoặc nói lại cả câu để chấm phát âm.
- **Nói chuyện với AI**: 6 tình huống (phỏng vấn IT, daily standup, quán cà phê, du lịch, tranh luận, tự do), sửa lỗi ngay dưới câu bạn nói, dịch, đọc to, chế độ rảnh tay; bấm **Tổng kết** để Miu chấm điểm và gợi ý từ nên học.
- **Thi thử**: 20 phút, 23 câu, 4 phần (từ vựng, ngữ pháp, đọc hiểu, nghe), mỗi lần một đề mới.
- **Luyện thi TOEIC**: đề 200 câu bấm giờ như thi thật (hoặc luyện riêng từng phần), giọng đọc của trình duyệt, điểm quy đổi thang 990 (ước tính), xem lại lời thoại và giải thích.
- **Luyện viết**: 14 tình huống (email, tin nhắn, đoạn văn), AI chỉ lỗi, gợi ý cách nói tự nhiên hơn và viết lại; có bài mẫu để tự so khi chưa có khóa AI.
- **Câu từng sai**: câu sai ở ngữ pháp, bài đọc, kiểm tra nhanh và TOEIC tự vào lịch ôn ngắt quãng.
- **Tiến bộ**: điểm từng kỹ năng, biểu đồ điểm thi, số từ đã thuộc, lịch học.

Hội thoại, tra nghĩa, tổng kết và chấm bài viết cần khóa Anthropic hoặc Gemini; phần còn lại chạy không cần. Thêm bộ từ, bài đọc, chủ điểm ngữ pháp, bộ câu nghe bằng cách sửa các file trong `content/english/` rồi khởi động lại server. Nhận giọng dùng Web Speech API: Chrome, Edge, Safari.

Khi luyện tập, Miu ló ra ở mép màn hình khen khi bạn trả lời đúng, động viên khi sai và nhảy mừng khi đúng liền 3, 5, 10 câu. Học liên tiếp nhiều ngày để mở đồ cho Miu (khăn quàng 3 ngày, kính 7 ngày, tai nghe 14 ngày, mũ tốt nghiệp 30 ngày, vương miện 60 ngày); chọn đồ trong **Cài đặt → Tủ đồ của Miu**.

Âm thanh đúng/sai, Miu cổ vũ và mục tiêu hằng ngày của từng môn chỉnh trong **Cài đặt**. Bản sao lưu (Cài đặt → Sao lưu) gồm cả từ vựng, điểm luyện tập và các lần thi thử tiếng Anh.

## Ứng dụng điện thoại
Web đã dùng tốt trên điện thoại (thanh điều hướng dưới đáy) và cài được như app (PWA). Muốn có app thật trên iOS/Android, xem [docs/mobile-app.md](docs/mobile-app.md).

## Tài khoản
- Mỗi người có tài khoản riêng (đăng ký bằng tên đăng nhập và mật khẩu); tiến độ, ghi chú, kết quả test tách riêng theo từng người.
- **Quản trị viên** được thêm, sửa, xóa và tải file bài học (file có đáp án test), và mở được mọi bài, không bị khóa theo thứ tự. Quyền này chỉ cấp bằng tay ở cột `users.is_admin` trong database, xem [docs/cai-dat.md](docs/cai-dat.md#cấp-quyền-quản-trị-viên).
- Người đăng ký đầu tiên nhận toàn bộ tiến độ có từ trước khi app có tài khoản.
- Phiên đăng nhập lưu bằng cookie 30 ngày. Đổi mật khẩu thì các thiết bị khác bị đăng xuất. Đăng nhập/đăng ký bị giới hạn 20 lần mỗi phút; sai mật khẩu 10 lần thì tên đó phải đợi 15 phút.
- Muốn đóng đăng ký: đặt `Auth__AllowRegister=false`.
- Nhiều người dùng chung một máy thì bài làm dở của ai người nấy thấy.

## Tính năng
- **Học hôm nay**: một buổi 10–15 phút gộp mọi thứ đến hạn ôn của cả hai môn (câu hỏi, thẻ, từ vựng, câu tiếng Anh từng sai).
- **Chạy SQL ngay trong bài**: PostgreSQL chạy trong trình duyệt với bộ TPC-H thu nhỏ, không cần cài gì (lần đầu tải khoảng 6 MB). Số dòng ít hơn bộ sf=1 mà đề ghi; bài cần hai phiên cùng lúc thì vẫn làm trên máy.
- **Phỏng vấn thử với AI**: 6 chủ đề, 3 cấp bậc, tiếng Việt hoặc tiếng Anh, gõ hoặc nói; cuối buổi có điểm và câu trả lời gợi ý.
- **Tìm kiếm** mọi bài học không cần gõ dấu (`Ctrl K` hoặc `/`), kiêm bảng lệnh.
- **Thống kê**: chuỗi ngày học, lịch học 12 tháng, mục tiêu mỗi ngày, điểm test, hoạt động gần đây, 14 **huy hiệu**.
- **Đua top**: bảng xếp hạng theo tuần, tháng, mọi lúc, tính từ điểm các bài test của cả hai môn.
- **Tài khoản**: ảnh đại diện, xác minh email, đăng nhập bằng email, quên mật khẩu, đăng xuất thiết bị khác.
- **Đồng hồ tập trung** (Pomodoro) ở thanh bên: chạy tiếp khi chuyển trang, báo khi hết giờ.
- **Ghi chú và đánh dấu**: ghi chú tự lưu trong từng bài, gom về một trang, lọc và xuất ra .md; ngôi sao để đánh dấu bài cần xem lại.
- **Ôn tập**: luyện lại câu hỏi đang sai, từng sai hoặc mọi câu đã học, xem đáp án ngay, không tính điểm.
- **Ôn tập ngắt quãng**: mỗi câu hỏi có hộp nhớ riêng, trả lời đúng thì lâu hơn mới gặp lại (1 đến 60 ngày), sai thì gặp lại ngay. Trang chủ nhắc số câu cần ôn hôm nay.
- **Học hiệu quả hơn** (bôi đen chữ trong bài lý thuyết để dùng):
  - **Tô sáng** 4 màu, lưu theo từng người, gom ở Ghi chú > Đoạn đã tô.
  - **Hỏi Claude** về đoạn đang chọn: "giải thích đơn giản hơn", "cho ví dụ khác" hoặc câu hỏi riêng; câu trả lời hiện dần và hỏi tiếp được (cần khóa API, xem bên dưới).
  - **Thẻ ghi nhớ**: bôi đen và bấm Tạo thẻ (Claude soạn giúp hoặc tự viết). Thẻ ôn theo lịch ngắt quãng ở trang Thẻ ghi nhớ.
  - **Chấm bài tự luận**: ở tab Thực hành, dán bài làm, Claude so với đáp án mẫu và nêu chỗ còn thiếu.
  - **Thi thử**: đề ngẫu nhiên từ các tuần đã học xong, đồng hồ đếm ngược, điểm theo từng tuần để thấy chỗ yếu, câu sai vào lịch ôn.
  - **Câu sai của tôi**: gom mọi câu từng sai ở mọi chủ đề (test, ôn tập, thi thử) để luyện riêng.
- **Thảo luận** dưới mỗi bài: mọi người dùng đã mở bài đó đều bình luận được; người viết hoặc quản trị viên xóa được.
- **Cộng đồng và tin nhắn**: tìm bạn học, theo dõi, nhắn tin riêng có báo ngay (đang gõ, đã xem, đang có mặt), chặn người làm phiền.
- **Nghe bài học** bằng giọng đọc có sẵn của trình duyệt, chỉnh được tốc độ; app **nhớ chỗ đang đọc** dở của từng bài.
- **Tốc độ học và ngày dự kiến xong** từng chủ đề; **pháo giấy** khi xong bài hoặc đạt test, **thông báo** khi nhận huy hiệu mới.
- **Cài app** lên máy hoặc điện thoại (PWA) ở Cài đặt, mở như một ứng dụng riêng.
- **Làm test**: bảng chuyển câu, đồng hồ, lịch sử các lần thi, bài làm dở được giữ khi tải lại trang (cả thi thử và TOEIC).
- **Đọc bài**: mục lục, thời gian đọc, nút chép code, chế độ tập trung, chỉnh cỡ chữ, in gọn.
- **Giao diện sáng/tối** (theo máy hoặc tự chọn), dùng tốt trên điện thoại.
- **Sao lưu/khôi phục** dữ liệu học ra file JSON (gồm cả lịch ôn câu hỏi và lịch sử thi thử); **học lại từ đầu** một chủ đề.
- **Phím tắt**: bấm `?` để xem.

## Luật học
- Một ngày xong khi tick cả **Lý thuyết** và **Thực hành**. Chưa xong thì các bài sau bị khóa (server chặn, không chỉ ẩn trên giao diện).
- Bài nào có **trắc nghiệm ngày** thì làm ngay dưới bài học, chấm điểm, đạt từ 70%, làm lại thoải mái. Không bắt buộc để mở bài sau; câu sai vào lịch ôn.
- Hết 7 ngày có **test tuần**: 20 câu, đạt từ 70%.
- Sau mỗi 4 tuần có **test lớn**: 50 câu trộn của 4 tuần, đạt từ 70%, kèm phần thực hành tự chấm có đáp án.
- Sau tuần 26 có **test cuối khóa**: 60 câu.
- **Thi vượt**: đã học rồi thì thi test của tuần hiện tại, đạt từ 80% thì cả tuần được tính là xong.

## Tài liệu

| File | Nội dung |
|---|---|
| [docs/cai-dat.md](docs/cai-dat.md) | cài đặt, cấu hình, đưa lên mạng, chạy test, lỗi hay gặp |
| [docs/cau-truc.md](docs/cau-truc.md) | thư mục, cách khóa bài và ra đề, bảng dữ liệu, cách thêm tính năng |
| [docs/api.md](docs/api.md) | mọi endpoint |
| [docs/noi-dung.md](docs/noi-dung.md) | định dạng bài học để upload |
| [docs/review.md](docs/review.md) | các giới hạn đã biết và phần chưa kiểm thử |
| [docs/mobile-app.md](docs/mobile-app.md) | ứng dụng iOS và Android |
| [CLAUDE.md](CLAUDE.md) | bản đồ code cho AI: sửa gì thì mở file nào |

App chạy HTTP thường. Nếu muốn mở cho người khác dùng qua mạng, hãy đặt sau một reverse proxy có HTTPS và bật `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true` (xem [docs/cai-dat.md](docs/cai-dat.md)), nếu không mật khẩu sẽ đi qua mạng ở dạng đọc được.

Làm lại từ đầu: `docker compose down -v` (xóa toàn bộ tiến độ và bài đã upload).
