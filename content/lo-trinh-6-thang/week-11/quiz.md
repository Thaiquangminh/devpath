---
title: Test tuần 11: Security và bảo vệ API
---

## Authorization trả lời câu hỏi gì?
- [x] Bạn được làm gì
- [ ] Bạn là ai
- [ ] Mật khẩu có mạnh không
- [ ] Kết nối có mã hóa không
> Authentication xác định danh tính.

## Lỗi IDOR/BOLA là gì?
- [x] Đổi id trong URL đọc được dữ liệu người khác
- [ ] Sai CSS
- [ ] Hết RAM
- [ ] Lỗi index
> Phải kiểm tra quyền sở hữu ở server.

## Cách chống SQL injection đúng?
- [x] Câu lệnh tham số hóa
- [ ] Ghép chuỗi rồi lọc dấu nháy
- [ ] Ẩn lỗi
- [ ] Đổi tên bảng
> Tham số tách dữ liệu khỏi câu lệnh.

## Secret nên để ở đâu trên production?
- [x] Secret manager
- [ ] Trong git
- [ ] Trong image Docker
- [ ] Trong JavaScript frontend
> Có phân quyền và xoay vòng được.

## Mật khẩu nên lưu thế nào?
- [x] Hash chậm có salt (Argon2, bcrypt, PBKDF2)
- [ ] MD5
- [ ] Mã hóa hai chiều
- [ ] Dạng rõ
> Hash chậm làm dò mật khẩu tốn kém.

## CORS thực chất là gì?
- [x] Cơ chế để trình duyệt cho phép gọi khác origin
- [ ] Tường lửa cho mọi client
- [ ] Cách xác thực người dùng
- [ ] Chống SQL injection
> curl không bị CORS chặn.

## CSRF nguy hiểm khi nào?
- [x] Xác thực bằng cookie tự gửi kèm
- [ ] Dùng token trong header tự gắn
- [ ] API chỉ đọc file tĩnh
- [ ] Không có đăng nhập
> Chống bằng SameSite và anti-forgery token.

## Audit log nên ghi gì?
- [x] Ai làm gì, lúc nào, trên đối tượng nào
- [ ] Mật khẩu người dùng
- [ ] Toàn bộ số thẻ
- [ ] Chỉ lỗi biên dịch
> Không ghi dữ liệu nhạy cảm.

## Băm mật khẩu nên dùng thuật toán nào?
- [x] bcrypt hoặc argon2
- [ ] MD5 thuần không kèm salt
- [ ] SHA-1 một vòng cho nhanh
- [ ] Base64 để giải mã được
> Cần hàm băm chậm có salt.

## Server kiểm tra JWT bằng cách nào?
- [x] Kiểm chữ ký, exp, iss và aud
- [ ] Giải mã phần payload rồi tin luôn
- [ ] So độ dài token với token mẫu lưu sẵn
- [ ] Chỉ kiểm tra token có hai dấu chấm
> Payload chỉ mã hóa base64, ai cũng đọc được.

## Vì sao access token nên ngắn hạn?
- [x] JWT khó thu hồi trước khi hết hạn
- [ ] Token dài hạn làm database chậm đi
- [ ] Trình duyệt không lưu được token lâu
- [ ] Chữ ký số tự hỏng sau vài phút
> Kèm refresh token để cấp mới.

## OIDC bổ sung gì so với OAuth2?
- [x] Thông tin danh tính để đăng nhập
- [ ] Cơ chế băm mật khẩu ở database
- [ ] Tường lửa chặn tấn công từ chối dịch vụ
- [ ] Mã hóa toàn bộ dữ liệu khi lưu trữ
> OAuth2 là ủy quyền, OIDC thêm xác thực.

## Ẩn nút "Xóa" trên frontend có đủ để chặn người không có quyền không?
- [x] Không, server phải tự kiểm tra
- [ ] Đủ, vì người dùng không thấy được nút
- [ ] Đủ, nếu nút bị xóa khỏi DOM hẳn
- [ ] Đủ, khi frontend đã được nén mã
> Ai cũng gọi thẳng API được.

## IDOR là lỗi gì?
- [x] Đổi id là truy cập được dữ liệu người khác
- [ ] Chèn script vào trang của người dùng khác
- [ ] Ghép chuỗi input thẳng vào câu lệnh SQL
- [ ] Đoán mật khẩu bằng cách thử liên tục
> Phải kiểm quyền sở hữu resource.

## "Deny by default" nghĩa là gì?
- [x] Không được cấp rõ thì từ chối
- [ ] Cho phép tất cả rồi chặn dần khi có sự cố
- [ ] Mọi request đầu tiên đều phải thất bại
- [ ] Chỉ admin mới được đăng nhập hệ thống
> Quyền tối thiểu.

## Lỡ commit API key lên Git thì việc quan trọng nhất là gì?
- [x] Xoay key, thu hồi key cũ
- [ ] Xóa key trong commit tiếp theo là xong
- [ ] Đổi tên biến chứa key trong mã
- [ ] Chuyển repo sang thư mục khác
> Lịch sử Git vẫn giữ key.

## Ứng dụng chạy trên AWS nên lấy quyền đọc secret bằng gì?
- [x] IAM role gắn cho ứng dụng
- [ ] Access key viết cứng trong mã
- [ ] Mật khẩu root của tài khoản
- [ ] File credentials copy vào image
> Role cấp credential tạm thời.

## Vì sao không đưa secret vào Docker image?
- [x] Ai lấy được image là đọc được
- [ ] Image sẽ không build được nữa
- [ ] Docker tự xóa mọi chuỗi bí mật
- [ ] Secret làm container chạy chậm
> Layer giữ lại nội dung đã thêm.

## Cách chính để chống SQL injection là gì?
- [x] Câu lệnh tham số hóa
- [ ] Lọc bỏ từ SELECT khỏi mọi input
- [ ] Giới hạn input còn mười ký tự
- [ ] Ẩn thông báo lỗi của database
> Dữ liệu không bao giờ được hiểu là lệnh.

## Mass assignment xảy ra khi nào?
- [x] Bind body thẳng vào entity
- [ ] Chèn nhiều dòng trong một lệnh
- [ ] Gán cùng một role cho nhiều người
- [ ] Cập nhật hàng loạt bằng ExecuteUpdate
> Client có thể set cả IsAdmin, nên dùng DTO.

## Allow-list khác block-list thế nào?
- [x] Chỉ nhận cái đã định nghĩa là hợp lệ
- [ ] Chặn các giá trị xấu đã biết trước đó
- [ ] Nhận mọi thứ rồi ghi log để xem sau
- [ ] Chỉ áp dụng cho địa chỉ IP của admin
> Allow-list an toàn hơn vì không cần đoán hết kiểu tấn công.

## Cách chính chống XSS khi hiển thị dữ liệu người dùng là gì?
- [x] Encode theo ngữ cảnh khi xuất ra
- [ ] Tham số hóa mọi câu truy vấn SQL
- [ ] Bật nén gzip cho toàn bộ response
- [ ] Đổi mọi request từ POST sang GET
> React escape mặc định, tránh chèn HTML thô.

## Origin gồm những phần nào?
- [x] Scheme, host và port
- [ ] Host, đường dẫn và query
- [ ] Địa chỉ IP và tên trình duyệt
- [ ] Cookie, header và phần body
> Khác một trong ba là khác origin.

## CORS được ai thực thi?
- [x] Trình duyệt
- [ ] Database server
- [ ] Công cụ curl
- [ ] Hệ điều hành máy chủ
> Vì vậy CORS không thay cho xác thực.

## Biện pháp nào chống CSRF?
- [x] SameSite cookie và token CSRF
- [ ] Băm mật khẩu bằng argon2 có salt
- [ ] Tham số hóa mọi truy vấn database
- [ ] Đặt Access-Control-Allow-Origin là *
> Chặn trang khác lợi dụng cookie của người dùng.

## Audit log tốt cần ghi gì?
- [x] Ai, làm gì, trên cái gì, khi nào, kết quả
- [ ] Mật khẩu và token của từng lần đăng nhập
- [ ] Toàn bộ body của mọi request đi vào
- [ ] Chỉ thời điểm server khởi động lại
> Đủ để truy vết mà không lộ secret.

## Endpoint nào cần rate limit chặt nhất?
- [x] Đăng nhập và gửi OTP
- [ ] File CSS tĩnh trên CDN
- [ ] Health check nội bộ
- [ ] Trang giới thiệu công khai
> Đó là mục tiêu dò mật khẩu và lạm dụng.

## Chữ R trong STRIDE (Repudiation) là gì?
- [x] Chối bỏ hành động đã làm
- [ ] Giả mạo danh tính người khác
- [ ] Sửa trái phép dữ liệu đang truyền
- [ ] Leo thang quyền lên quản trị viên
> Audit log giúp chống chối bỏ.
