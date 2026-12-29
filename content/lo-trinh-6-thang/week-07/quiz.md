---
title: Test tuần 7: Concurrency, background jobs và xử lý hàng loạt
---

## Task.WhenAll phù hợp khi nào?
- [x] Các tác vụ I/O độc lập chạy đồng thời
- [ ] Tác vụ sau cần kết quả của tác vụ trước
- [ ] Tác vụ I/O cùng dùng một DbContext
- [ ] Tính toán CPU nặng cần chia cho nhiều core
> DbContext không cho chạy song song.

## Công cụ nào giới hạn số tác vụ async chạy cùng lúc?
- [x] SemaphoreSlim
- [ ] Task.WhenAll
- [ ] Task.WhenAny
- [ ] lock
> SemaphoreSlim có WaitAsync.

## Vì sao đưa việc gửi email sang background job?
- [x] Request trả nhanh và retry được
- [ ] Để email chắc chắn chỉ gửi đúng một lần
- [ ] Để email nằm chung transaction với request
- [ ] Để email gửi được mà không cần lưu ở đâu
> Tách việc chậm khỏi đường phản hồi.

## Trong ASP.NET Core, tiến trình nền dài hạn thường kế thừa gì?
- [x] BackgroundService
- [ ] IHostedService viết trong Controller
- [ ] Middleware chạy vòng lặp vô hạn
- [ ] Task.Run trong Program.cs
> Ghi đè ExecuteAsync và tôn trọng CancellationToken.

## Xử lý 1 triệu dòng nên làm thế nào?
- [x] Chia lô nhỏ, lưu vị trí đã xử lý
- [ ] Nạp hết vào RAM rồi ghi theo lô
- [ ] Gói cả triệu dòng trong một giao dịch
- [ ] Mỗi dòng một giao dịch để dễ chạy tiếp
> Lô nhỏ giúp chạy tiếp khi lỗi.

## Presigned URL của S3 dùng để làm gì?
- [x] Cho client tải trực tiếp trong thời gian giới hạn
- [ ] Mở quyền đọc cả bucket trong thời gian ngắn
- [ ] Cho API nhận file rồi chuyển tiếp lên S3
- [ ] Giới hạn chỉ đúng một người được dùng link
> File không đi qua API.

## Xử lý file lớn để ít tốn bộ nhớ?
- [x] Dùng stream
- [ ] ReadAllBytes rồi trả về
- [ ] ReadAllLines rồi xử lý
- [ ] Copy hết vào MemoryStream
> Stream xử lý từng phần.

## Job có thể chạy lại thì cần gì?
- [x] Idempotent
- [ ] Chạy trong một transaction duy nhất
- [ ] Retry không giới hạn số lần
- [ ] Bảo đảm broker giao đúng một lần
> Chạy hai lần không được gây hậu quả hai lần.

## Ba lời gọi API độc lập mất 1s, 2s, 3s chạy bằng Task.WhenAll thì tổng khoảng bao lâu?
- [x] 3s
- [ ] 6s
- [ ] 2s
- [ ] 1s
> Xấp xỉ tác vụ chậm nhất.

## Chạy song song hai truy vấn trên cùng một DbContext thì sao?
- [x] Lỗi vì DbContext không thread-safe
- [ ] Chạy được vì EF tự xếp hàng hai truy vấn
- [ ] EF tự mở thêm context cho truy vấn sau
- [ ] Cả hai dùng hai kết nối trong một context
> Mỗi tác vụ song song cần DbContext riêng.

## Khi await Task.WhenAll mà nhiều task lỗi, await ném ra gì?
- [x] Một lỗi đầu tiên
- [ ] AggregateException chứa mọi lỗi
- [ ] Lỗi của task cuối cùng trong danh sách
- [ ] TaskCanceledException cho cả nhóm
> Xem từng task để biết hết lỗi.

## Với SemaphoreSlim, Release nên đặt ở đâu?
- [x] Trong khối finally
- [ ] Ngay sau dòng WaitAsync
- [ ] Ở cuối khối try
- [ ] Trong khối catch
> Đảm bảo trả lượt kể cả khi có lỗi.

## Parallel.ForEachAsync giới hạn song song bằng gì?
- [x] MaxDegreeOfParallelism
- [ ] MinDegreeOfParallelism
- [ ] TaskScheduler.Current
- [ ] ThreadPool.SetMaxThreads
> Đặt trong ParallelOptions.

## Channel có giới hạn dung lượng giúp gì?
- [x] Producer phải chờ khi consumer không kịp
- [ ] Producer bị từ chối và mất việc cũ
- [ ] Consumer tự tăng số luồng khi đầy
- [ ] Dữ liệu được lưu bền khi app tắt
> Đó là backpressure.

## API nhận một việc chạy lâu nên trả gì?
- [x] 202 Accepted kèm id công việc
- [ ] 200 OK sau khi việc chạy xong hẳn
- [ ] 201 Created kèm file kết quả rỗng
- [ ] 204 No Content và không trả id
> Client hỏi trạng thái sau.

## Vì sao không nên Task.Run rồi quên trong API?
- [x] App khởi động lại là mất việc, lỗi bị nuốt
- [ ] Task.Run tranh thread làm request hiện tại phải chờ
- [ ] Task.Run giữ request mở tới khi việc trong đó xong
- [ ] Exception trong task sẽ làm sập ngay ứng dụng
> Không có trạng thái, retry hay quan sát.

## Dead-letter dùng cho việc gì?
- [x] Giữ việc lỗi quá số lần thử để xem lại
- [ ] Giữ việc đang chờ tới lượt chạy lại
- [ ] Giữ việc đã xong để đối soát về sau
- [ ] Xóa việc lỗi để hàng chính đi tiếp
> Tránh một việc hỏng bị thử mãi.

## Vì sao việc nền cần idempotent?
- [x] Nó có thể bị chạy lại sau lỗi
- [ ] Nó luôn chạy trong transaction riêng của worker
- [ ] Nhiều worker chạy song song các việc khác nhau
- [ ] Nó chạy sau khi request đã trả response
> Retry và redelivery là chuyện bình thường.

## Cách nạp hàng loạt nhanh nhất vào PostgreSQL thường là gì?
- [x] COPY
- [ ] INSERT nhiều dòng VALUES
- [ ] SaveChanges theo lô
- [ ] INSERT ... SELECT unnest
> COPY được thiết kế cho nạp dữ liệu khối lượng lớn.

## Lô quá lớn gây vấn đề gì?
- [x] Transaction dài, tốn bộ nhớ
- [ ] Số lượt đi về tăng theo cỡ lô
- [ ] Mỗi dòng phải commit riêng
- [ ] Database tự chia lô ngoài ý muốn
> Chọn kích thước vừa phải.

## ON CONFLICT trong INSERT dùng để làm gì?
- [x] Upsert hoặc bỏ qua dòng trùng
- [ ] Khóa dòng trùng cho tới khi COMMIT
- [ ] Bỏ qua mọi lỗi của câu INSERT
- [ ] Tự sửa dòng vi phạm CHECK
> Giúp import chạy lại được.

## Presigned URL là gì?
- [x] URL có chữ ký, cho thao tác S3 trong hạn ngắn
- [ ] URL công khai vĩnh viễn tới một object
- [ ] URL chỉ dùng được sau khi đăng nhập AWS
- [ ] URL dùng một lần rồi S3 tự vô hiệu
> Client tải thẳng lên S3 mà không cần khóa AWS.

## Ai nên sinh object key khi upload?
- [x] Server
- [ ] Trình duyệt
- [ ] S3
- [ ] CDN
> Tránh ghi đè và đường dẫn độc hại.

## Vì sao kiểm tra magic bytes?
- [x] Content-Type do client khai có thể giả
- [ ] S3 từ chối file không khớp đuôi
- [ ] Đuôi file do server đặt không đáng tin
- [ ] Để biết kích thước ảnh trước khi nhận
> Xem nội dung thật của file.

## File mồ côi trong luồng upload trực tiếp là gì?
- [x] Đã lên S3 nhưng không được xác nhận trong DB
- [ ] Bản ghi trong DB nhưng file chưa lên S3
- [ ] File đã xác nhận nhưng chưa có thumbnail
- [ ] File bị ghi đè bởi lần tải lên sau
> Cần lifecycle rule hoặc job dọn.

## Vì sao trả stream thay vì byte[] cho file lớn?
- [x] Không phải giữ cả file trong RAM
- [ ] Để client biết trước kích thước file
- [ ] Để lỗi giữa chừng vẫn đổi được status
- [ ] Để giải phóng kết nối database sớm hơn
> Đọc và gửi từng khúc.

## Đối tượng lớn hơn khoảng 85 KB được cấp phát ở đâu trong .NET?
- [x] Large Object Heap
- [ ] Small Object Heap, thế hệ 0
- [ ] Stack của thread đang chạy
- [ ] Vùng nhớ ngoài tầm quản lý của GC
> LOH được thu gom ít và dễ phân mảnh.

## Trong pipeline import, lỗi dữ liệu của một dòng nên xử lý thế nào?
- [x] Ghi lại dòng và lý do, không retry
- [ ] Retry với backoff tới khi hết số lần
- [ ] Rollback cả file và yêu cầu nạp lại
- [ ] Ghi vào bảng chính rồi sửa sau
> Retry không sửa được dữ liệu sai.

## Một trang cần tên mèo (bắt buộc) và danh sách mèo tương tự (phụ), tải song song. Xử lý lỗi nào hợp lý?
- [x] Chỉ bắt lỗi phần phụ và trả trang thiếu phần đó
- [ ] Để bất kỳ lỗi nào cũng làm hỏng cả trang cho nhất quán
- [ ] Bắt mọi lỗi của cả hai rồi trả trang rỗng kèm mã 200
- [ ] Chạy lại cả hai việc cho tới khi cùng thành công mới trả lời
> Phân loại phần bắt buộc và phần phụ trước khi quyết định che lỗi.

## Một thao tác phải ghi hai bảng trong cùng transaction. Có nên chạy hai lệnh ghi bằng `WhenAll`?
- [ ] Có, vì `WhenAll` tự gom hai lệnh vào một transaction chung
- [ ] Có, mỗi lệnh một kết nối riêng thì transaction vẫn là một
- [x] Không, chạy lần lượt trên cùng kết nối và transaction
- [ ] Không, nhưng chỉ vì hai lệnh ghi thì không bao giờ là async
> Việc chung transaction phải đi trên một kết nối, mà kết nối chỉ chạy một lệnh mỗi lúc.

## App chạy 4 instance, mỗi instance giới hạn 10 lời gọi đồng thời tới API ngoài. API chỉ chịu 10. Vấn đề?
- [x] Tổng có thể lên 40 vì mỗi tiến trình đếm riêng
- [ ] Mỗi instance chỉ được 2 lời gọi vì runtime tự chia đều giới hạn
- [ ] Không sao vì load balancer chỉ cho một instance gọi ra ngoài mỗi lúc
- [ ] Tổng vẫn là 10 vì `SemaphoreSlim` dùng chung qua hệ điều hành
> Chia giới hạn cho số instance hoặc dùng bộ đếm chung.

## Đăng ký tài khoản và job gửi email chào mừng phải cùng thành công hoặc cùng không. Cách đơn giản nhất?
- [x] Ghi job vào bảng cùng transaction với tài khoản
- [ ] Gọi dịch vụ gửi email bên trong transaction đang mở
- [ ] Đẩy message vào queue ngoài trước rồi mới tạo tài khoản
- [ ] Dùng `Channel` trong RAM ngay sau khi transaction commit
> Bảng job trong database cho tính nguyên tử mà không cần thêm hạ tầng.

## Worker ném exception ra khỏi `ExecuteAsync` của `BackgroundService` trên .NET 8 với cấu hình mặc định. Kết quả?
- [ ] Request HTTP kế tiếp nhận mã 500 rồi worker chạy lại
- [ ] Riêng worker được framework khởi động lại sau vài giây
- [ ] Lỗi bị nuốt im và worker tiếp tục vòng lặp như cũ
- [x] Cả ứng dụng bị dừng theo
> Vòng lặp worker phải bắt và ghi log lỗi của từng việc.

## Hàng đợi `Channel` có giới hạn đầy vì consumer chậm. Điều gì xảy ra với producer chờ ghi?
- [ ] Ứng dụng tắt để báo cho người vận hành biết đã quá tải
- [ ] Được ghi tiếp và hàng đợi tự nhân đôi sức chứa khi cần
- [x] Phải chờ tới khi có chỗ, bộ nhớ không phình ra
- [ ] Dữ liệu được ghi xuống đĩa rồi nạp lại khi hàng đợi trống
> Đó là backpressure: tốc độ tạo việc bị kéo về tốc độ xử lý.

## Presigned upload xong nhưng người dùng đóng tab trước khi gọi `complete`. Cần gì?
- [ ] Coi mọi bản ghi `pending` là `ready` sau khi URL hết hạn
- [x] Job dọn hoặc đối chiếu các bản ghi `pending` quá lâu
- [ ] Bắt người dùng mở lại đúng tab đó thì ảnh mới được lưu
- [ ] Cho S3 tự đổi trạng thái trong database ngay khi nhận file
> Bước báo xong có thể không bao giờ tới, nên hệ thống phải tự dọn.

## Dùng `HttpClient` tải file 1 GB rồi ghi ra đĩa. Cách nào tốn ít bộ nhớ?
- [x] `ResponseHeadersRead` rồi `CopyToAsync` từ stream
- [ ] Tải bằng cấu hình mặc định, sau đó mới gọi `ReadAsStreamAsync`
- [ ] `ReadAsByteArrayAsync` rồi ghi cả mảng bằng một lệnh
- [ ] `ReadAsStringAsync` rồi ghi chuỗi ra file bằng `WriteAllText`
> Mặc định response được đệm trọn vào bộ nhớ trước khi trả về.

## Việc CPU nặng chạy song song nên đặt mức song song quanh?
- [x] Số lõi CPU
- [ ] 1.000 task
- [ ] Số kết nối pool
- [ ] Số người dùng
> Nhiều hơn chỉ thêm chuyển ngữ cảnh.

## `await` trong `lock` của C#?
- [ ] Gây deadlock lúc chạy
- [x] Không biên dịch được
- [ ] Chạy nhưng khóa bị nhả sớm
- [ ] Được phép từ .NET 8
> Dùng `SemaphoreSlim`.

## Hàng đợi trong bộ nhớ mất gì khi deploy?
- [x] Các việc chưa xử lý
- [ ] Kết quả đã commit
- [ ] Kết nối database
- [ ] Cấu hình của worker
> Việc quan trọng cần hàng đợi bền.

## "Ít nhất một lần" nghĩa là job handler phải?
- [ ] Không bao giờ lỗi
- [x] Chịu được chạy lặp
- [ ] Chạy trong một giây
- [ ] Dùng một luồng duy nhất
> Idempotent.

## API nhận file import 1 triệu dòng. Phản hồi?
- [ ] 204 không kèm gì
- [x] 202 kèm mã job
- [ ] 200 sau khi nạp xong
- [ ] 201 kèm mọi dòng
> Việc dài chạy nền.

## Kiểm loại file chỉ bằng đuôi `.png`. Vấn đề?
- [ ] PNG không có magic bytes
- [x] Đổi tên là qua được
- [ ] Server không đọc được đuôi
- [ ] Đuôi không gửi lên server
> Kiểm nội dung.

## Một trong 20 lời gọi song song lỗi và cần 19 kết quả còn lại. Làm sao?
- [x] Bắt lỗi bên trong từng task
- [ ] Dùng `.Result` cho từng task
- [ ] Gọi `WhenAny` đúng một lần
- [ ] Bắt lỗi quanh `WhenAll` là đủ
> Mỗi task trả kết quả hoặc lỗi của nó.

## Vì sao job dài nên chia thành nhiều lô có checkpoint?
- [ ] Tổng số câu lệnh gửi đi giảm xuống còn một
- [ ] Database không cho transaction quá một giây
- [x] Chết giữa chừng không phải làm lại hết
- [ ] Mỗi lô tự chạy song song trên nhiều máy
> Tiến độ được giữ lại.
