---
title: Test tuần 3: Lỗ hổng web
---

## Cách chữa gốc của SQL injection là gì?
- [x] Truy vấn có tham số
- [ ] Lọc các từ khóa SQL ở đầu vào
- [ ] Ẩn thông báo lỗi của database
- [ ] Đặt WAF trước ứng dụng
> Tách lệnh khỏi dữ liệu; các cách khác chỉ là lớp phụ.

## Tên cột để sắp xếp do người dùng chọn thì xử lý thế nào?
- [x] Đối chiếu với danh sách cho phép
- [ ] Truyền làm tham số của câu lệnh
- [ ] Thoát dấu nháy trước khi ghép vào
- [ ] Giới hạn độ dài tên cột nhận vào
> Tên cột không phải là giá trị nên không tham số hóa được.

## HttpOnly bảo vệ được gì khi trang bị XSS?
- [x] Script không lấy được cookie, nhưng vẫn gọi API thay người dùng được
- [ ] Script không chạy được trên trang đó
- [ ] Script không gọi được API nào của trang vì không có cookie trong tay
- [ ] Không bảo vệ được gì, script vẫn đọc được cookie
> Trình duyệt tự gửi cookie kèm request của script.

## Nên bật CSP lần đầu theo cách nào?
- [x] Chế độ chỉ báo cáo, đọc báo cáo, sửa rồi mới bật thật
- [ ] Bật chặn ngay với `default-src 'self'`
- [ ] Bật trên môi trường thử rồi bỏ qua báo cáo
- [ ] Bật kèm `'unsafe-inline'` và `'unsafe-eval'` cho khỏi vỡ
> Tránh làm vỡ trang của người dùng.

## Phát biểu nào đúng về CORS?
- [x] Nó cho phép nguồn khác đọc phản hồi, không phải cơ chế phân quyền
- [ ] Nó chặn các công cụ ngoài trình duyệt gọi API khi không đúng nguồn
- [ ] Nó chặn request chéo trang không rời trình duyệt
- [ ] Nó thay được token chống CSRF cho form
> Quyền vẫn phải do server kiểm tra.

## Vì sao GET không được có tác dụng phụ?
- [x] SameSite=Lax vẫn gửi cookie khi bấm link
- [ ] Trình duyệt lưu đệm GET nên tác dụng bị lặp
- [ ] GET không gửi được header `Origin` cho server
- [ ] URL của GET quá ngắn để chứa token CSRF
> Một đường link là đủ để thực hiện hành động thay người dùng.

## Đổi số trong /api/orders/1001 xem được đơn của người khác là lỗi gì?
- [x] Phân quyền sai ở mức đối tượng (IDOR)
- [ ] Lỗi gán thừa trường (mass assignment)
- [ ] Lỗi giả mạo request chéo trang (CSRF)
- [ ] Lỗi xác thực phiên đăng nhập
> Đưa điều kiện sở hữu vào truy vấn.

## Vì sao phải kết nối tới đúng IP đã kiểm tra khi chống SSRF?
- [x] DNS có thể trả IP khác ở lần hỏi sau
- [ ] Vì HTTPS yêu cầu IP khớp chứng chỉ
- [ ] Vì tên miền nội bộ không có bản ghi DNS công khai
- [ ] Vì HttpClient không nhận tên miền đã kiểm
> Đó là tấn công DNS rebinding.

## Bình luận chứa script được lưu rồi chạy với mọi người xem, kể cả admin. Vì sao admin xem là nguy nhất?
- [x] Script gọi được API với quyền của admin
- [ ] Admin đọc bình luận nên script chạy lâu hơn
- [ ] Script lấy được mật khẩu admin đã băm
- [ ] CSP thường tắt cho tài khoản admin

> Script chạy trong phiên của người đang xem, có mọi quyền của người đó.

## `ExecuteSqlRaw($"DELETE FROM t WHERE id = {id}")` với `id` là chuỗi người dùng gửi. Đánh giá?
- [x] Dính injection, chuỗi được ghép trước khi chạy
- [ ] An toàn vì chuỗi `$"..."` được tách thành tham số
- [ ] An toàn nếu cột `id` trong database là kiểu số
- [ ] Lỗi biên dịch vì không nhận chuỗi nội suy

> Chỉ `ExecuteSql($"...")` mới đổi phần nội suy thành tham số. Bản `Raw` nhận một `string` đã ghép. Với `ExecuteSqlRaw` chuỗi đã ghép xong trước; bản tách tham số là `ExecuteSqlInterpolated`.

## Trang thanh toán nhúng script chat của bên thứ ba. Nếu nhà cung cấp đó bị chiếm thì sao?
- [x] Script đọc được cả ô nhập thẻ trên trang
- [ ] Chỉ khung chat bị sửa nội dung hiển thị
- [ ] Script bị cô lập nên không đọc được trang
- [ ] Chỉ cookie không `HttpOnly` bị lộ, ô nhập thì không

> Script nhúng trực tiếp có toàn quyền trên trang. Đừng đặt ở trang thanh toán.

## Form đổi email dùng cookie phiên, không có token CSRF, không `SameSite`, không kiểm `Origin`. Chuỗi hậu quả xấu nhất?
- [x] Trang lạ đổi email rồi đặt lại mật khẩu
- [ ] Trang lạ đọc được email hiện tại của nạn nhân
- [ ] Phiên nạn nhân hết hạn và phải đăng nhập lại
- [ ] Không sao vì trang lạ không đọc được phản hồi

> CSRF không đọc được phản hồi nhưng hành động vẫn xảy ra, và email là đường khôi phục tài khoản.

## `GET /api/invoices/{id}` chỉ có `[Authorize]`. Thiếu gì?
- [x] Kiểm tra hóa đơn thuộc về người đang gọi
- [ ] Giới hạn tốc độ cho endpoint đó
- [ ] Token CSRF cho request này
- [ ] Đổi `id` số sang UUID

> Đăng nhập chưa phải là được phép. Đưa điều kiện sở hữu vào truy vấn.

## Server nội bộ tải URL người dùng gửi để tạo bản xem trước. Lớp phòng thủ nào ở tầng mạng giúp nhất?
- [x] Cấm máy đó gọi vào mạng nội bộ
- [ ] Bắt URL phải dùng HTTPS
- [ ] Đặt WAF trước API nhận URL
- [ ] Mã hóa dữ liệu giữa các máy nội bộ

> Dù mã kiểm tra IP có sót, tường lửa vẫn không cho đi tới metadata hay Redis.

## Giải nén file zip người dùng gửi, một mục tên `../../app/appsettings.json`. Lỗi gì nếu không kiểm?
- [x] Zip slip, ghi đè file ngoài thư mục đích
- [ ] SSRF, khiến máy chủ gọi tới dịch vụ nội bộ
- [ ] Zip bomb làm đầy đĩa
- [ ] XSS lưu trữ qua tên file

> Kiểm đường dẫn đầy đủ của từng mục trước khi ghi.

## Vì sao đổi `<` thành `&lt;` không đủ khi dữ liệu nằm trong `href`?
- [x] `javascript:` không cần dấu `<` để chạy
- [ ] Trong `href` trình duyệt không giải mã `&lt;`
- [ ] Dấu `&` làm hỏng tham số của đường link
- [ ] Vì `href` chỉ nhận đường dẫn tương đối

> Mỗi ngữ cảnh một cách xử lý. Với URL phải kiểm giao thức `http` hoặc `https`.

## Kẻ xấu đặt trang bạn vào iframe trong suốt đè lên nút giả. Token CSRF có chặn được không?
- [x] Không, người dùng bấm trên chính trang thật
- [ ] Có, vì trang lạ không biết giá trị token
- [ ] Có, nếu token đổi sau mỗi request
- [ ] Không, vì iframe đọc được token rồi gửi kèm

> Clickjacking phải chặn bằng `frame-ancestors 'none'`. Trang trong iframe là trang thật, có sẵn token đúng.

## Tài khoản database của ứng dụng chỉ có quyền đọc ghi vài bảng. Lợi ích khi dính SQL injection?
- [x] Giới hạn những gì kẻ xấu đụng tới được
- [ ] Ngăn được hoàn toàn việc chèn lệnh
- [ ] Làm câu injection luôn báo lỗi cú pháp
- [ ] Mã hóa dữ liệu mà kẻ xấu đọc được

> Lớp thứ hai không chặn lỗi, chỉ giảm thiệt hại.

## API trả 403 cho hóa đơn của người khác và 404 cho hóa đơn không tồn tại. Lộ gì?
- [x] Mã hóa đơn nào đang tồn tại
- [ ] Nội dung của hóa đơn người khác
- [ ] Tên chủ sở hữu của hóa đơn
- [ ] Vai trò của người đang gọi

> Trả 404 cho cả hai trường hợp.

## Nhập CSV xuất từ dữ liệu khách vào Excel, ô tên là `=HYPERLINK(...)`. Phòng khi xuất?
- [x] Thêm dấu nháy đơn trước ô bắt đầu bằng `=`
- [ ] Bọc ô trong dấu nháy kép của CSV
- [ ] Đổi phân cách từ dấu phẩy sang chấm phẩy
- [ ] Mã hóa HTML nội dung các ô trước khi xuất

> Công thức là "lệnh" trong ngôn ngữ của bảng tính. Excel vẫn chạy công thức trong ô bọc nháy kép.

## Lớp nào chặn được XSS đã lưu khi một chỗ quên mã hóa?
- [x] CSP chặn script không có nonce
- [ ] CORS giới hạn origin được gọi
- [ ] `SameSite` trên cookie phiên
- [ ] HSTS ép dùng HTTPS

> Ba cái kia không điều khiển script nào được chạy trong trang.

## API JSON nhận `POST` từ form của trang lạ bằng `text/plain`. Chặn thế nào?
- [x] Đòi đúng `Content-Type` và header riêng
- [ ] Mở CORS cho đúng một origin
- [ ] Đặt `Cache-Control: no-store` cho phản hồi
- [ ] Trả lỗi bằng mã 200

> Form không đặt được header tùy chỉnh.

## Lỗi 500 trả về nguyên stack trace và câu SQL. Vấn đề?
- [x] Cho kẻ tấn công bản đồ hệ thống
- [ ] Làm phản hồi chậm thêm đáng kể
- [ ] Khiến trình duyệt chạy câu SQL đó
- [ ] Làm mất token chống CSRF

> Ghi chi tiết vào log, trả mã tra cứu cho người dùng.

## Endpoint cập nhật hồ sơ bind thẳng vào entity. Cách phòng mass assignment?
- [x] Nhận một DTO chỉ có trường được phép
- [ ] Kiểm tra JSON gửi lên có đúng cú pháp
- [ ] Đổi tên cột trong database
- [ ] Chỉ nhận request qua HTTPS

> Trường không khai trong DTO không thể bị gán.

## Người dùng đổi `userId` trong đường dẫn thì xem được hồ sơ khác. Sửa đúng?
- [x] Lấy danh tính từ phiên và kiểm quyền
- [ ] Đổi `userId` sang dạng UUID
- [ ] Đổi phương thức gọi từ GET sang POST
- [ ] Giới hạn số request mỗi phút

> UUID chỉ làm khó đoán.

## Vì sao nên kiểm quyền ở server cho từng đối tượng chứ không chỉ theo vai trò?
- [x] Cùng vai trò vẫn không được đụng đồ của nhau
- [ ] Vai trò thường bị người dùng sửa được từ trình duyệt
- [ ] Kiểm theo vai trò làm truy vấn chậm
- [ ] Vai trò không lưu được trong phiên

> `[Authorize]` chỉ nói "đã đăng nhập", không nói "của ai".

## `SameSite=Lax` và trang lạ gửi `POST` bằng form. Cookie có đi kèm không?
- [x] Không
- [ ] Có, vì là điều hướng trang
- [ ] Có, nếu form gửi qua HTTPS
- [ ] Chỉ khi người dùng bấm nút

> Lax chỉ gửi kèm khi điều hướng bằng phương thức an toàn.

## Ô tìm kiếm nhận chuỗi dài 1 MB rồi chạy regex phức tạp. Rủi ro?
- [x] ReDoS làm treo CPU
- [ ] SQL injection mù
- [ ] Lộ dữ liệu qua CORS
- [ ] Cố định phiên

> Giới hạn độ dài và đặt timeout cho regex.
