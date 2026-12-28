---
title: Test tuần 10: Messaging và event-driven systems
---

## Khi nào nên dùng queue thay vì gọi đồng bộ?
- [x] Việc không cần kết quả ngay và cần đệm tải
- [ ] Người dùng cần kết quả tức thì
- [ ] Để giảm số bảng
- [ ] Để bỏ idempotency
> Queue tách tốc độ bên gửi và bên nhận.

## At-least-once delivery nghĩa là?
- [x] Message có thể được giao hơn một lần
- [ ] Đúng một lần
- [ ] Có thể mất tùy ý
- [ ] Luôn đúng thứ tự
> Consumer phải idempotent.

## Visibility timeout trong SQS là gì?
- [x] Thời gian message bị ẩn khi đang được xử lý
- [ ] Thời gian lưu message
- [ ] Thời gian tạo queue
- [ ] Độ trễ mạng
> Không xóa kịp thì message hiện lại.

## Dead-letter queue dùng để làm gì?
- [x] Giữ message xử lý lỗi nhiều lần để điều tra
- [ ] Tăng tốc
- [ ] Lưu cache
- [ ] Xóa message ngay
> Tránh message độc chặn hàng đợi.

## Outbox pattern giải quyết gì?
- [x] Ghi DB và phát event không bị lệch nhau
- [ ] Chống SQL injection
- [ ] Nén message
- [ ] Xác thực người dùng
> Event được ghi cùng giao dịch rồi mới gửi.

## SQS FIFO đảm bảo thứ tự trong phạm vi nào?
- [x] Cùng message group
- [ ] Toàn bộ tài khoản
- [ ] Mọi queue
- [ ] Theo consumer
> Group khác nhau xử lý song song.

## Eventual consistency là?
- [x] Các bản dữ liệu sẽ khớp sau một khoảng trễ
- [ ] Luôn khớp tức thì
- [ ] Không bao giờ khớp
- [ ] Chỉ có ở SQL
> UI cần xử lý khoảng trễ này.

## Consumer chống xử lý trùng bằng cách nào?
- [x] Lưu message id đã xử lý với unique constraint
- [ ] Tăng timeout
- [ ] Thêm consumer
- [ ] Bỏ ack
> Ghi id cùng giao dịch nghiệp vụ.

## Queue giúp gì khi tải tăng đột biến?
- [x] Giữ việc lại để consumer xử lý dần
- [ ] Tự tăng tốc CPU của máy đang xử lý
- [ ] Loại bỏ mọi message đến trong giờ đỉnh
- [ ] Biến mọi xử lý thành đồng bộ an toàn
> Đó là buffer.

## Visibility timeout của SQS là gì?
- [x] Thời gian message bị ẩn sau khi được nhận
- [ ] Thời gian tối đa message nằm trong queue
- [ ] Thời gian chờ khi queue đang không có gì
- [ ] Thời hạn của quyền truy cập vào queue
> Không xóa kịp thì message hiện lại.

## Visibility timeout ngắn hơn thời gian xử lý thì sao?
- [x] Message bị giao lại và xử lý trùng
- [ ] Message bị xóa ngay khỏi hàng đợi
- [ ] Consumer được cấp thêm CPU tự động
- [ ] Queue chuyển thành FIFO ngay lập tức
> Cần đặt lớn hơn thời gian xử lý.

## Long polling có lợi gì?
- [x] Giảm lần gọi rỗng và chi phí
- [ ] Đảm bảo message không bao giờ bị trùng
- [ ] Giữ đúng thứ tự trên toàn bộ queue
- [ ] Tăng thời gian lưu message lên 30 ngày
> WaitTimeSeconds tối đa 20.

## SQS Standard có đặc điểm nào?
- [x] Có thể trùng và không đảm bảo thứ tự
- [ ] Luôn đúng thứ tự và không bao giờ trùng
- [ ] Chỉ cho một consumer đọc tại một thời điểm
- [ ] Xóa message ngay khi consumer vừa nhận
> At-least-once, throughput rất cao.

## At-least-once đòi hỏi consumer điều gì?
- [x] Phải idempotent
- [ ] Phải chạy đúng một instance duy nhất
- [ ] Phải xóa message trước khi xử lý
- [ ] Phải trả kết quả trực tiếp cho producer
> Message có thể đến nhiều lần.

## Nên xóa message khỏi queue vào lúc nào?
- [x] Sau khi xử lý và commit thành công
- [ ] Ngay khi vừa nhận được từ hàng đợi
- [ ] Trước khi mở transaction với database
- [ ] Chỉ khi message đã hết hạn lưu giữ
> Xóa sớm mà lỗi thì mất việc.

## Thao tác nào tự nhiên idempotent?
- [x] SET status = 'done'
- [ ] SET balance = balance + 100
- [ ] INSERT thêm một dòng mới
- [ ] Gửi thêm một email thông báo
> Gán giá trị cố định chạy lại vẫn như cũ.

## Outbox pattern giải quyết vấn đề gì?
- [x] Ghi DB và phát event bị lệch nhau
- [ ] Truy vấn đọc chạy chậm do thiếu index
- [ ] Người dùng gửi form hai lần liên tiếp
- [ ] Token đăng nhập hết hạn quá sớm
> Không có transaction chung giữa DB và broker.

## Trong outbox, event được ghi khi nào?
- [x] Cùng transaction với thay đổi nghiệp vụ
- [ ] Sau khi consumer đã xử lý xong event
- [ ] Trong một transaction riêng chạy trước đó
- [ ] Chỉ khi broker báo là đã nhận được
> Nhờ đó rollback thì không có event.

## Worker outbox publish xong nhưng chết trước khi đánh dấu thì sao?
- [x] Event được gửi lại, consumer phải chịu trùng
- [ ] Event bị mất vĩnh viễn khỏi hệ thống
- [ ] Transaction nghiệp vụ tự động bị rollback
- [ ] Broker tự xóa event đã nhận trước đó
> Vì vậy mỗi event cần id.

## MessageGroupId trong SQS FIFO dùng để làm gì?
- [x] Giữ thứ tự trong cùng một nhóm
- [ ] Mã hóa nội dung của từng message
- [ ] Đặt thời gian sống cho cả hàng đợi
- [ ] Chọn region lưu trữ cho message đó
> Các nhóm khác nhau xử lý song song.

## Dùng một group duy nhất cho mọi message FIFO gây ra gì?
- [x] Mất khả năng xử lý song song
- [ ] Message đến sai thứ tự hoàn toàn
- [ ] Queue tự đổi sang loại Standard
- [ ] Mọi message đều bị đưa vào DLQ
> Cả hàng đợi thành một nút cổ chai.

## Làm sao bỏ qua bản cập nhật cũ đến trễ?
- [x] So version hoặc sequence trước khi ghi
- [ ] Luôn ghi đè bằng message đến sau cùng
- [ ] Tăng visibility timeout lên mức tối đa
- [ ] Xóa toàn bộ hàng đợi khi thấy message lạ
> Version nhỏ hơn hiện tại thì bỏ.

## Eventual consistency nghĩa là gì?
- [x] Tạm lệch nhau nhưng rồi sẽ hội tụ
- [ ] Mọi nơi luôn thấy cùng dữ liệu tức thì
- [ ] Dữ liệu lệch mãi và không sửa được
- [ ] Chỉ nhất quán trong lúc không ai đọc
> Hệ quả của queue, cache, replica.

## "Read your own writes" nghĩa là gì?
- [x] Người vừa ghi phải thấy ngay thay đổi
- [ ] Mỗi người chỉ được đọc dữ liệu mình tạo
- [ ] Ghi xong mới được phép đăng nhập lại
- [ ] Mọi lệnh đọc đều khóa bảng đang ghi
> Ví dụ đọc từ primary ngay sau khi ghi.

## UI nên làm gì khi thumbnail đang được tạo nền?
- [x] Hiển thị trạng thái đang xử lý
- [ ] Báo lỗi và yêu cầu người dùng tải lại ảnh
- [ ] Giữ request mở cho tới khi có thumbnail
- [ ] Ẩn luôn ảnh vừa đăng khỏi danh sách
> Trạng thái trung gian làm rõ cho người dùng.

## Chỉ số nào cho thấy consumer không theo kịp?
- [x] Backlog và tuổi message cũ nhất tăng
- [ ] Số dòng code của consumer tăng lên
- [ ] Dung lượng ảnh trung bình giảm xuống
- [ ] Số lần người dùng đăng nhập giảm đi
> Hàng đợi dồn lại.

## Message cứ lỗi mãi sau maxReceiveCount lần thì đi đâu?
- [x] Dead-letter queue
- [ ] Đầu hàng đợi chính để ưu tiên
- [ ] Bảng nghiệp vụ trong database
- [ ] Cache của load balancer
> DLQ để điều tra mà không chặn việc khác.
