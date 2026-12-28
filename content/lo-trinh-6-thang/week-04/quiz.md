---
title: Test tuần 4: HTTP, API và .NET backend
---

## Method nào không idempotent theo quy ước HTTP?
- [x] POST
- [ ] GET
- [ ] PUT
- [ ] DELETE
> Gọi POST nhiều lần có thể tạo nhiều tài nguyên.

## Tạo tài nguyên thành công nên trả status nào?
- [x] 201 Created
- [ ] 200 OK kèm lỗi
- [ ] 204 Reset
- [ ] 302 Found
> 201 đi kèm header Location trỏ tới tài nguyên mới.

## 401 khác 403 thế nào?
- [x] 401 chưa xác thực, 403 đã xác thực nhưng không có quyền
- [ ] Ngược lại
- [ ] Cả hai là lỗi server
- [ ] 401 chỉ dành cho GET
> Xác thực trả lời "bạn là ai", phân quyền trả lời "bạn được làm gì".

## Lỗi validation của Web API nên trả theo định dạng chuẩn nào?
- [x] Problem Details (application/problem+json)
- [ ] HTML trang lỗi
- [ ] Chuỗi stack trace
- [ ] 200 kèm success=false
> Problem Details giúp client xử lý lỗi thống nhất.

## Vì sao không nên gọi .Result trên Task trong request?
- [x] Chặn thread, dễ cạn thread pool
- [ ] Làm mất kiểu trả về
- [ ] Task sẽ chạy lại
- [ ] Không biên dịch được
> Block thread đang chờ I/O làm giảm khả năng phục vụ.

## Service chứa DbContext nên đăng ký lifetime nào?
- [x] Scoped
- [ ] Singleton
- [ ] Static
- [ ] Transient dùng chung toàn app
> DbContext không an toàn đa luồng, sống theo từng request.

## Singleton nhận một service Scoped qua constructor gây ra gì?
- [x] Service scoped bị giữ sống suốt vòng đời app
- [ ] Không sao
- [ ] Tự chuyển thành transient
- [ ] Chỉ chậm khi khởi động
> Đây là lỗi captive dependency.

## Structured logging là gì?
- [x] Log kèm trường có tên, truy vấn được
- [ ] Log ghi vào file XML
- [ ] Log chỉ khi lỗi
- [ ] Log nối chuỗi
> Dùng template như "Cat {CatId}" thay vì nội suy chuỗi.

## HTTP "stateless" nghĩa là gì?
- [x] Server không tự nhớ request trước
- [ ] Server không được dùng database
- [ ] Response không bao giờ có header
- [ ] Mỗi kết nối chỉ gửi một request
> Trạng thái nằm ở token, cookie hoặc DB.

## Method nào dùng để sửa một phần của resource?
- [x] PATCH
- [ ] PUT
- [ ] POST
- [ ] HEAD
> PUT thay thế cả resource, PATCH sửa một phần.

## Request thiếu hoặc sai thông tin đăng nhập nên trả mã nào?
- [x] 401
- [ ] 403
- [ ] 404
- [ ] 409
> 401 là chưa xác thực, 403 là đã xác thực nhưng không có quyền.

## Tạo resource thành công nên trả gì?
- [x] 201 kèm header Location
- [ ] 200 kèm header Accept
- [ ] 204 kèm toàn bộ body
- [ ] 302 kèm header Cookie
> Location chỉ tới resource vừa tạo.

## Route nào đúng phong cách REST để lấy ảnh của một con mèo?
- [x] GET /cats/{id}/photos
- [ ] GET /getCatPhotos?id=1
- [ ] POST /cats/photos/get
- [ ] GET /photo-list-of-cat/{id}
> Dùng danh từ và quan hệ lồng nhau, động từ để method HTTP thể hiện.

## Vì sao API nên trả DTO thay vì entity của database?
- [x] Tránh lộ cột nội bộ và giữ contract ổn định
- [ ] DTO giúp truy vấn SQL chạy nhanh gấp đôi
- [ ] Entity không thể chuyển được sang JSON
- [ ] DTO tự động tạo index cho bảng
> Đổi schema không nên làm vỡ client.

## Lỗi ngoài dự kiến nên trả gì cho client?
- [x] 500 với thông điệp chung kèm traceId
- [ ] 500 kèm stack trace đầy đủ để client tự tìm chỗ lỗi
- [ ] 200 với body mô tả lỗi
- [ ] 400 kèm chuỗi kết nối DB
> Chi tiết chỉ ghi ở log server.

## ProblemDetails dùng để làm gì?
- [x] Chuẩn hóa định dạng phản hồi lỗi
- [ ] Ghi lại kế hoạch chạy truy vấn
- [ ] Kiểm tra quyền trước controller
- [ ] Nén nội dung response gửi đi
> Gồm type, title, status, detail và traceId.

## async/await giúp ích nhất cho loại việc nào?
- [x] Việc chờ I/O như DB hay mạng
- [ ] Vòng lặp tính toán nặng CPU
- [ ] Mã hóa video trong bộ nhớ
- [ ] Sắp xếp mảng rất lớn trên RAM
> Thread được trả về pool trong lúc chờ.

## Gọi .Result trên một Task trong request ASP.NET có rủi ro gì?
- [x] Chặn thread, dễ cạn thread pool
- [ ] Task bị chạy lại hai lần liền
- [ ] Kết quả luôn trả về null
- [ ] DbContext tự chuyển sang singleton
> Hãy async suốt chuỗi gọi.

## Lifetime Transient nghĩa là gì?
- [x] Mỗi lần yêu cầu tạo một instance mới
- [ ] Một instance cho mỗi HTTP request
- [ ] Một instance cho cả ứng dụng
- [ ] Một instance cho mỗi người dùng
> Scoped mới là theo request, Singleton là toàn app.

## Captive dependency là gì?
- [x] Singleton giữ tham chiếu tới service scoped
- [ ] Scoped dùng tới một service singleton
- [ ] Transient được tạo ra quá nhiều lần
- [ ] Hai service phụ thuộc vòng vào nhau
> Service scoped bị sống lâu và dùng chung giữa các request.

## Vì sao nên viết log "Order {OrderId}" thay vì nối chuỗi?
- [x] Giữ OrderId thành trường lọc được
- [ ] Log được mã hóa tự động
- [ ] Log không bao giờ bị mất
- [ ] Tự ẩn mọi dữ liệu nhạy cảm
> Đó là structured logging.

## Correlation ID dùng để làm gì?
- [x] Nối các dòng log của cùng một request
- [ ] Định danh người dùng khi đăng nhập
- [ ] Làm khóa chính cho bảng đơn hàng
- [ ] Chống request bị gửi giả mạo
> Trả cả trong response để tra cứu khi có lỗi.

## Secret như mật khẩu DB nên đặt ở đâu trên production?
- [x] Biến môi trường hoặc secret manager
- [ ] appsettings.json đã commit vào git
- [ ] Hằng số trong mã nguồn của service
- [ ] README của repository dự án
> Secret không được vào git.

## Một "vertical slice" là gì?
- [x] Một tính năng đi trọn từ API tới DB
- [ ] Toàn bộ tầng DB của cả hệ thống
- [ ] Một bảng được chia theo cột
- [ ] Một server thêm vào theo chiều dọc
> Gồm endpoint, validation, service, DB, lỗi và log.

## Xung đột trạng thái, ví dụ duyệt đơn đã được duyệt, nên trả mã nào?
- [x] 409
- [ ] 404
- [ ] 401
- [ ] 500
> 409 Conflict diễn tả xung đột với trạng thái hiện tại.

## Vì sao DELETE được coi là idempotent?
- [x] Gọi nhiều lần thì trạng thái cuối vẫn vậy
- [ ] Lần nào cũng phải trả đúng cùng mã
- [ ] DELETE không làm thay đổi dữ liệu
- [ ] DELETE luôn được trình duyệt cache lại
> Idempotent nói về tác động lên server.

## Đoạn code CPU-bound nặng được đổi thành async thì sao?
- [x] Không tự chạy nhanh hơn
- [ ] Nhanh gấp số core
- [ ] Không còn tốn CPU
- [ ] Tự chạy trên server khác
> async không tạo thêm sức tính toán.

## README tốt của dự án cần trả lời câu nào trước tiên?
- [x] Chạy và cấu hình dự án thế nào
- [ ] Lịch sử toàn bộ các commit ra sao
- [ ] Ai viết từng dòng trong mã nguồn
- [ ] Mọi truy vấn SQL đang chạy là gì
> Kèm quyết định kỹ thuật và lý do.
