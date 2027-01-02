---
title: Test tuần 6: Messaging và tích hợp
---

## Vì sao consumer SQS phải idempotent?
- [x] Thông điệp có thể được giao nhiều hơn một lần
- [ ] Thông điệp có thể tới tay hai consumer ngay cùng lúc theo thiết kế
- [ ] Thông điệp có thể bị mất và phải gửi lại
- [ ] Thông điệp có thể bị sửa trên đường đi
> Standard queue giao ít nhất một lần, và thông điệp hiện lại khi hết visibility timeout. Trong lúc visibility timeout thì chỉ một bên thấy; trùng xảy ra khi hết giờ hoặc khi SQS giao lại.

## Visibility timeout đặt quá nhỏ so với thời gian xử lý sẽ gây ra điều gì?
- [x] Thông điệp hiện lại và bị xử lý trùng khi consumer đầu chưa xong
- [ ] Thông điệp bị xóa trước khi consumer kịp xử lý xong
- [ ] Thông điệp nằm ẩn quá lâu sau khi consumer bị chết
- [ ] Hàng đợi từ chối nhận thêm thông điệp mới từ producer
> Hết timeout mà chưa xóa thì thông điệp xuất hiện lại cho consumer khác. Nằm ẩn quá lâu là hậu quả khi đặt quá lớn.

## Mục đích của Dead-Letter Queue là gì?
- [x] Giữ thông điệp lỗi nhiều lần để điều tra mà không chặn hàng đợi chính
- [ ] Giữ thông điệp tới quá nhanh để consumer xử lý dần sau
- [ ] Giữ bản sao của mọi thông điệp để phát lại khi cần
- [ ] Giữ thông điệp đã xử lý xong để kiểm toán
> Sau maxReceiveCount lần, thông điệp được chuyển sang DLQ. Giữ bản sao để phát lại là archive của EventBridge hoặc Kinesis.

## Mẫu fan-out phổ biến trên AWS là gì?
- [x] SNS topic đẩy tới nhiều hàng đợi SQS
- [ ] Một hàng đợi SQS cho nhiều loại consumer
- [ ] Nhiều SNS topic đẩy vào một hàng đợi
- [ ] Lambda gọi lần lượt từng dịch vụ
> Mỗi dịch vụ có hàng đợi riêng nên tốc độ và thử lại độc lập. Nhiều topic vào một hàng đợi là gom lại, ngược với tỏa ra.

## EventBridge khác SNS ở điểm nào?
- [x] Định tuyến theo nội dung sự kiện bằng quy tắc, tích hợp nguồn AWS và SaaS
- [ ] Giữ thông điệp cho tới khi consumer lấy và xóa, có visibility timeout
- [ ] Đẩy thông điệp tới số lượng rất lớn subscriber với độ trễ thấp nhất
- [ ] Giữ thứ tự tuyệt đối và cho nhiều consumer đọc lại từ đầu
> EventBridge khớp event pattern và gửi tới nhiều loại target; có cả lịch. Đẩy tới lượng lớn subscriber với độ trễ thấp là thế mạnh của SNS.

## Step Functions Standard phù hợp nhất với trường hợp nào?
- [x] Quy trình nghiệp vụ nhiều bước, chạy lâu, cần lịch sử từng bước
- [ ] Xử lý hàng trăm nghìn sự kiện mỗi giây, mỗi lần vài giây
- [ ] Đệm thông điệp khi consumer chậm hơn producer
- [ ] Chạy một hàm duy nhất theo lịch vào mỗi đêm
> Standard chạy được tới một năm và ghi lại từng bước; Express dành cho khối lượng lớn ngắn. Khối lượng lớn và ngắn là việc của Express.

## Khác biệt chính giữa Kinesis Data Streams và SQS là gì?
- [x] Bản ghi Kinesis vẫn còn sau khi đọc và có thể phát lại, nhiều consumer đọc độc lập
- [ ] Kinesis giao đúng một lần và đúng thứ tự trên cả stream, SQS thì không
- [ ] Kinesis tự co giãn không cần cấu hình, SQS phải khai số shard trước
- [ ] Kinesis đẩy dữ liệu tới consumer, SQS thì consumer phải tự kéo về
> Kinesis là nhật ký có thời hạn lưu; SQS xóa thông điệp sau khi xử lý. Kinesis cũng giao ít nhất một lần, và chỉ giữ thứ tự trong từng shard.

## Trong Kinesis, thứ tự được bảo đảm trong phạm vi nào?
- [x] Trong cùng một shard (cùng partition key)
- [ ] Trong cả stream (mọi shard)
- [ ] Trong cùng một consumer group
- [ ] Trong cùng một lô ghi PutRecords
> Cùng partition key vào cùng shard nên giữ thứ tự cho key đó. `PutRecords` có thể lỗi một phần, nên thứ tự trong lô cũng không chắc.

## Cần thứ tự theo từng đơn và khử trùng gửi. Hàng đợi?
- [x] SQS FIFO với message group
- [ ] SQS standard với `DelaySeconds`
- [ ] SQS FIFO, mọi đơn chung một group
- [ ] SNS standard fan-out
> Thứ tự trong cùng group. Chung một group thì đúng thứ tự nhưng đơn này lỗi sẽ chặn mọi đơn khác.

## Tách producer khỏi consumer chậm, chịu đỉnh tải. Dùng?
- [x] SQS
- [ ] SNS
- [ ] API Gateway
- [ ] Step Functions
> Hàng đợi làm đệm. SNS đẩy ngay chứ không giữ lại chờ consumer rảnh.

## Xử lý xong nhưng quên xóa message. Kết quả?
- [x] Nó hiện lại
- [ ] Nó vào thẳng DLQ
- [ ] SQS tự xóa sau timeout
- [ ] Producer nhận báo lỗi
> Phải `DeleteMessage`. Vào DLQ chỉ sau khi được nhận quá `maxReceiveCount` lần.

## Định tuyến sự kiện theo nội dung tới nhiều đích và từ dịch vụ AWS. Chọn?
- [x] EventBridge
- [ ] SQS FIFO
- [ ] SNS không có filter
- [ ] Kinesis Data Streams
> Rule khớp mẫu sự kiện. SNS cũng lọc được bằng filter policy, nhưng không nhận sẵn sự kiện từ nhiều dịch vụ AWS.

## Message trong DLQ sau khi sửa lỗi nên làm gì?
- [x] Redrive về hàng đợi gốc
- [ ] Xóa đi vì đã quá hạn
- [ ] Để đó làm bằng chứng
- [ ] Chép nội dung vào database bằng tay
> Xử lý lại có kiểm soát. Redrive trước khi sửa lỗi thì chúng lại quay về DLQ.

## Workflow ngắn, hàng nghìn lần mỗi giây. Loại Step Functions?
- [x] Express
- [ ] Standard
- [ ] Activity
- [ ] Distributed Map
> Rẻ cho khối lượng cao, thời gian ngắn. Standard giới hạn tốc độ khởi chạy và tính tiền theo từng bước.

## Chạy kiểm tra nhà và kiểm tra hồ sơ cùng lúc. State?
- [x] `Parallel`
- [ ] `Map`
- [ ] `Choice`
- [ ] `Wait`
> Nhiều nhánh đồng thời. `Map` chạy cùng một việc cho nhiều phần tử, còn đây là hai việc khác nhau.

## Lambda đọc Kinesis gặp một bản ghi lỗi mãi. Hậu quả?
- [x] Cả shard bị chặn
- [ ] Bản ghi đó tự bị bỏ qua
- [ ] Mọi shard đều dừng
- [ ] Lambda chuyển nó vào DLQ ngay
> Cần bisect, giới hạn thử lại và nơi chứa lỗi. Mặc định nó thử lại cho tới khi bản ghi hết hạn giữ.

## SNS gửi tới SQS thất bại do queue policy. Cần gì để không mất?
- [x] DLQ cho subscription
- [ ] Tăng retention của queue
- [ ] DLQ cho hàng đợi nhận
- [ ] Bật FIFO cho topic
> Giữ lại message gửi hỏng. DLQ của hàng đợi nhận chỉ chứa message đã vào được hàng đợi.

## Nhiều consumer cạnh tranh trên một hàng đợi thì mỗi message đi đâu?
- [x] Một consumer
- [ ] Mọi consumer
- [ ] Consumer nối vào đầu tiên
- [ ] Consumer rảnh lâu nhất
> Muốn mọi bên nhận thì fan-out. SQS không chọn theo độ rảnh, ai hỏi trước thì được.

## Đổi schema sự kiện thế nào để bên nghe cũ không hỏng?
- [x] Chỉ thêm trường
- [ ] Đổi tên trường cho rõ nghĩa
- [ ] Bỏ trường không còn dùng
- [ ] Đổi kiểu trường, giữ tên
> Sự kiện là hợp đồng công khai. Trường bạn nghĩ không ai dùng có thể đang được một bên nghe đọc.

## Đẩy visibility timeout 12 giờ cho mọi message. Nhược điểm?
- [x] Consumer chết thì việc nằm ẩn rất lâu
- [ ] Message bị xử lý trùng nhiều hơn
- [ ] Message mất sau 12 giờ
- [ ] Hàng đợi không nhận thêm message
> Nên gia hạn khi cần. Trùng nhiều hơn là hậu quả của timeout quá ngắn.

## Cần giao mỗi việc cho một worker, không cần đọc lại. Chọn gọn nhất?
- [x] SQS
- [ ] Kinesis
- [ ] SNS thuần
- [ ] Step Functions
> Hàng đợi việc đơn giản là SQS.

## Quy trình bốn bước có bù trừ, cần xem đang kẹt ở đâu. Chọn?
- [x] Step Functions
- [ ] Một SNS topic
- [ ] Chuỗi Lambda gọi nhau
- [ ] Kinesis một shard
> Điều phối tập trung cho trạng thái nhìn thấy được.

## Vì sao Lambda gọi Lambda đồng bộ thành chuỗi là khó chịu?
- [x] Trả tiền chờ và lỗi khó xử lý
- [ ] Lambda không được gọi nhau
- [ ] Mỗi lần gọi đổi Region
- [ ] Hàm sau không có log
> Hàm ngoài chờ cũng bị tính giờ, retry và trạng thái tự lo.

## Tuổi message cũ nhất tăng đều. Hành động hợp lý?
- [x] Tăng worker hoặc làm việc nhanh hơn
- [ ] Tăng thời gian lưu giữ message trong queue
- [ ] Giảm long polling về 0
- [ ] Xóa DLQ cho nhẹ
> Đầu vào đang nhanh hơn khả năng xử lý.

## Worker tự co giãn theo CPU nhưng việc chủ yếu chờ I/O. Chỉ số tốt hơn?
- [x] Số việc tồn trên mỗi worker
- [ ] Dung lượng đĩa còn trống
- [ ] Số file log mỗi phút
- [ ] Tuổi của task definition
> CPU thấp không nghĩa là theo kịp.

## Cùng sự kiện, ba đội muốn tự quyết cách thử lại. Thiết kế?
- [x] Mỗi đội một hàng đợi riêng
- [ ] Một hàng đợi chung ba đội
- [ ] Producer gọi tuần tự ba API
- [ ] Một Lambda làm cả ba việc
> Queue riêng cô lập lỗi và cấu hình.

## Outbox với DynamoDB thường dựa vào gì để phát sự kiện?
- [x] DynamoDB Streams
- [ ] TTL của item
- [ ] Global table
- [ ] Scan định kỳ cả bảng
> Thay đổi đã ghi được đẩy ra theo thứ tự từng item.

## Giao trùng xảy ra ở dịch vụ nào trong SQS, SNS, EventBridge?
- [x] Cả ba đều có thể
- [ ] Chỉ SQS chuẩn
- [ ] Chỉ SNS
- [ ] Không dịch vụ nào
> Thiết kế consumer idempotent cho mọi đường.
