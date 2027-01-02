---
title: Test tuần 11: Security và bảo vệ API
---

## Authorization trả lời câu hỏi gì?
- [x] Bạn được làm gì
- [ ] Bạn là ai
- [ ] Bạn đã làm gì
- [ ] Phiên của bạn còn hạn không
> Authentication xác định danh tính.

## Lỗi IDOR/BOLA là gì?
- [x] Đổi id trong URL đọc được dữ liệu người khác
- [ ] Trang lạ khiến trình duyệt gửi lệnh bằng cookie của bạn
- [ ] Input được ghép vào SQL và làm đổi câu lệnh
- [ ] Người thường tự nâng vai trò của mình thành admin
> Phải kiểm tra quyền sở hữu ở server.

## Cách chống SQL injection đúng?
- [x] Câu lệnh tham số hóa
- [ ] Ghép chuỗi sau khi đã thoát dấu nháy
- [ ] Chỉ cho ứng dụng quyền `SELECT`
- [ ] Kiểm tra input ở frontend
> Tham số tách dữ liệu khỏi câu lệnh.

## Secret nên để ở đâu trên production?
- [x] Secret manager
- [ ] File `.env` commit trong repo riêng
- [ ] Biến `ENV` ghi trong Dockerfile
- [ ] appsettings.Production.json trong image
> Có phân quyền và xoay vòng được.

## Mật khẩu nên lưu thế nào?
- [x] Hash chậm có salt (Argon2, bcrypt, PBKDF2)
- [ ] SHA-256 kèm salt riêng từng người
- [ ] Mã hóa AES với khóa để riêng
- [ ] SHA-512 lặp một lần, không salt
> Hash chậm làm dò mật khẩu tốn kém.

## CORS thực chất là gì?
- [x] Cơ chế để trình duyệt cho phép gọi khác origin
- [ ] Cơ chế để server từ chối request từ origin lạ
- [ ] Cơ chế xác thực bên gọi qua header Origin
- [ ] Cơ chế chặn trang lạ gửi mọi request ghi
> curl không bị CORS chặn.

## CSRF nguy hiểm khi nào?
- [x] Xác thực bằng cookie tự gửi kèm
- [ ] Xác thực bằng token trong header tự gắn
- [ ] Trang bị chèn script chạy cùng origin
- [ ] API cho mọi origin đọc nhưng không dùng cookie
> Chống bằng SameSite và anti-forgery token.

## Audit log nên ghi gì?
- [x] Ai làm gì, lúc nào, trên đối tượng nào
- [ ] Toàn bộ body của mọi request, gồm cả mật khẩu
- [ ] Chỉ thời gian chạy và mã lỗi của request
- [ ] Chỉ các hành động đã thực hiện thành công
> Không ghi dữ liệu nhạy cảm.

## Băm mật khẩu nên dùng thuật toán nào?
- [x] bcrypt hoặc argon2
- [ ] SHA-256 một vòng
- [ ] AES-256
- [ ] HMAC-SHA1
> Cần hàm băm chậm có salt.

## Server kiểm tra JWT bằng cách nào?
- [x] Kiểm chữ ký, exp, iss và aud
- [ ] Giải mã payload rồi kiểm `exp`
- [ ] Kiểm chữ ký theo `alg` ghi trong token
- [ ] Kiểm chữ ký là đủ, bỏ qua `aud`
> Payload chỉ mã hóa base64, ai cũng đọc được.

## Vì sao access token nên ngắn hạn?
- [x] JWT khó thu hồi trước khi hết hạn
- [ ] Token dài hạn làm mỗi request nặng hơn
- [ ] Chữ ký yếu dần theo thời gian sử dụng
- [ ] Refresh token không dùng được với token dài
> Kèm refresh token để cấp mới.

## OIDC bổ sung gì so với OAuth2?
- [x] Thông tin danh tính để đăng nhập
- [ ] Cơ chế cấp quyền theo scope cho API
- [ ] Cơ chế thu hồi access token tức thì
- [ ] Cơ chế mã hóa nội dung access token
> OAuth2 là ủy quyền, OIDC thêm xác thực.

## Ẩn nút "Xóa" trên frontend có đủ để chặn người không có quyền không?
- [x] Không, server phải tự kiểm tra
- [ ] Đủ, nếu route của trang cũng được ẩn
- [ ] Đủ, nếu vai trò được lưu trong JWT
- [ ] Đủ, khi CORS chỉ cho origin của app
> Ai cũng gọi thẳng API được.

## IDOR là lỗi gì?
- [x] Đổi id là truy cập được dữ liệu người khác
- [ ] Người thường gọi được chức năng của admin
- [ ] Client gửi thêm trường để đổi chủ sở hữu
- [ ] Trang lạ gửi lệnh bằng cookie nạn nhân
> Phải kiểm quyền sở hữu resource.

## "Deny by default" nghĩa là gì?
- [x] Không được cấp rõ thì từ chối
- [ ] Chặn những gì có trong danh sách cấm
- [ ] Cho đọc mặc định, chỉ chặn thao tác ghi
- [ ] Đã đăng nhập thì được, trừ trang admin
> Quyền tối thiểu.

## Lỡ commit API key lên Git thì việc quan trọng nhất là gì?
- [x] Xoay key, thu hồi key cũ
- [ ] Xóa key ở commit tiếp theo
- [ ] Viết lại lịch sử Git rồi force push
- [ ] Chuyển repository sang private
> Lịch sử Git vẫn giữ key.

## Ứng dụng chạy trên AWS nên lấy quyền đọc secret bằng gì?
- [x] IAM role gắn cho ứng dụng
- [ ] Access key đặt trong biến môi trường
- [ ] Access key lưu trong file cấu hình
- [ ] Tài khoản IAM dùng chung cho cả nhóm
> Role cấp credential tạm thời.

## Vì sao không đưa secret vào Docker image?
- [x] Ai lấy được image là đọc được
- [ ] Secret bị mất mỗi lần container khởi động lại
- [ ] Image có secret không đẩy lên registry được
- [ ] Secret chỉ lộ khi container đang chạy
> Layer giữ lại nội dung đã thêm.

## Cách chính để chống SQL injection là gì?
- [x] Câu lệnh tham số hóa
- [ ] Lọc từ khóa SQL khỏi input
- [ ] Thoát dấu nháy rồi ghép chuỗi
- [ ] Gọi stored procedure có ghép chuỗi
> Dữ liệu không bao giờ được hiểu là lệnh.

## Mass assignment xảy ra khi nào?
- [x] Bind body thẳng vào entity
- [ ] Nhận nhiều bản ghi trong một request
- [ ] Ghép tham số vào câu `UPDATE` bằng chuỗi
- [ ] Trả nguyên entity ra ngoài response
> Client có thể set cả IsAdmin, nên dùng DTO.

## Allow-list khác block-list thế nào?
- [x] Chỉ nhận cái đã định nghĩa là hợp lệ
- [ ] Chặn những giá trị xấu đã biết trước
- [ ] Nhận mọi giá trị rồi làm sạch ký tự lạ
- [ ] Cho qua mặc định, thêm vào khi bị tấn công
> Allow-list an toàn hơn vì không cần đoán hết kiểu tấn công.

## Cách chính chống XSS khi hiển thị dữ liệu người dùng là gì?
- [x] Encode theo ngữ cảnh khi xuất ra
- [ ] Lọc thẻ `<script>` lúc nhận dữ liệu vào
- [ ] Tham số hóa câu lệnh lưu dữ liệu
- [ ] Đặt cookie `SameSite=Strict`
> React escape mặc định, tránh chèn HTML thô.

## Origin gồm những phần nào?
- [x] Scheme, host và port
- [ ] Scheme, host và đường dẫn
- [ ] Tên miền gốc và mọi subdomain
- [ ] Địa chỉ IP, port và giao thức
> Khác một trong ba là khác origin.

## CORS được ai thực thi?
- [x] Trình duyệt
- [ ] Server đích của request
- [ ] API gateway phía trước
- [ ] Mọi HTTP client
> Vì vậy CORS không thay cho xác thực.

## Biện pháp nào chống CSRF?
- [x] SameSite cookie và token CSRF
- [ ] CORS chặn origin lạ đọc response
- [ ] Cờ `HttpOnly` cho cookie phiên
- [ ] Chỉ dùng HTTPS cho mọi request
> Chặn trang khác lợi dụng cookie của người dùng.

## Audit log tốt cần ghi gì?
- [x] Ai, làm gì, trên cái gì, khi nào, kết quả
- [ ] Ai, làm gì, kèm mật khẩu đã nhập
- [ ] Lỗi xảy ra, stack trace và thời gian
- [ ] Người xem trang, địa chỉ URL và trình duyệt
> Đủ để truy vết mà không lộ secret.

## Endpoint nào cần rate limit chặt nhất?
- [x] Đăng nhập và gửi OTP
- [ ] Danh sách mèo công khai
- [ ] Health check nội bộ
- [ ] Trang hồ sơ của chính mình
> Đó là mục tiêu dò mật khẩu và lạm dụng.

## Chữ R trong STRIDE (Repudiation) là gì?
- [x] Chối bỏ hành động đã làm
- [ ] Giả mạo danh tính người khác
- [ ] Từ chối phục vụ người dùng thật
- [ ] Lộ thông tin ngoài phạm vi
> Audit log giúp chống chối bỏ.

## Trang đăng ký trả "Email đã được dùng". Điều gì bị lộ và cách xử lý thường dùng?
- [ ] Số người dùng hệ thống; ẩn id tăng dần của tài khoản
- [x] Email có tài khoản; trả lời trung tính và báo qua mail
- [ ] Mật khẩu của email đó; bắt người dùng đặt lại ngay
- [ ] Không lộ gì vì người đăng ký tự biết email của mình
> Người đăng ký có thể đang gõ email của người khác.

## Đổi id đơn từ số sang UUID. Đánh giá?
- [ ] Chặn IDOR nếu UUID được sinh ở phía server
- [x] Khó đoán hơn nhưng vẫn phải kiểm quyền sở hữu
- [ ] Không tác dụng gì vì UUID đoán được theo thứ tự
- [ ] Đủ chặn IDOR vì không ai thử hết được UUID
> UUID vẫn lộ qua link, log, ảnh chụp.

## GitHub Actions cần quyền deploy lên AWS. Cách ít rủi ro nhất?
- [x] OIDC để nhận chứng chỉ tạm thời
- [ ] Access key mã hoá base64 trong file workflow
- [ ] Access key dài hạn lưu trong secret của repo
- [ ] Khoá đặt trong `.env` được commit riêng nhánh
> Không có khoá dài hạn thì không có gì để lộ. Base64 không phải mã hoá.

## Ghép đường dẫn từ tên file người dùng gửi. Kiểm tra nào đúng?
- [ ] Kiểm tra đuôi file là `.jpg` rồi mới ghép đường dẫn
- [x] Chuẩn hoá rồi kiểm nằm trong thư mục cho phép
- [ ] So tiền tố thư mục không có dấu gạch chéo cuối
- [ ] Từ chối chuỗi chứa `..` trước khi giải mã URL
> Lọc chuỗi trước khi chuẩn hoá dễ bị lách; tốt nhất server tự đặt tên.

## Ai đó "sửa" lỗi `AllowAnyOrigin` + `AllowCredentials` bằng cách phản chiếu mọi origin. Hậu quả?
- [ ] Chỉ các request `GET` công khai bị lộ dữ liệu
- [ ] Preflight thất bại nên mọi request đều bị chặn
- [ ] Không đổi vì trình duyệt tự chặn origin lạ
- [x] Trang lạ đọc được dữ liệu người đang đăng nhập
> Đây chính là điều ASP.NET Core cố ngăn.

## Nhiều instance, rate limiter trong bộ nhớ đặt 5 lần/phút cho đăng nhập. Thực tế?
- [x] Hạn mức tổng có thể gấp số instance
- [ ] Bộ đếm mất tác dụng khi có load balancer
- [ ] Hạn mức vẫn là 5 vì framework đồng bộ bộ đếm
- [ ] Mỗi instance cho ít hơn 5 để giữ đúng tổng
> Cần bộ đếm chung ở Redis, gateway hoặc WAF.

## JWT chứa số điện thoại người dùng. Vấn đề?
- [ ] Token không thể đặt hạn khi có dữ liệu riêng
- [x] Ai cầm token cũng giải mã đọc được
- [ ] Chữ ký làm số điện thoại bị cắt ngắn
- [ ] Kẻ xấu sửa được số mà chữ ký vẫn đúng
> JWT được ký, không được mã hoá.

## Có 30 mối đe doạ, đủ sức làm 5. Chọn thế nào?
- [ ] Theo thứ tự sáu chữ cái của STRIDE
- [ ] Theo thiệt hại, bỏ qua khả năng xảy ra
- [x] Theo khả năng xảy ra nhân với thiệt hại
- [ ] Theo mối nào sửa nhanh nhất thì làm trước
> Ước lượng thô nhưng buộc nhóm tranh luận và ưu tiên.

## 401 và 403 trong phân quyền?
- [ ] Hết hạn mức, và sai định dạng
- [ ] Lỗi server, và không tìm thấy
- [x] Chưa xác thực, và không đủ quyền
- [ ] Không đủ quyền, và chưa xác thực
> Hai câu hỏi khác nhau.

## Salt cần giữ bí mật không?
- [ ] Có, phải để trong biến môi trường
- [ ] Có, lộ salt là giải được mật khẩu
- [x] Không, nó chỉ cần riêng cho mỗi người
- [ ] Không, và dùng chung một salt cũng được
> Chống bảng tính sẵn.

## Kiểm JWT bỏ qua `exp`. Hậu quả?
- [ ] Người dùng bị thoát liên tục
- [ ] Token bị đổi nội dung
- [ ] Chữ ký không kiểm được
- [x] Token cũ dùng được mãi
> Phải kiểm hạn, issuer, audience.

## Dependency có lỗ hổng đã công bố. Thói quen nên có?
- [ ] Không bao giờ đổi phiên bản
- [x] Quét và cập nhật định kỳ
- [ ] Chỉ xem khi có sự cố
- [ ] Chép mã thư viện vào repo
> Gắn quét vào CI.

## HTTPS bảo vệ điều gì?
- [ ] Dữ liệu đã lưu trong database
- [ ] Kiểm quyền giữa người dùng
- [x] Dữ liệu trên đường truyền
- [ ] Chống SQL injection ở server
> Chỉ đoạn đường.

## Lỗi trả về có stack trace và chuỗi kết nối. Loại rủi ro?
- [ ] Chối bỏ hành động
- [ ] Giả mạo danh tính
- [ ] Từ chối dịch vụ
- [x] Lộ thông tin
> Information disclosure.

## Regex thảm họa trên đầu vào người dùng gây?
- [ ] Giả mạo token
- [ ] Lộ mật khẩu
- [ ] Sửa dữ liệu
- [x] Từ chối dịch vụ
> Đặt timeout cho regex.

## Service account dùng chung cho mọi dịch vụ. Vấn đề?
- [ ] Mật khẩu sẽ hết hạn nhanh gấp nhiều lần
- [ ] Ứng dụng không dùng được pool kết nối nữa
- [x] Không giới hạn và không truy được ai làm
- [ ] Database chỉ cho một kết nối mỗi tài khoản
> Mỗi dịch vụ một danh tính.
