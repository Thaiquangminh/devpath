---
title: Test tuần 4: HTTP, API và .NET backend
---

## Method nào không idempotent theo quy ước HTTP?
- [x] POST
- [ ] PUT
- [ ] DELETE
- [ ] HEAD
> Gọi POST nhiều lần có thể tạo nhiều tài nguyên.

## Tạo tài nguyên thành công nên trả status nào?
- [x] 201 Created
- [ ] 200 OK
- [ ] 202 Accepted
- [ ] 204 No Content
> 201 đi kèm header Location trỏ tới tài nguyên mới.

## 401 khác 403 thế nào?
- [x] 401 chưa xác thực, 403 đã xác thực nhưng không có quyền
- [ ] 401 đã xác thực nhưng thiếu quyền, 403 chưa xác thực
- [ ] 401 token sai chữ ký, 403 token đã hết hạn
- [ ] 401 tài nguyên bị ẩn, 403 tài nguyên không tồn tại
> Xác thực trả lời "bạn là ai", phân quyền trả lời "bạn được làm gì".

## Lỗi validation của Web API nên trả theo định dạng chuẩn nào?
- [x] Problem Details (application/problem+json)
- [ ] OAuth error response (application/json)
- [ ] ModelState trả nguyên dạng từ điển
- [ ] 200 kèm trường success=false
> Problem Details giúp client xử lý lỗi thống nhất.

## Vì sao không nên gọi .Result trên Task trong request?
- [x] Chặn thread, dễ cạn thread pool
- [ ] Nó làm exception của Task bị nuốt mất
- [ ] Nó làm Task chạy lại từ đầu trên thread khác
- [ ] Nó hủy CancellationToken của request
> Block thread đang chờ I/O làm giảm khả năng phục vụ.

## Service chứa DbContext nên đăng ký lifetime nào?
- [x] Scoped
- [ ] Singleton
- [ ] Transient
- [ ] Pooled Singleton
> DbContext không an toàn đa luồng, sống theo từng request.

## Singleton nhận một service Scoped qua constructor gây ra gì?
- [x] Service scoped bị giữ sống suốt vòng đời app
- [ ] Mỗi request vẫn nhận một service scoped mới
- [ ] Service scoped bị hủy cùng request đầu rồi được tạo lại
- [ ] Singleton tự bị hạ xuống lifetime scoped
> Đây là lỗi captive dependency.

## Structured logging là gì?
- [x] Log kèm trường có tên, truy vấn được
- [ ] Log dạng chuỗi có định dạng thời gian thống nhất
- [ ] Log được gom theo mức độ vào các file riêng
- [ ] Log ghi kèm stack trace đầy đủ cho mọi dòng
> Dùng template như "Cat {CatId}" thay vì nội suy chuỗi.

## HTTP "stateless" nghĩa là gì?
- [x] Server không tự nhớ request trước
- [ ] Server không được lưu dữ liệu nào giữa các request
- [ ] Mỗi request phải mở một kết nối TCP mới
- [ ] Client không được gửi cookie kèm request
> Trạng thái nằm ở token, cookie hoặc DB.

## Method nào dùng để sửa một phần của resource?
- [x] PATCH
- [ ] PUT
- [ ] POST
- [ ] OPTIONS
> PUT thay thế cả resource, PATCH sửa một phần.

## Request thiếu hoặc sai thông tin đăng nhập nên trả mã nào?
- [x] 401
- [ ] 403
- [ ] 400
- [ ] 407
> 401 là chưa xác thực, 403 là đã xác thực nhưng không có quyền.

## Tạo resource thành công nên trả gì?
- [x] 201 kèm header Location
- [ ] 200 kèm header Location
- [ ] 202 kèm header Retry-After
- [ ] 204 không kèm body
> Location chỉ tới resource vừa tạo.

## Route nào đúng phong cách REST để lấy ảnh của một con mèo?
- [x] GET /cats/{id}/photos
- [ ] GET /cats/photos?action=get&catId={id}
- [ ] POST /cats/{id}/getPhotos
- [ ] GET /photos/getByCat/{id}
> Dùng danh từ và quan hệ lồng nhau, động từ để method HTTP thể hiện.

## Vì sao API nên trả DTO thay vì entity của database?
- [x] Tránh lộ cột nội bộ và giữ contract ổn định
- [ ] DTO giúp EF tự bỏ change tracking khi ghi
- [ ] Entity có quan hệ nên không thể chuyển sang JSON
- [ ] DTO thay được việc kiểm tra quyền trên từng dòng
> Đổi schema không nên làm vỡ client.

## Lỗi ngoài dự kiến nên trả gì cho client?
- [x] 500 với thông điệp chung kèm traceId
- [ ] 500 kèm message của exception để client tự sửa
- [ ] 400 kèm thông điệp chung và traceId
- [ ] 200 kèm mã lỗi nội bộ trong body
> Chi tiết chỉ ghi ở log server.

## ProblemDetails dùng để làm gì?
- [x] Chuẩn hóa định dạng phản hồi lỗi
- [ ] Chuẩn hóa cách kiểm tra dữ liệu đầu vào
- [ ] Gom exception để ghi vào log có cấu trúc
- [ ] Định nghĩa danh sách status code riêng của app
> Gồm type, title, status, detail và traceId.

## async/await giúp ích nhất cho loại việc nào?
- [x] Việc chờ I/O như DB hay mạng
- [ ] Việc tính toán nặng trên CPU
- [ ] Việc nén ảnh ngay trong bộ nhớ
- [ ] Việc sắp xếp danh sách lớn trên RAM
> Thread được trả về pool trong lúc chờ.

## Gọi .Result trên một Task trong request ASP.NET có rủi ro gì?
- [x] Chặn thread, dễ cạn thread pool
- [ ] Exception bị nuốt nên request trả 200 rỗng
- [ ] Truy vấn bị gửi lại lần nữa tới database
- [ ] DbContext bị dispose trước khi có kết quả
> Hãy async suốt chuỗi gọi.

## Lifetime Transient nghĩa là gì?
- [x] Mỗi lần yêu cầu tạo một instance mới
- [ ] Mỗi HTTP request có một instance
- [ ] Mỗi class tiêm vào dùng chung theo request
- [ ] Cả ứng dụng có một instance
> Scoped mới là theo request, Singleton là toàn app.

## Captive dependency là gì?
- [x] Singleton giữ tham chiếu tới service scoped
- [ ] Scoped dùng một service singleton bên trong
- [ ] Transient được tiêm vào một service scoped
- [ ] Hai service scoped phụ thuộc vòng vào nhau
> Service scoped bị sống lâu và dùng chung giữa các request.

## Vì sao nên viết log "Order {OrderId}" thay vì nối chuỗi?
- [x] Giữ OrderId thành trường lọc được
- [ ] Chuỗi mẫu được biên dịch sẵn nên log luôn được ghi
- [ ] OrderId tự được ẩn khi log gửi ra ngoài
- [ ] Log được gom theo thứ tự OrderId tăng dần
> Đó là structured logging.

## Correlation ID dùng để làm gì?
- [x] Nối các dòng log của cùng một request
- [ ] Chống gửi trùng cùng một thao tác ghi
- [ ] Xác định người dùng nào đang gọi API
- [ ] Đánh số thứ tự các request theo thời gian
> Trả cả trong response để tra cứu khi có lỗi.

## Secret như mật khẩu DB nên đặt ở đâu trên production?
- [x] Biến môi trường hoặc secret manager
- [ ] appsettings.Production.json commit trong repo
- [ ] Hằng số trong mã nguồn đã biên dịch
- [ ] Biến ENV ghi cứng trong Dockerfile
> Secret không được vào git.

## Một "vertical slice" là gì?
- [x] Một tính năng đi trọn từ API tới DB
- [ ] Một tầng được hoàn thiện cho mọi tính năng
- [ ] Một module tách thành service triển khai riêng
- [ ] Một lát dữ liệu được chia sang server khác
> Gồm endpoint, validation, service, DB, lỗi và log.

## Xung đột trạng thái, ví dụ duyệt đơn đã được duyệt, nên trả mã nào?
- [x] 409
- [ ] 400
- [ ] 403
- [ ] 422
> 409 Conflict diễn tả xung đột với trạng thái hiện tại.

## Vì sao DELETE được coi là idempotent?
- [x] Gọi nhiều lần thì trạng thái cuối vẫn vậy
- [ ] Lần gọi nào cũng phải trả cùng status code
- [ ] DELETE chỉ đánh dấu nên dữ liệu không đổi
- [ ] Server tự bỏ qua request DELETE thứ hai
> Idempotent nói về tác động lên server.

## Đoạn code CPU-bound nặng được đổi thành async thì sao?
- [x] Không tự chạy nhanh hơn
- [ ] Chạy nhanh hơn vì được chia ra nhiều core
- [ ] Không còn chiếm thread trong lúc tính
- [ ] Trả response trước khi tính xong
> async không tạo thêm sức tính toán.

## README tốt của dự án cần trả lời câu nào trước tiên?
- [x] Chạy và cấu hình dự án thế nào
- [ ] Kiến trúc từng lớp được thiết kế ra sao
- [ ] Các quyết định kỹ thuật đã được đổi thế nào
- [ ] Danh sách đầy đủ endpoint và schema bảng
> Kèm quyết định kỹ thuật và lý do.

## `GET /cats/99` và `GET /khong-co` đều trả 404. Phân biệt bằng gì?
- [ ] Thời gian phản hồi của hai request
- [x] Log có chạy tới endpoint hay không
- [ ] Header `Cache-Control` của response
- [ ] Giá trị `Content-Length` bằng không
> Route không tồn tại thì không có endpoint nào được thực thi.

## Tạo đơn thành công qua `POST`. Response nên gồm?
- [x] 201 kèm header `Location`
- [ ] 200 kèm header `ETag`
- [ ] 204 kèm header `Location`
- [ ] 202 kèm header `Retry-After`
> 201 báo đã tạo và chỉ ra địa chỉ tài nguyên mới.

## Danh sách đơn có thể lớn tùy ý. Contract cần quy định gì ngay từ đầu?
- [x] Phân trang với giới hạn số dòng tối đa
- [ ] Nén response để trả được cả danh sách
- [ ] Cho client tự truyền `limit` không giới hạn
- [ ] Stream toàn bộ danh sách trong một response
> Không trả toàn bộ danh sách có thể phình to.

## Lỗi "mèo đã có người nhận" khi nộp đơn thuộc loại nào?
- [ ] Lỗi hệ thống, trả 500
- [x] Lỗi nghiệp vụ, trả 409
- [ ] Lỗi xác thực dữ liệu, trả 400
- [ ] Lỗi phân quyền, trả 403
> Đây là tình huống dự kiến được, phụ thuộc trạng thái hiện tại.

## Endpoint gọi `.Result` trên truy vấn. Dưới tải cao dễ thấy gì?
- [ ] CPU 100% và thread pool tăng liên tục
- [ ] Deadlock cố định ở mọi request đầu tiên
- [x] Độ trễ tăng vọt dù CPU còn rảnh
- [ ] Connection pool rảnh còn database quá tải
> Chặn luồng làm thread pool cạn trong khi CPU không bận.

## Máy lập trình viên báo "Cannot consume scoped service from singleton". Ý nghĩa?
- [ ] Service scoped chưa được đăng ký vào container
- [ ] Hai singleton đang cùng dùng một scope
- [x] Vòng đời dài đang giữ vòng đời ngắn
- [ ] Request kết thúc trước khi service được tạo
> Đó là captive dependency; đừng tắt kiểm tra, hãy sửa vòng đời.

## Log production đầy giá trị tham số SQL gồm cả email. Nghi cấu hình nào?
- [ ] `LogLevel` của ASP.NET Core
- [x] `EnableSensitiveDataLogging`
- [ ] `EnableDetailedErrors`
- [ ] `UseDeveloperExceptionPage`
> Tùy chọn này ghi giá trị tham số, chỉ nên bật khi phát triển.

## Người dùng báo lỗi kèm mã truy vết. Để tìm được mọi dòng log của request đó cần gì?
- [x] Mã được đưa vào log scope từ đầu pipeline
- [ ] Mã được trả trong header response ở cuối pipeline
- [ ] Mã được ghi vào dòng log của exception handler
- [ ] Mã được lưu trong biến static của middleware
> Scope đặt sớm thì mọi dòng, kể cả dòng lỗi, đều mang cùng mã.

## Client gửi `Accept: application/xml`, API chỉ có JSON và muốn từ chối rõ. Mã?
- [ ] 400
- [x] 406
- [ ] 404
- [ ] 415
> 415 là khi định dạng gửi lên không hỗ trợ.

## `POST` tạo đơn, mạng đứt trước khi có phản hồi. Để gửi lại an toàn cần?
- [x] Khóa idempotency kèm request
- [ ] Tăng thời gian chờ ở client
- [ ] Kiểm trùng ở giao diện web
- [ ] Đổi phương thức sang `GET`
> `POST` không tự idempotent.

## Singleton dùng `Dictionary` thường làm cache cho mọi request. Vấn đề?
- [x] Không an toàn khi ghi đồng thời
- [ ] Không chứa được khóa kiểu chuỗi
- [ ] Bị xóa sạch sau mỗi request mới
- [ ] Container không cho đăng ký nó
> Dùng `ConcurrentDictionary`.

## Route `/getAllCats`, `/createCat`. Góp ý?
- [x] Danh từ cho tài nguyên, phương thức nói hành động
- [ ] Thêm tên bảng database vào trong đường dẫn
- [ ] Viết hoa chữ đầu mỗi từ để dễ đọc hơn
- [ ] Đổi hết sang phương thức `POST` cho thống nhất một kiểu
> `GET /cats`, `POST /cats`.

## Đọc toàn bộ tệp 1 GB vào `byte[]` rồi trả. Nên đổi thế nào?
- [x] Truyền theo luồng từng phần
- [ ] Nén trong bộ nhớ trước khi gửi
- [ ] Tăng số luồng của thread pool
- [ ] Chia cho hai instance đọc
> Bộ nhớ không phình theo kích thước tệp và số người tải.

## Biến môi trường `Jwt__Key` tương ứng khóa nào?
- [ ] `JwtKey`
- [ ] `Jwt.Key`
- [ ] `Jwt_Key`
- [x] `Jwt:Key`
> Hai gạch dưới thay cho dấu hai chấm.

## Thread pool bị cạn biểu hiện ra sao?
- [ ] Database báo lỗi hết dung lượng đĩa
- [x] Độ trễ tăng vọt dù CPU còn thấp
- [ ] Mọi request trả về ngay mã 404
- [ ] CPU luôn 100% và độ trễ giữ nguyên
> Request xếp hàng chờ luồng.

## Vì sao kiểm dữ liệu ở cả API và database?
- [ ] Để cùng một lỗi được ghi log hai lần
- [ ] Database không hiểu được kiểu dữ liệu số
- [ ] API không kiểm được độ dài của chuỗi
- [x] API báo lỗi rõ, database giữ chốt cuối
> Mỗi lớp một vai trò.
