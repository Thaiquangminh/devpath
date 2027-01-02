---
title: Test tuần 4: Hiệu năng ở tầng web và dữ liệu
---

## Trong pipeline chịu lỗi, timeout của từng lần gọi đặt ở đâu?
- [x] Bên trong lớp thử lại
- [ ] Bên ngoài thử lại, bên trong circuit breaker
- [ ] Ngoài cùng, bao cả pipeline
- [ ] Ngang hàng, chạy song song với thử lại
> Nhờ vậy một lần treo bị cắt và còn cơ hội thử lại. Lớp ngoài cùng là **tổng** thời gian.

## Lỗi nào KHÔNG nên thử lại?
- [x] 400 Bad Request
- [ ] 408 Request Timeout
- [ ] 502 Bad Gateway
- [ ] 429 Too Many Requests
> Yêu cầu sai thì gửi lại vẫn sai. 429 thử lại được sau khi chờ `Retry-After`.

## Nhược điểm của việc truyền thẳng dữ liệu lớn từ database cho client chậm?
- [x] Kết nối database bị giữ suốt thời gian tải
- [ ] Server phải giữ toàn bộ kết quả trong bộ nhớ
- [ ] Kế hoạch truy vấn bị tính lại cho từng phần
- [ ] Client không biết trước tổng dung lượng
> File lớn nên tạo ở nền và đưa lên object storage. Truyền thẳng thì tiết kiệm bộ nhớ; không biết dung lượng chỉ làm mất thanh tiến độ.

## 400 truy vấn mỗi giây, mỗi lượt giữ kết nối 50 ms. Trung bình cần bao nhiêu kết nối?
- [x] 20
- [ ] 8
- [ ] 50
- [ ] 40
> Định luật Little: 400 × 0,05. 8 là lấy 400 chia 50.

## Cách nhanh nhất để nạp hàng trăm nghìn dòng vào PostgreSQL?
- [x] COPY nhị phân
- [ ] `INSERT` nhiều dòng trong một câu
- [ ] `NpgsqlBatch` 1.000 lệnh một lần
- [ ] EF Core `AddRange` rồi `SaveChanges`
> Cần xử lý trùng thì `COPY` vào bảng tạm rồi `INSERT ... ON CONFLICT`. Ba cách kia đều nhanh hơn từng dòng một nhưng vẫn phải phân tích câu lệnh.

## Vì sao load test mô hình đóng dễ che vấn đề?
- [x] Server chậm thì người ảo gửi chậm lại, tải tự giảm
- [ ] Số người ảo cố định nên không tạo được tải cao
- [ ] Người ảo dùng chung kết nối nên bỏ qua bắt tay TLS
- [ ] Độ trễ chỉ tính cho các request thành công
> Server chậm thì người ảo gửi chậm lại, thành ra tải nhẹ đi đúng lúc cần nặng. Mô hình mở giữ nguyên tốc độ gửi.

## Vì sao không nên chạy hệ thống thường xuyên ở mức 90% sức chứa?
- [x] Độ trễ tăng vọt gần điểm bão hòa và không còn dư khi có đỉnh
- [ ] Autoscaler không thêm máy được khi mức dùng đã quá cao
- [ ] Mỗi request tốn nhiều CPU hơn khi máy gần đầy tải
- [ ] Hệ điều hành bắt đầu bỏ kết nối từ mức 90% trở lên
> Thời gian chờ tỉ lệ với 1 / (1 − mức sử dụng), nên gần đầy thì mỗi phần trăm đều đắt, và một đỉnh nhỏ cũng đủ vượt sức.

## Header cache đúng cho phản hồi riêng của người đăng nhập?
- [x] private, no-store
- [ ] `public, no-cache`
- [ ] `private, immutable`
- [ ] `public, s-maxage=0`
> Nếu để `public`, CDN có thể trả dữ liệu người này cho người khác. `private, immutable` thì trình duyệt giữ mãi, kể cả sau khi đăng xuất.

## Một `HttpClient` mới cho mỗi request, giờ cao điểm lỗi nối. Sửa?
- [x] Dùng `IHttpClientFactory`
- [ ] Bọc `HttpClient` trong `using`
- [ ] Tăng số cổng của hệ điều hành
- [ ] `HttpClient` scoped theo request

> Dùng lại kết nối mà vẫn theo được DNS. `using` và scoped vẫn tạo client mới cho mỗi request; tăng cổng chỉ hoãn lỗi.

## Breaker đang nửa mở. Ý nghĩa?
- [x] Cho vài lời gọi thử xem đã hồi phục chưa
- [ ] Cho qua một nửa số lời gọi để đối tác đỡ tải
- [ ] Chặn hết, chờ hết giờ thì đóng lại
- [ ] Cho lời gọi đọc đi qua, chặn lời gọi ghi

> Thành công thì đóng, hỏng thì mở lại. Chỉ **vài** lời gọi được thử, không theo tỉ lệ.

## Thanh toán hết giờ, không biết đối tác đã trừ tiền chưa. Thử lại cần?
- [x] Cùng một idempotency key
- [ ] Kiểm tra log của mình trước
- [ ] Một key mới, cùng mã đơn hàng
- [ ] Cùng số tiền và thời điểm

> Bên kia nhận ra là cùng một lệnh. Key mới thì bị coi là lệnh mới, dù mã đơn hàng giống nhau.

## Đang truyền JSON dài, lỗi ở giữa. Vì sao không trả được 500?
- [x] Mã 200 và phần đầu đã gửi đi
- [ ] Middleware xử lý lỗi chỉ bắt lỗi trong action
- [ ] Kestrel đổi lỗi giữa chừng thành mã 200
- [ ] `IAsyncEnumerable` không báo lỗi ra ngoài

> Mã trạng thái đi trước thân, gửi rồi thì không sửa được. Client thấy JSON bị cắt.

## Nén phản hồi HTTPS chứa cả token lẫn chữ người dùng nhập có rủi ro gì?
- [x] Tấn công kiểu BREACH
- [ ] Lộ token qua cache của CDN
- [ ] Zip bomb làm cạn bộ nhớ
- [ ] Request smuggling

> Kích thước sau nén lộ thông tin: đoán đúng một ký tự của token thì phản hồi ngắn đi. Zip bomb là chuyện **giải** nén dữ liệu người khác gửi.

## 30 máy, pool mỗi máy 100, PostgreSQL cho 200 kết nối. Giải pháp?
- [x] Đặt PgBouncer hoặc giảm pool
- [ ] Tăng `max_connections` lên 3.000
- [ ] Bật multiplexing, giữ pool 100
- [ ] Tách đọc sang bản sao

> Tổng pool 3.000 vượt xa giới hạn. Mỗi kết nối là một tiến trình nên không thể cứ tăng.

## Vì sao từng `INSERT` kèm một commit lại chậm nhất?
- [x] Mỗi lần phải chờ ghi đĩa
- [ ] Mỗi lần phải kiểm tra lại ràng buộc
- [ ] Mỗi lần phải cập nhật index
- [ ] Mỗi lần phải lập lại kế hoạch

> Mỗi commit chờ WAL ghi xuống đĩa. Ràng buộc và index thì gộp lại vẫn phải làm. Gộp vào một transaction.

## Server chậm thì tải tự giảm theo. Đang dùng mô hình nào?
- [x] Mô hình đóng
- [ ] Mô hình mở
- [ ] Soak test
- [ ] `ramping-arrival-rate`

> Người ảo chờ phản hồi mới gửi tiếp. Hai tên có `arrival-rate` đều là mô hình mở.

## Sửa ba chỗ cùng lúc rồi thấy nhanh hơn. Vấn đề?
- [x] Không biết thay đổi nào có tác dụng
- [ ] Số đo mới không so được với số đo cũ
- [ ] Phải chạy lại cả ba với tải lớn hơn
- [ ] Nút thắt có thể đã chuyển sang chỗ khác

> Mỗi lần sửa một thứ rồi đo, nếu không có thể đang giữ lại một thay đổi vô ích hoặc có hại. Nút thắt chuyển chỗ là bình thường.

## `EF.CompileAsyncQuery` giúp gì?
- [x] Bỏ chi phí dịch LINQ lặp lại
- [ ] Bỏ chi phí theo dõi thực thể
- [ ] Giữ kế hoạch thực thi trong PostgreSQL
- [ ] Gộp nhiều truy vấn vào một lượt

> Cho truy vấn chạy rất nhiều, phần dịch LINQ chỉ làm một lần. Theo dõi thực thể thì bỏ bằng `AsNoTracking`.

## File có tên đổi theo nội dung nên cache thế nào?
- [x] Lâu dài và `immutable`
- [ ] `no-cache` kèm `ETag`
- [ ] Cache một ngày rồi hỏi lại
- [ ] `private`, `max-age` dài

> Đổi nội dung thì đổi tên, nên không bao giờ phải hỏi lại. `private` thì CDN không giữ được.

## Gợi ý sản phẩm hỏng, trang chính nên làm gì?
- [x] Hiện danh sách dự phòng từ cache
- [ ] Ẩn lỗi, để trống cả trang
- [ ] Chờ thêm rồi hiện gợi ý trễ
- [ ] Hiện gợi ý của người dùng khác

> Suy giảm êm: phần phụ hỏng không kéo phần chính. Gợi ý của người khác có thể làm lộ sở thích của họ.

## Pipeline có thử lại nằm **trong** circuit breaker. So với cách đặt ngược lại, breaker đếm khác thế nào?
- [x] Cả chuỗi thử chỉ tính là một kết quả
- [ ] Mỗi lần thử đều được tính riêng
- [ ] Chỉ các lần thử thành công được tính
- [ ] Breaker không bao giờ mở được
> Breaker bên ngoài chỉ thấy kết quả cuối, nên phản ứng chậm hơn. Đặt breaker trong lớp thử lại thì từng lần gọi thật đều được đếm.

## API gọi đối tác tối đa 2 giây, người dùng đóng tab sau 0,3 giây. Làm sao để không gọi phí?
- [x] Truyền `HttpContext.RequestAborted` xuống
- [ ] Đặt timeout của đối tác còn 0,3 giây
- [ ] Bật circuit breaker cho đối tác
- [ ] Kiểm tra `Response.HasStarted` trước khi gọi
> Token bị hủy khi client ngắt kết nối, cả lời gọi HTTP lẫn truy vấn đều dừng theo. Với việc **ghi**, cân nhắc kỹ: dừng giữa chừng có thể để lại nửa kết quả.

## Trả 100.000 dòng bằng `List<T>` làm bộ nhớ tăng vọt, đổi sang `IAsyncEnumerable` thì đỡ. Rủi ro mới nào cần tính?
- [x] Lỗi giữa chừng không báo bằng mã HTTP được
- [ ] Client không đọc được mảng JSON nữa
- [ ] Thứ tự các dòng không còn bảo đảm
- [ ] Mỗi dòng thành một request riêng
> Mã 200 đã gửi trước khi đọc hết. Client vẫn nhận một mảng JSON bình thường, đúng thứ tự, nếu mọi thứ suôn sẻ.

## Định luật Little: API có trung bình 60 request đang xử lý, mỗi request 0,3 giây. Thông lượng là?
- [x] 200 request/giây
- [ ] 18 request/giây
- [ ] 60 request/giây
- [ ] 180 request/giây
> Số đang xử lý = thông lượng × thời gian, nên 60 / 0,3 = 200. 18 là khi nhân nhầm hai số.

## `COPY` nhị phân 1 triệu dòng, dòng cuối vi phạm ràng buộc `NOT NULL`. Kết quả?
- [x] Không dòng nào được lưu
- [ ] 999.999 dòng được lưu
- [ ] Dòng lỗi được bỏ qua kèm cảnh báo
- [ ] Các dòng trước lần gửi cuối được lưu
> `COPY` là một câu lệnh, hỏng là hỏng cả. Vì vậy nên nạp vào bảng tạm không ràng buộc, làm sạch rồi mới chuyển sang bảng thật.

## p50 là 40 ms, p99 là 3 giây. Trang chủ gọi 20 API như vậy song song. Người dùng thường gặp gì?
- [x] Gần 1 trong 5 lần tải trang chậm trên 3 giây
- [ ] 1 trong 100 lần tải trang chậm trên 3 giây
- [ ] Hầu như luôn khoảng 40 ms
- [ ] Luôn chậm 3 giây vì lấy giá trị lớn nhất
> Trang nhanh khi cả 20 lời gọi đều nhanh: 0,99 mũ 20 ≈ 0,82, tức 18% bị ít nhất một lời gọi chậm. Vì vậy phải quan tâm tới p99.

## Đặt `Maximum Pool Size=20` cho 4 máy, database cho 100 kết nối. Còn 20 kết nối dư để làm gì?
- [x] Cho lúc phát hành, migration và quản trị
- [ ] Cho Npgsql tự mượn khi pool đầy
- [ ] Cho transaction dài hơn bình thường
- [ ] Không để làm gì, nên chia hết cho 4 máy
> Khi phát hành lần lượt, máy cũ và mới cùng chạy nên tổng pool tăng tạm thời. Pool đầy thì Npgsql **chờ**, không vượt quá mức đã đặt.

## Load test dùng 1.000 tài khoản giống hệt nhau, mỗi tài khoản 5 đơn hàng. Production có khách tới 200.000 đơn. Test bỏ sót gì?
- [x] Truy vấn chậm ở khách có dữ liệu lệch
- [ ] Số kết nối cần cho 1.000 người
- [ ] Chi phí tuần tự hóa JSON
- [ ] Thời gian đăng nhập đồng loạt
> Không chỉ tổng số dòng mà cả **độ lệch** của dữ liệu phải giống thật. Kế hoạch truy vấn tốt cho 5 dòng có thể rất tệ cho 200.000.
