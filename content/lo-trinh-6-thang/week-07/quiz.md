---
title: Test tuần 7: Concurrency, background jobs và xử lý hàng loạt
---

## Task.WhenAll phù hợp khi nào?
- [x] Các tác vụ I/O độc lập chạy đồng thời
- [ ] Tác vụ phụ thuộc tuần tự
- [ ] Dùng chung một DbContext
- [ ] Vòng lặp CPU nhỏ
> DbContext không cho chạy song song.

## Công cụ nào giới hạn số tác vụ async chạy cùng lúc?
- [x] SemaphoreSlim
- [ ] Thread.Sleep
- [ ] GC.Collect
- [ ] lock quanh await
> SemaphoreSlim có WaitAsync.

## Vì sao đưa việc gửi email sang background job?
- [x] Request trả nhanh và retry được
- [ ] Email không cần gửi
- [ ] Giảm số bảng
- [ ] Bỏ được xác thực
> Tách việc chậm khỏi đường phản hồi.

## Trong ASP.NET Core, tiến trình nền dài hạn thường kế thừa gì?
- [x] BackgroundService
- [ ] Controller
- [ ] DbContext
- [ ] Middleware
> Ghi đè ExecuteAsync và tôn trọng CancellationToken.

## Xử lý 1 triệu dòng nên làm thế nào?
- [x] Chia lô nhỏ, lưu vị trí đã xử lý
- [ ] Nạp hết vào RAM
- [ ] Một giao dịch dài nhiều giờ
- [ ] Mỗi dòng một kết nối mới
> Lô nhỏ giúp chạy tiếp khi lỗi.

## Presigned URL của S3 dùng để làm gì?
- [x] Cho client tải trực tiếp trong thời gian giới hạn
- [ ] Công khai cả bucket
- [ ] Lưu mật khẩu
- [ ] Nén ảnh
> File không đi qua API.

## Xử lý file lớn để ít tốn bộ nhớ?
- [x] Dùng stream
- [ ] ReadAllBytes
- [ ] Đổi sang base64
- [ ] Lưu vào session
> Stream xử lý từng phần.

## Job có thể chạy lại thì cần gì?
- [x] Idempotent
- [ ] Chạy nhanh hơn 1ms
- [ ] Không ghi log
- [ ] Dùng biến static
> Chạy hai lần không được gây hậu quả hai lần.

## Ba lời gọi API độc lập mất 1s, 2s, 3s chạy bằng Task.WhenAll thì tổng khoảng bao lâu?
- [x] 3s
- [ ] 6s
- [ ] 2s
- [ ] 1s
> Xấp xỉ tác vụ chậm nhất.

## Chạy song song hai truy vấn trên cùng một DbContext thì sao?
- [x] Lỗi vì DbContext không thread-safe
- [ ] Chạy nhanh gấp đôi và an toàn vì EF tự khóa bên trong
- [ ] EF tự mở thêm context
- [ ] Truy vấn sau bị bỏ qua
> Mỗi tác vụ song song cần DbContext riêng.

## Khi await Task.WhenAll mà nhiều task lỗi, await ném ra gì?
- [x] Một lỗi đầu tiên
- [ ] Không lỗi nào
- [ ] Luôn là TimeoutException
- [ ] Kết quả null
> Xem từng task để biết hết lỗi.

## Với SemaphoreSlim, Release nên đặt ở đâu?
- [x] Trong khối finally
- [ ] Ngay trước WaitAsync
- [ ] Chỉ trong khối catch
- [ ] Sau khi cả loạt xong
> Đảm bảo trả lượt kể cả khi có lỗi.

## Parallel.ForEachAsync giới hạn song song bằng gì?
- [x] MaxDegreeOfParallelism
- [ ] CommandTimeout
- [ ] MaxPoolSize
- [ ] Capacity
> Đặt trong ParallelOptions.

## Channel có giới hạn dung lượng giúp gì?
- [x] Producer phải chờ khi consumer không kịp
- [ ] Consumer được bỏ qua việc khó
- [ ] Dữ liệu được lưu bền xuống đĩa
- [ ] Tự tăng số consumer không giới hạn
> Đó là backpressure.

## API nhận một việc chạy lâu nên trả gì?
- [x] 202 Accepted kèm id công việc
- [ ] 200 sau khi việc chạy xong hẳn
- [ ] 204 và quên luôn công việc
- [ ] 301 sang trang chờ kết quả
> Client hỏi trạng thái sau.

## Vì sao không nên Task.Run rồi quên trong API?
- [x] App khởi động lại là mất việc, lỗi bị nuốt
- [ ] Task.Run không chạy được trong ASP.NET
- [ ] Request sẽ phải chờ tới khi task xong
- [ ] Task luôn chạy hai lần liên tiếp
> Không có trạng thái, retry hay quan sát.

## Dead-letter dùng cho việc gì?
- [x] Giữ việc lỗi quá số lần thử để xem lại
- [ ] Lưu lại các việc đã chạy thành công để thống kê về sau
- [ ] Xóa ngay mọi việc bị trùng
- [ ] Sắp ưu tiên việc mới nhất
> Tránh một việc hỏng bị thử mãi.

## Vì sao việc nền cần idempotent?
- [x] Nó có thể bị chạy lại sau lỗi
- [ ] Nó luôn chạy trong một transaction
- [ ] Nó không được ghi xuống database
- [ ] Nó chỉ chạy đúng một lần duy nhất
> Retry và redelivery là chuyện bình thường.

## Cách nạp hàng loạt nhanh nhất vào PostgreSQL thường là gì?
- [x] COPY
- [ ] INSERT từng dòng
- [ ] UPDATE từng dòng
- [ ] DELETE rồi SELECT
> COPY được thiết kế cho nạp dữ liệu khối lượng lớn.

## Lô quá lớn gây vấn đề gì?
- [x] Transaction dài, tốn bộ nhớ
- [ ] Tăng số round trip
- [ ] Không ghi được vào bảng
- [ ] Mất toàn bộ index
> Chọn kích thước vừa phải.

## ON CONFLICT trong INSERT dùng để làm gì?
- [x] Upsert hoặc bỏ qua dòng trùng
- [ ] Khóa bảng trước khi chèn
- [ ] Tự sửa kiểu dữ liệu sai
- [ ] Sắp xếp dòng trước khi ghi
> Giúp import chạy lại được.

## Presigned URL là gì?
- [x] URL có chữ ký, cho thao tác S3 trong hạn ngắn
- [ ] URL công khai vĩnh viễn của cả bucket
- [ ] Đường dẫn API yêu cầu đăng nhập admin
- [ ] Link rút gọn tới trang tải ứng dụng
> Client tải thẳng lên S3 mà không cần khóa AWS.

## Ai nên sinh object key khi upload?
- [x] Server
- [ ] Trình duyệt
- [ ] Tên file gốc
- [ ] Người dùng nhập tay
> Tránh ghi đè và đường dẫn độc hại.

## Vì sao kiểm tra magic bytes?
- [x] Content-Type do client khai có thể giả
- [ ] S3 không lưu được file thiếu nó
- [ ] Để nén file trước khi tải lên
- [ ] Để tạo presigned URL nhanh hơn
> Xem nội dung thật của file.

## File mồ côi trong luồng upload trực tiếp là gì?
- [x] Đã lên S3 nhưng không được xác nhận trong DB
- [ ] Có trong DB nhưng tải xuống rất chậm
- [ ] File bị hai người dùng cùng xem
- [ ] File đã nén nhưng chưa đổi tên
> Cần lifecycle rule hoặc job dọn.

## Vì sao trả stream thay vì byte[] cho file lớn?
- [x] Không phải giữ cả file trong RAM
- [ ] Client không cần kết nối mạng
- [ ] File tự được mã hóa khi gửi
- [ ] Response luôn được cache lại
> Đọc và gửi từng khúc.

## Đối tượng lớn hơn khoảng 85 KB được cấp phát ở đâu trong .NET?
- [x] Large Object Heap
- [ ] Stack của thread
- [ ] Connection pool
- [ ] File tạm trên đĩa
> LOH được thu gom ít và dễ phân mảnh.

## Trong pipeline import, lỗi dữ liệu của một dòng nên xử lý thế nào?
- [x] Ghi lại dòng và lý do, không retry
- [ ] Retry vô hạn cho tới khi thành công
- [ ] Dừng server và khởi động lại
- [ ] Bỏ qua âm thầm không ghi lại
> Retry không sửa được dữ liệu sai.
