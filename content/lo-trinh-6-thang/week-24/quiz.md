---
title: Test tuần 24: Capstone: hoàn thiện kiến trúc CatHub
---

## Capstone nên chốt phạm vi để làm gì?
- [x] Hoàn thành được và đo được
- [ ] Để khỏi phải viết test cho phần còn lại
- [ ] Để thêm được tính năng bất cứ lúc nào
- [ ] Để báo cáo trông gọn hơn khi nộp
> Phạm vi rõ kèm tiêu chí xong. Chốt phạm vi không miễn test, không mở cửa thêm tùy ý và không chỉ để đẹp báo cáo.

## Vertical slice là?
- [x] Một tính năng xuyên từ API tới DB
- [ ] Một lớp database được thiết kế đầy đủ
- [ ] Một giao diện hoàn chỉnh chưa có API
- [ ] Một module tách riêng theo chiều ngang
> Có thể chạy thử sớm. Một lớp, một giao diện hay một module ngang không cho chạy thử trọn luồng.

## Migration nên được quản lý thế nào?
- [x] Theo phiên bản trong git
- [ ] Sửa tay trực tiếp trên database thật
- [ ] Lưu file SQL trong máy của trưởng nhóm
- [ ] Tạo lại database mỗi lần đổi lược đồ
> Dựng lại được môi trường. Sửa tay, file trên một máy hay tạo lại database đều không lặp lại được an toàn.

## Sơ đồ kiến trúc tốt cần?
- [x] Thành phần, luồng dữ liệu, ranh giới
- [ ] Đầy đủ mọi class và phương thức
- [ ] Nhiều màu và biểu tượng công nghệ
- [ ] Danh sách phiên bản các thư viện
> Người mới đọc hiểu được. Mọi class, nhiều màu hay danh sách phiên bản làm rối mà không giải thích luồng.

## Pipeline deploy cần có gì khi lỗi?
- [x] Đường rollback
- [ ] Nút tắt toàn bộ hệ thống ngay
- [ ] Môi trường dev giống hệt của người viết
- [ ] Thêm người trực để sửa tay
> Rollback phải được thử trước. Tắt hệ thống, máy dev giống hệt hay thêm người trực không đưa về bản tốt.

## Thêm cache trong capstone cần kèm?
- [x] Cách invalidation và số đo trước sau
- [ ] TTL thật dài để giảm tải database
- [ ] Một Redis riêng cho mỗi instance
- [ ] Danh sách mọi query của hệ thống
> Cache không có lý do là nợ. TTL dài, Redis riêng hay danh sách query không cho biết cache đúng và có ích.

## Job nền cần theo dõi gì?
- [x] Độ sâu queue, lỗi, thời gian xử lý
- [ ] Số dòng code của từng handler
- [ ] Tên người đã đưa job vào hàng
- [ ] Dung lượng image của worker
> Job lỗi âm thầm rất khó thấy. Số dòng code, tên người hay cỡ image không cho thấy job đang hỏng.

## Review capstone nên so với?
- [x] Yêu cầu và tiêu chí đã đặt
- [ ] Dự án mẫu phổ biến trên mạng
- [ ] Số tính năng của người làm khác
- [ ] Công nghệ mới nhất của năm đó
> Đối chiếu kết quả đo. Dự án mẫu, số tính năng người khác hay công nghệ mới không phải mục tiêu của bạn.

## Capstone thành công cần điều gì?
- [x] Phạm vi vừa đủ và hoàn chỉnh
- [ ] Dùng được càng nhiều công nghệ càng tốt
- [ ] Code dài và nhiều tầng trừu tượng
- [ ] Thêm tính năng tới phút cuối cùng
> Một lát cắt trọn vẹn đáng giá hơn. Nhiều công nghệ, nhiều tầng hay thêm tới phút cuối dễ khiến không gì hoàn chỉnh.

## "Định nghĩa xong" tốt là gì?
- [x] Tiêu chí kiểm chứng được
- [ ] Cảm giác của người viết là đã ổn
- [ ] Số giờ đã bỏ ra cho tính năng đó
- [ ] Lời hứa sẽ sửa nốt sau demo
> Để không tranh cãi về "xong". Cảm giác, số giờ hay lời hứa không kiểm được.

## Ý tưởng hay nhưng ngoài phạm vi nên xử lý sao?
- [x] Ghi vào backlog để sau
- [ ] Làm luôn kẻo quên mất ý đó
- [ ] Xóa đi vì không nằm trong kế hoạch
- [ ] Đổi phạm vi để nhét ý đó vào
> Giữ phạm vi mà không mất ý. Làm luôn hay đổi phạm vi làm trễ, xóa thì mất ý.

## Component diagram cần ghi gì trên mũi tên?
- [x] Giao thức, hướng, đồng bộ hay không
- [ ] Tên lập trình viên phụ trách
- [ ] Số dòng code của từng phía
- [ ] Ngày tạo ra hai thành phần
> Người đọc hiểu cách chúng nói chuyện. Tên người, số dòng hay ngày tạo không mô tả tương tác.

## Ranh giới tin cậy (trust boundary) là gì?
- [x] Chỗ dữ liệu đi từ vùng ít tin sang tin hơn
- [ ] Chỗ hai service dùng chung một repo
- [ ] Tường lửa giữa hai máy chủ nội bộ
- [ ] Đường phân chia giữa các đội dev
> Nơi cần kiểm tra và xác thực. Chung repo, tường lửa nội bộ hay ranh giới đội không phải thay đổi mức tin cậy.

## Migration nên chạy được trong hai tình huống nào?
- [x] Từ DB trống và trên dữ liệu có sẵn
- [ ] Trên máy dev và trên máy CI
- [ ] Vào giờ thấp điểm và giờ cao điểm
- [ ] Bằng tay và bằng công cụ GUI
> Cả hai đều xảy ra thật. Nơi chạy, giờ chạy hay công cụ không phải hai tình huống dữ liệu cần kiểm.

## Seed dữ liệu test nên làm thế nào?
- [x] Script tái lập được
- [ ] Nhập tay qua giao diện mỗi lần
- [ ] Chép dữ liệu người dùng thật về
- [ ] Để mỗi người tự tạo theo ý mình
> Kết quả đo và test mới so sánh được. Nhập tay hay tự tạo không lặp lại được, chép dữ liệu thật thì lộ thông tin.

## Vì sao làm trọn một luồng thay vì nhiều luồng dở?
- [x] Lộ ra vấn đề tích hợp và dùng được
- [ ] Vì nhiều luồng dở thì khó đếm dòng code
- [ ] Vì database chỉ phục vụ được một luồng
- [ ] Để khỏi phải thiết kế các luồng sau
> Vertical slice chạy được từ đầu tới cuối. Số dòng code, giới hạn database hay việc bỏ thiết kế không phải lý do.

## Hai admin cùng duyệt một đơn nhận nuôi, cần đảm bảo gì?
- [x] Chỉ một lần duyệt thành công
- [ ] Cả hai lần duyệt đều ghi thành công
- [ ] Admin thứ hai phải đăng nhập lại
- [ ] Đơn bị khóa tới khi hết phiên
> Dùng transaction, điều kiện trạng thái. Cả hai cùng thành công là sai, đăng nhập lại hay khóa tới hết phiên không giải quyết.

## Trước khi thêm cache nên hỏi câu nào đầu tiên?
- [x] Có số đo cho thấy đang cần không
- [ ] Redis hay bộ nhớ tiến trình tốt hơn
- [ ] Đặt TTL bao nhiêu giây thì hợp
- [ ] Cache ở tầng controller hay service
> Giải pháp đơn giản hơn có đủ không. Chọn Redis, TTL hay tầng đặt chỉ đáng hỏi sau khi biết là cần.

## Vì sao mỗi thành phần thêm vào đều có giá?
- [x] Thêm một thứ có thể hỏng và phải vận hành
- [ ] Vì mỗi thành phần đều phải trả phí bản quyền
- [ ] Vì sơ đồ sẽ không vẽ đủ chỗ
- [ ] Vì mỗi thành phần làm code dài gấp đôi
> Độ phức tạp là chi phí. Không phải mọi thành phần đều có phí bản quyền, và sơ đồ hay độ dài code không phải giá chính.

## Smoke test sau deploy kiểm gì?
- [x] Health ready và một luồng chính
- [ ] Toàn bộ unit test chạy lại trên server
- [ ] Tải chịu được ở mức cao nhất
- [ ] Màu sắc và bố cục trang chủ
> Phát hiện nhanh bản deploy hỏng. Unit test, tải đỉnh hay bố cục không thuộc việc kiểm nhanh sau deploy.

## Để rollback nhanh cần chuẩn bị gì?
- [x] Giữ image trước và quy trình rõ
- [ ] Xóa image cũ ngay sau khi deploy
- [ ] Build lại từ nhánh chính khi cần
- [ ] Nhớ lại các lệnh đã gõ hôm trước
> Kèm migration tương thích. Xóa image cũ, build lại hay nhớ lệnh làm rollback chậm hoặc không được.

## Migration trong pipeline nên chạy thế nào?
- [x] Một bước có kiểm soát
- [ ] Mỗi instance tự chạy lúc khởi động
- [ ] Chạy tay từ máy cá nhân khi nhớ ra
- [ ] Sau khi bản app mới đã nhận traffic
> Tránh nhiều tiến trình cùng đổi schema. Tự chạy mỗi instance, chạy tay hay chạy sau khi nhận traffic đều dễ lỗi.

## Chạy dự án từ môi trường sạch chứng minh điều gì?
- [x] README và cấu hình đã đủ
- [ ] Code không còn lỗi nghiệp vụ nào
- [ ] Hiệu năng đủ cho production
- [ ] Test đã phủ hết các trường hợp
> Không phụ thuộc thứ có sẵn trên máy. Chạy được từ đầu chưa chứng minh hết lỗi, đủ nhanh hay đủ test.

## Trước khi kết thúc capstone nên kiểm tra gì trên cloud?
- [x] Tài nguyên còn đang tính tiền
- [ ] Số dòng code đã viết được
- [ ] Phiên bản SDK mới nhất
- [ ] Tên miền còn đẹp hay không
> Dọn để khỏi phát sinh chi phí. Số dòng code, phiên bản SDK và tên miền không làm phát sinh hóa đơn ngoài ý muốn.

## Demo chạy ở máy, lên cloud lỗi cấu hình ở ngày cuối. Phòng từ đầu bằng?
- [x] Triển khai bộ khung ngay tuần đầu
- [ ] Demo bằng video quay sẵn ở máy
- [ ] Để phần cloud làm vào ngày chót
- [ ] Thêm người vào đội ở tuần cuối
> Đưa rủi ro môi trường lên sớm. Video, để ngày chót hay thêm người muộn không lộ lỗi môi trường sớm.

## Phạm vi phình dần vì "thêm chút nữa". Công cụ giữ?
- [x] Danh sách không làm đã chốt
- [ ] Một lịch làm thêm giờ cuối tuần
- [ ] Danh sách ý tưởng càng dài càng tốt
- [ ] Một công cụ quản lý task mới
> Ranh giới ghi ra thì dễ từ chối. Làm thêm giờ, danh sách ý tưởng hay công cụ mới không tạo ra lời từ chối.

## Lát dọc đầu tiên "xong" khi nào?
- [x] Người dùng làm được trọn luồng trên môi trường thật
- [ ] Database đã đủ mọi bảng cần thiết
- [ ] API trả đúng khi gọi thử bằng Postman trên máy dev
- [ ] Code đã merge và build xanh
> Đi hết từ UI tới database. Đủ bảng, gọi thử trên máy dev hay build xanh chưa phải người dùng làm được việc.

## Test tích hợp xanh trên SQLite, lỗi trên PostgreSQL. Bài học?
- [x] Test trên đúng loại database sẽ chạy
- [ ] SQLite lỗi nên bỏ qua test đó
- [ ] Viết test bằng mock thay cho database
- [ ] Đổi production sang dùng SQLite
> Khác engine là khác hành vi. Bỏ test, mock hay đổi production sang SQLite đều né vấn đề.

## Thêm cột bắt buộc cho bảng đang có người dùng. Trình tự?
- [x] Thêm cho phép trống, điền dữ liệu, rồi siết
- [ ] Thêm cột `NOT NULL` ngay trong một lệnh
- [ ] Xóa bảng rồi tạo lại có thêm cột
- [ ] Siết ràng buộc trước, điền dữ liệu sau
> Mở rộng rồi thu hẹp. Thêm thẳng hay siết trước lỗi vì dòng cũ trống, xóa bảng thì mất dữ liệu.

## Secret của bên thanh toán nằm trong code frontend. Hậu quả?
- [x] Ai mở trình duyệt cũng lấy được
- [ ] Không sao vì code đã được nén lại
- [ ] Chỉ người đăng nhập mới đọc được
- [ ] Trình duyệt tự ẩn biến đó đi
> Mọi thứ gửi tới client là công khai. Nén code, đăng nhập hay trình duyệt đều không giấu được giá trị đã gửi xuống.

## Sau demo muốn chứng minh năng lực với nhà tuyển dụng. Thứ có sức nặng?
- [x] Repo chạy được kèm quyết định và số đo
- [ ] Ảnh chụp danh sách công nghệ đã dùng
- [ ] Số commit trong tuần cuối cùng
- [ ] Bản kế hoạch dài nhiều tính năng
> Bằng chứng kiểm được. Danh sách công nghệ, số commit hay kế hoạch không cho thấy làm được gì.

## Không đủ thời gian làm cả test lẫn trang thống kê. Cắt gì?
- [x] Trang thống kê
- [ ] Test cho luồng chính
- [ ] Cả hai, rồi thêm tính năng khác
- [ ] Phần kiểm quyền của API
> Giữ thứ bảo vệ luồng chính. Bỏ test hay kiểm quyền để luồng chính không được bảo vệ, và không nên thêm việc.

## Việc nào nên làm ở tuần đầu capstone?
- [ ] Chọn thêm nhiều loại database
- [x] Một luồng nhỏ chạy trên môi trường thật
- [ ] Tối ưu hiệu năng cho mọi endpoint ngay từ đầu
- [ ] Viết trang giới thiệu thật đẹp
> Lộ vấn đề triển khai sớm.

## Quy tắc "một mèo một đơn được duyệt" nên bảo đảm bằng?
- [ ] Lời nhắc trong tài liệu API
- [x] Ràng buộc duy nhất có điều kiện
- [ ] Kiểm tra ở giao diện người dùng
- [ ] Job quét sửa mỗi tuần
> Đúng cả khi có đồng thời.

## Pipeline tái lập được cần?
- [ ] Luôn lấy bản mới nhất của thư viện
- [ ] Bỏ lockfile cho gọn
- [x] Phiên bản phụ thuộc được khóa
- [ ] Build trên máy bất kỳ
> Cùng đầu vào cho cùng kết quả.

## Gửi email sau khi duyệt đơn nên?
- [ ] Gửi từ trình duyệt admin
- [ ] Bỏ qua nếu SMTP chậm
- [ ] Gọi ngay bên trong transaction duyệt
- [x] Đưa sang việc nền có thử lại
> Không để dịch vụ ngoài làm hỏng việc chính.

## ADR trong capstone giúp gì khi phỏng vấn?
- [ ] Thay cho việc phải demo
- [ ] Cho biết số giờ đã làm
- [ ] Chứng minh được mã của dự án không có lỗi
- [x] Kể được vì sao chọn và bỏ gì
> Người nghe quan tâm quyết định.

## Log, metric nên thêm lúc nào?
- [ ] Sau khi có sự cố đầu tiên
- [ ] Tuần cuối trước khi nộp
- [ ] Khi người dùng yêu cầu
- [x] Cùng lúc làm từng lát
> Để sau thường thành không làm.

## Demo nên chuẩn bị dữ liệu thế nào?
- [ ] Chép nguyên database đang dùng của công ty
- [ ] Dùng bảng trống cho nhanh
- [x] Seed lặp lại được, không dữ liệu thật
- [ ] Nhập tay ngay trước buổi demo
> Ổn định và an toàn.

## Còn lỗi mất dữ liệu và thiếu một tính năng phụ, còn một ngày. Ưu tiên?
- [ ] Thêm tính năng phụ đó
- [ ] Viết thêm sơ đồ
- [x] Sửa lỗi mất dữ liệu
- [ ] Đổi màu giao diện
> Độ đúng của dữ liệu đứng đầu.
