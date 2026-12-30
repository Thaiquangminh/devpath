---
title: Test tuần 24: Capstone: hoàn thiện kiến trúc CatHub
---

## Capstone nên chốt phạm vi để làm gì?
- [x] Hoàn thành được và đo được
- [ ] Để khỏi phải viết test cho phần còn lại
- [ ] Để thêm được tính năng bất cứ lúc nào
- [ ] Để báo cáo trông gọn hơn khi nộp
> Phạm vi rõ kèm tiêu chí xong.

## Vertical slice là?
- [x] Một tính năng xuyên từ API tới DB
- [ ] Một lớp database được thiết kế đầy đủ
- [ ] Một giao diện hoàn chỉnh chưa có API
- [ ] Một module tách riêng theo chiều ngang
> Có thể chạy thử sớm.

## Migration nên được quản lý thế nào?
- [x] Theo phiên bản trong git
- [ ] Sửa tay trực tiếp trên database thật
- [ ] Lưu file SQL trong máy của trưởng nhóm
- [ ] Tạo lại database mỗi lần đổi lược đồ
> Dựng lại được môi trường.

## Sơ đồ kiến trúc tốt cần?
- [x] Thành phần, luồng dữ liệu, ranh giới
- [ ] Đầy đủ mọi class và phương thức
- [ ] Nhiều màu và biểu tượng công nghệ
- [ ] Danh sách phiên bản các thư viện
> Người mới đọc hiểu được.

## Pipeline deploy cần có gì khi lỗi?
- [x] Đường rollback
- [ ] Nút tắt toàn bộ hệ thống ngay
- [ ] Môi trường dev giống hệt của người viết
- [ ] Thêm người trực để sửa tay
> Rollback phải được thử trước.

## Thêm cache trong capstone cần kèm?
- [x] Cách invalidation và số đo trước sau
- [ ] TTL thật dài để giảm tải database
- [ ] Một Redis riêng cho mỗi instance
- [ ] Danh sách mọi query của hệ thống
> Cache không có lý do là nợ.

## Job nền cần theo dõi gì?
- [x] Độ sâu queue, lỗi, thời gian xử lý
- [ ] Số dòng code của từng handler
- [ ] Tên người đã đưa job vào hàng
- [ ] Dung lượng image của worker
> Job lỗi âm thầm rất khó thấy.

## Review capstone nên so với?
- [x] Yêu cầu và tiêu chí đã đặt
- [ ] Dự án mẫu phổ biến trên mạng
- [ ] Số tính năng của người làm khác
- [ ] Công nghệ mới nhất của năm đó
> Đối chiếu kết quả đo.

## Capstone thành công cần điều gì?
- [x] Phạm vi vừa đủ và hoàn chỉnh
- [ ] Dùng được càng nhiều công nghệ càng tốt
- [ ] Code dài và nhiều tầng trừu tượng
- [ ] Thêm tính năng tới phút cuối cùng
> Một lát cắt trọn vẹn đáng giá hơn.

## "Định nghĩa xong" tốt là gì?
- [x] Tiêu chí kiểm chứng được
- [ ] Cảm giác của người viết là đã ổn
- [ ] Số giờ đã bỏ ra cho tính năng đó
- [ ] Lời hứa sẽ sửa nốt sau demo
> Để không tranh cãi về "xong".

## Ý tưởng hay nhưng ngoài phạm vi nên xử lý sao?
- [x] Ghi vào backlog để sau
- [ ] Làm luôn kẻo quên mất ý đó
- [ ] Xóa đi vì không nằm trong kế hoạch
- [ ] Đổi phạm vi để nhét ý đó vào
> Giữ phạm vi mà không mất ý.

## Component diagram cần ghi gì trên mũi tên?
- [x] Giao thức, hướng, đồng bộ hay không
- [ ] Tên lập trình viên phụ trách
- [ ] Số dòng code của từng phía
- [ ] Ngày tạo ra hai thành phần
> Người đọc hiểu cách chúng nói chuyện.

## Ranh giới tin cậy (trust boundary) là gì?
- [x] Chỗ dữ liệu đi từ vùng ít tin sang tin hơn
- [ ] Chỗ hai service dùng chung một repo
- [ ] Tường lửa giữa hai máy chủ nội bộ
- [ ] Đường phân chia giữa các đội dev
> Nơi cần kiểm tra và xác thực.

## Migration nên chạy được trong hai tình huống nào?
- [x] Từ DB trống và trên dữ liệu có sẵn
- [ ] Trên máy dev và trên máy CI
- [ ] Vào giờ thấp điểm và giờ cao điểm
- [ ] Bằng tay và bằng công cụ GUI
> Cả hai đều xảy ra thật.

## Seed dữ liệu test nên làm thế nào?
- [x] Script tái lập được
- [ ] Nhập tay qua giao diện mỗi lần
- [ ] Chép dữ liệu người dùng thật về
- [ ] Để mỗi người tự tạo theo ý mình
> Kết quả đo và test mới so sánh được.

## Vì sao làm trọn một luồng thay vì nhiều luồng dở?
- [x] Lộ ra vấn đề tích hợp và dùng được
- [ ] Vì nhiều luồng dở thì khó đếm dòng code
- [ ] Vì database chỉ phục vụ được một luồng
- [ ] Để khỏi phải thiết kế các luồng sau
> Vertical slice chạy được từ đầu tới cuối.

## Hai admin cùng duyệt một đơn nhận nuôi, cần đảm bảo gì?
- [x] Chỉ một lần duyệt thành công
- [ ] Cả hai lần duyệt đều ghi thành công
- [ ] Admin thứ hai phải đăng nhập lại
- [ ] Đơn bị khóa tới khi hết phiên
> Dùng transaction, điều kiện trạng thái.

## Trước khi thêm cache nên hỏi câu nào đầu tiên?
- [x] Có số đo cho thấy đang cần không
- [ ] Redis hay bộ nhớ tiến trình tốt hơn
- [ ] Đặt TTL bao nhiêu giây thì hợp
- [ ] Cache ở tầng controller hay service
> Giải pháp đơn giản hơn có đủ không.

## Vì sao mỗi thành phần thêm vào đều có giá?
- [x] Thêm một thứ có thể hỏng và phải vận hành
- [ ] Vì mỗi thành phần đều phải trả phí bản quyền
- [ ] Vì sơ đồ sẽ không vẽ đủ chỗ
- [ ] Vì mỗi thành phần làm code dài gấp đôi
> Độ phức tạp là chi phí.

## Smoke test sau deploy kiểm gì?
- [x] Health ready và một luồng chính
- [ ] Toàn bộ unit test chạy lại trên server
- [ ] Tải chịu được ở mức cao nhất
- [ ] Màu sắc và bố cục trang chủ
> Phát hiện nhanh bản deploy hỏng.

## Để rollback nhanh cần chuẩn bị gì?
- [x] Giữ image trước và quy trình rõ
- [ ] Xóa image cũ ngay sau khi deploy
- [ ] Build lại từ nhánh chính khi cần
- [ ] Nhớ lại các lệnh đã gõ hôm trước
> Kèm migration tương thích.

## Migration trong pipeline nên chạy thế nào?
- [x] Một bước có kiểm soát
- [ ] Mỗi instance tự chạy lúc khởi động
- [ ] Chạy tay từ máy cá nhân khi nhớ ra
- [ ] Sau khi bản app mới đã nhận traffic
> Tránh nhiều tiến trình cùng đổi schema.

## Chạy dự án từ môi trường sạch chứng minh điều gì?
- [x] README và cấu hình đã đủ
- [ ] Code không còn lỗi nghiệp vụ nào
- [ ] Hiệu năng đủ cho production
- [ ] Test đã phủ hết các trường hợp
> Không phụ thuộc thứ có sẵn trên máy.

## Trước khi kết thúc capstone nên kiểm tra gì trên cloud?
- [x] Tài nguyên còn đang tính tiền
- [ ] Số dòng code đã viết được
- [ ] Phiên bản SDK mới nhất
- [ ] Tên miền còn đẹp hay không
> Dọn để khỏi phát sinh chi phí.

## Demo chạy ở máy, lên cloud lỗi cấu hình ở ngày cuối. Phòng từ đầu bằng?
- [x] Triển khai bộ khung ngay tuần đầu
- [ ] Demo bằng video quay sẵn ở máy
- [ ] Để phần cloud làm vào ngày chót
- [ ] Thêm người vào đội ở tuần cuối
> Đưa rủi ro môi trường lên sớm.

## Phạm vi phình dần vì "thêm chút nữa". Công cụ giữ?
- [x] Danh sách không làm đã chốt
- [ ] Một lịch làm thêm giờ cuối tuần
- [ ] Danh sách ý tưởng càng dài càng tốt
- [ ] Một công cụ quản lý task mới
> Ranh giới ghi ra thì dễ từ chối.

## Lát dọc đầu tiên "xong" khi nào?
- [x] Người dùng làm được trọn luồng trên môi trường thật
- [ ] Database đã đủ mọi bảng cần thiết
- [ ] API trả đúng khi gọi thử bằng Postman trên máy dev
- [ ] Code đã merge và build xanh
> Đi hết từ UI tới database.

## Test tích hợp xanh trên SQLite, lỗi trên PostgreSQL. Bài học?
- [x] Test trên đúng loại database sẽ chạy
- [ ] SQLite lỗi nên bỏ qua test đó
- [ ] Viết test bằng mock thay cho database
- [ ] Đổi production sang dùng SQLite
> Khác engine là khác hành vi.

## Thêm cột bắt buộc cho bảng đang có người dùng. Trình tự?
- [x] Thêm cho phép trống, điền dữ liệu, rồi siết
- [ ] Thêm cột `NOT NULL` ngay trong một lệnh
- [ ] Xóa bảng rồi tạo lại có thêm cột
- [ ] Siết ràng buộc trước, điền dữ liệu sau
> Mở rộng rồi thu hẹp.

## Secret của bên thanh toán nằm trong code frontend. Hậu quả?
- [x] Ai mở trình duyệt cũng lấy được
- [ ] Không sao vì code đã được nén lại
- [ ] Chỉ người đăng nhập mới đọc được
- [ ] Trình duyệt tự ẩn biến đó đi
> Mọi thứ gửi tới client là công khai.

## Sau demo muốn chứng minh năng lực với nhà tuyển dụng. Thứ có sức nặng?
- [x] Repo chạy được kèm quyết định và số đo
- [ ] Ảnh chụp danh sách công nghệ đã dùng
- [ ] Số commit trong tuần cuối cùng
- [ ] Bản kế hoạch dài nhiều tính năng
> Bằng chứng kiểm được.

## Không đủ thời gian làm cả test lẫn trang thống kê. Cắt gì?
- [x] Trang thống kê
- [ ] Test cho luồng chính
- [ ] Cả hai, rồi thêm tính năng khác
- [ ] Phần kiểm quyền của API
> Giữ thứ bảo vệ luồng chính.
