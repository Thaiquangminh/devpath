---
title: Test tuần 10: Messaging và event-driven systems
---

## Khi nào nên dùng queue thay vì gọi đồng bộ?
- [x] Việc không cần kết quả ngay và cần đệm tải
- [ ] Người dùng cần kết quả ngay để làm bước tiếp
- [ ] Thao tác phải nằm chung một transaction
- [ ] Tải trung bình vượt sức xử lý trong thời gian dài
> Queue tách tốc độ bên gửi và bên nhận.

## At-least-once delivery nghĩa là?
- [x] Message có thể được giao hơn một lần
- [ ] Message được giao đúng một lần
- [ ] Message được giao tối đa một lần
- [ ] Message được giao đúng thứ tự gửi
> Consumer phải idempotent.

## Visibility timeout trong SQS là gì?
- [x] Thời gian message bị ẩn khi đang được xử lý
- [ ] Thời gian message được giữ trong queue
- [ ] Thời gian consumer chờ khi queue đang rỗng
- [ ] Thời gian trì hoãn trước khi message hiện ra
> Không xóa kịp thì message hiện lại.

## Dead-letter queue dùng để làm gì?
- [x] Giữ message xử lý lỗi nhiều lần để điều tra
- [ ] Giữ message đang chờ tới lượt retry
- [ ] Giữ bản sao mọi message đã xử lý xong
- [ ] Giữ message đến sai thứ tự để sắp lại
> Tránh message độc chặn hàng đợi.

## Outbox pattern giải quyết gì?
- [x] Ghi DB và phát event không bị lệch nhau
- [ ] Consumer nhận cùng một event nhiều lần
- [ ] Event đến consumer sai thứ tự phát sinh
- [ ] Producer phải chờ consumer xử lý xong
> Event được ghi cùng giao dịch rồi mới gửi.

## SQS FIFO đảm bảo thứ tự trong phạm vi nào?
- [x] Cùng message group
- [ ] Toàn bộ một FIFO queue
- [ ] Cùng một deduplication id
- [ ] Cùng một lần nhận theo lô
> Group khác nhau xử lý song song.

## Eventual consistency là?
- [x] Các bản dữ liệu sẽ khớp sau một khoảng trễ
- [ ] Mọi bản đọc khớp ngay sau khi ghi commit
- [ ] Người ghi thấy ngay, người khác không bao giờ
- [ ] Các bản chỉ khớp khi chạy job đối soát
> UI cần xử lý khoảng trễ này.

## Consumer chống xử lý trùng bằng cách nào?
- [x] Lưu message id đã xử lý với unique constraint
- [ ] Đặt visibility timeout đủ dài
- [ ] Ack message ngay khi vừa nhận
- [ ] Chỉ chạy một instance consumer
> Ghi id cùng giao dịch nghiệp vụ.

## Queue giúp gì khi tải tăng đột biến?
- [x] Giữ việc lại để consumer xử lý dần
- [ ] Làm mỗi việc được xử lý nhanh hơn
- [ ] Loại bớt việc khi vượt sức xử lý
- [ ] Tự thêm consumer khi hàng đợi dài
> Đó là buffer.

## Visibility timeout của SQS là gì?
- [x] Thời gian message bị ẩn sau khi được nhận
- [ ] Thời gian message được lưu trong queue
- [ ] Thời gian long polling chờ message mới
- [ ] Thời gian trì hoãn trước khi giao lần đầu
> Không xóa kịp thì message hiện lại.

## Visibility timeout ngắn hơn thời gian xử lý thì sao?
- [x] Message bị giao lại và xử lý trùng
- [ ] Message bị chuyển thẳng vào DLQ
- [ ] Lần xử lý đầu bị hủy giữa chừng
- [ ] Message bị xóa khi hết timeout
> Cần đặt lớn hơn thời gian xử lý.

## Long polling có lợi gì?
- [x] Giảm lần gọi rỗng và chi phí
- [ ] Đảm bảo message chỉ được giao một lần
- [ ] Giữ đúng thứ tự trên toàn bộ queue
- [ ] Kéo dài thời gian ẩn của message đã nhận
> WaitTimeSeconds tối đa 20.

## SQS Standard có đặc điểm nào?
- [x] Có thể trùng và không đảm bảo thứ tự
- [ ] Đúng thứ tự, nhưng có thể bị trùng
- [ ] Không trùng, nhưng không đảm bảo thứ tự
- [ ] Đúng thứ tự trong từng message group
> At-least-once, throughput rất cao.

## At-least-once đòi hỏi consumer điều gì?
- [x] Phải idempotent
- [ ] Phải ack trước khi xử lý
- [ ] Phải chạy đúng một instance
- [ ] Phải xử lý đúng thứ tự gửi
> Message có thể đến nhiều lần.

## Nên xóa message khỏi queue vào lúc nào?
- [x] Sau khi xử lý và commit thành công
- [ ] Ngay khi vừa nhận được message
- [ ] Sau khi xử lý, trước khi commit
- [ ] Khi visibility timeout sắp hết
> Xóa sớm mà lỗi thì mất việc.

## Thao tác nào tự nhiên idempotent?
- [x] SET status = 'done'
- [ ] SET balance = balance + 100
- [ ] INSERT dòng log không có khóa
- [ ] Gửi email báo đã hoàn tất
> Gán giá trị cố định chạy lại vẫn như cũ.

## Outbox pattern giải quyết vấn đề gì?
- [x] Ghi DB và phát event bị lệch nhau
- [ ] Consumer xử lý trùng cùng một event
- [ ] Event đến consumer sai thứ tự
- [ ] Broker đầy vì consumer xử lý chậm
> Không có transaction chung giữa DB và broker.

## Trong outbox, event được ghi khi nào?
- [x] Cùng transaction với thay đổi nghiệp vụ
- [ ] Sau khi transaction đã commit xong
- [ ] Transaction riêng ngay trước đó
- [ ] Khi broker xác nhận đã nhận event
> Nhờ đó rollback thì không có event.

## Worker outbox publish xong nhưng chết trước khi đánh dấu thì sao?
- [x] Event được gửi lại, consumer phải chịu trùng
- [ ] Event bị mất vì dòng đã được đọc
- [ ] Transaction nghiệp vụ bị rollback theo
- [ ] Broker từ chối vì đã nhận event đó
> Vì vậy mỗi event cần id.

## MessageGroupId trong SQS FIFO dùng để làm gì?
- [x] Giữ thứ tự trong cùng một nhóm
- [ ] Khử message trùng trong vài phút
- [ ] Chia queue cho nhiều consumer group
- [ ] Đặt mức ưu tiên giữa các message
> Các nhóm khác nhau xử lý song song.

## Dùng một group duy nhất cho mọi message FIFO gây ra gì?
- [x] Mất khả năng xử lý song song
- [ ] Thứ tự giữa các message bị mất
- [ ] Message trùng không còn được khử
- [ ] Message lỗi được tự bỏ qua
> Cả hàng đợi thành một nút cổ chai.

## Làm sao bỏ qua bản cập nhật cũ đến trễ?
- [x] So version hoặc sequence trước khi ghi
- [ ] Ghi đè bằng message đến sau cùng
- [ ] So thời điểm consumer nhận message
- [ ] Tăng visibility timeout lên tối đa
> Version nhỏ hơn hiện tại thì bỏ.

## Eventual consistency nghĩa là gì?
- [x] Tạm lệch nhau nhưng rồi sẽ hội tụ
- [ ] Các bản luôn khớp trong cùng transaction
- [ ] Các bản khớp nếu người dùng tải lại trang
- [ ] Chỉ bản primary đúng, bản khác bỏ được
> Hệ quả của queue, cache, replica.

## "Read your own writes" nghĩa là gì?
- [x] Người vừa ghi phải thấy ngay thay đổi
- [ ] Mọi người đọc đều thấy ngay thay đổi
- [ ] Người dùng chỉ đọc được dữ liệu mình ghi
- [ ] Giao dịch đọc được dữ liệu chưa commit
> Ví dụ đọc từ primary ngay sau khi ghi.

## UI nên làm gì khi thumbnail đang được tạo nền?
- [x] Hiển thị trạng thái đang xử lý
- [ ] Báo lỗi và yêu cầu người dùng tải lại ảnh
- [ ] Giữ request mở cho tới khi có thumbnail
- [ ] Ẩn luôn ảnh vừa đăng khỏi danh sách
> Trạng thái trung gian làm rõ cho người dùng.

## Chỉ số nào cho thấy consumer không theo kịp?
- [x] Backlog và tuổi message cũ nhất tăng
- [ ] Số message gửi vào mỗi giây tăng
- [ ] Số lần long polling trả về rỗng tăng
- [ ] Kích thước trung bình message tăng
> Hàng đợi dồn lại.

## Message cứ lỗi mãi sau maxReceiveCount lần thì đi đâu?
- [x] Dead-letter queue
- [ ] Quay lại đầu queue chính
- [ ] Bị xóa hẳn khỏi SQS
- [ ] Giữ ẩn cho tới hết retention
> DLQ để điều tra mà không chặn việc khác.

## Người dùng cần kết quả kiểm tra mã giảm giá để bấm đặt. Nên đưa qua hàng đợi?
- [ ] Có, vì hàng đợi làm việc kiểm tra chạy nhanh hơn
- [ ] Có, giao diện hỏi lại liên tục cho tới khi có kết quả
- [x] Không, gọi đồng bộ vì bước kế tiếp cần kết quả
- [ ] Không, vì hàng đợi không chở được dữ liệu có số tiền
> Đưa ra queue rồi hỏi lại liên tục là đồng bộ vòng vèo.

## Lấy 10 message một lượt, xử lý lần lượt, mỗi cái 10 giây, visibility 60 giây. Vấn đề?
- [x] Các message cuối hết hạn trước khi tới lượt
- [ ] SQS không cho lấy quá một message mỗi lượt
- [ ] Message đầu bị xoá khi message cuối được xử lý
- [ ] Long polling bị tắt khi lấy theo lô mười cái
> Đồng hồ của cả lô chạy từ lúc nhận. Lấy ít hơn hoặc gia hạn.

## Cần giữ thứ tự theo từng đơn và khử trùng trong vài phút trên SQS. Chọn gì?
- [ ] FIFO dùng chung một group cho mọi đơn
- [ ] Standard với visibility timeout thật dài
- [x] FIFO với `MessageGroupId` là mã đơn
- [ ] Standard và chỉ chạy một consumer duy nhất
> Standard không đảm bảo thứ tự; một group chung làm mất song song.

## Đưa lại 50.000 message từ DLQ sau khi sửa bug. Cách nào?
- [x] Đưa lại từng phần nhỏ và theo dõi
- [ ] Để yên vì broker sẽ tự đưa lại khi bug hết
- [ ] Xoá DLQ rồi chờ người dùng thao tác lại
- [ ] Xả hết một lượt cho xong sớm nhất có thể
> Xả hết dễ làm sập bên nhận lần nữa.

## Worker outbox chết hai ngày, đơn vẫn tạo bình thường. Cảnh báo nào phát hiện được?
- [x] Tuổi của dòng chưa gửi lâu nhất
- [ ] Tỉ lệ 5xx của API tạo đơn hàng
- [ ] Số message đang nằm trong DLQ
- [ ] Độ dài hàng đợi của consumer
> Không gửi được gì thì queue và DLQ đều trống, API vẫn xanh.

## Một message lỗi trong nhóm có thứ tự. Bỏ nó vào DLQ để đi tiếp thì phải chấp nhận gì?
- [ ] Thứ tự của mọi phân vùng bị xáo trộn
- [x] Có lỗ hổng trong chuỗi của nhóm đó
- [ ] Các message sau bị giao lại từ đầu nhóm
- [ ] Toàn bộ các nhóm khác bị dừng theo
> Chờ thì tắc, bỏ qua thì hổng; không cách nào miễn phí.

## Người vừa sửa hồ sơ phải thấy bản mới, các người khác chấp nhận trễ. Cách nào?
- [ ] Tắt replica trong vài giây sau mỗi lần có ai ghi
- [ ] Chờ replica bắt kịp rồi mới trả response cho mọi ghi
- [ ] Cho mọi người đọc primary để nhất quán tuyệt đối
- [x] Cho riêng người đó đọc từ primary vài giây
> Read your own writes chỉ cần áp cho người vừa ghi.

## Publish trước rồi mới commit, commit thất bại. Hậu quả?
- [x] Consumer xử lý sự kiện của dữ liệu không tồn tại
- [ ] Dữ liệu được ghi nhưng không có sự kiện nào gửi đi
- [ ] Broker thu hồi message khi database rollback
- [ ] Consumer bị chặn cho tới khi commit thành công
> Message đã đi thì không rollback theo database.

## Gọi đồng bộ hợp hơn hàng đợi khi?
- [ ] Việc mất vài phút và có thể thử lại sau
- [ ] Bên nhận thỉnh thoảng ngừng bảo trì lâu
- [ ] Tải tăng vọt theo từng đợt trong ngày
- [x] Người dùng cần kết quả ngay để đi tiếp
> Ví dụ kiểm mật khẩu.

## Fan-out một event tới 3 dịch vụ, một cái sập. Hai cái kia?
- [ ] Bị chặn tới khi nó sống
- [ ] Nhận lỗi từ producer
- [ ] Nhận hai bản mỗi event
- [x] Vẫn nhận bình thường
> Mỗi bên có hàng riêng.

## Ack tự động ngay khi nhận. Rủi ro?
- [x] Mất việc khi consumer chết
- [ ] Hàng đợi đầy rất nhanh
- [ ] Thứ tự bị đảo hoàn toàn
- [ ] Xử lý lặp nhiều lần liền
> At-most-once.

## Message 2 MB chứa ảnh. Cách thường dùng?
- [x] Lưu ảnh vào kho file, gửi khóa
- [ ] Chia ảnh thành 2.000 message
- [ ] Tăng prefetch của consumer
- [ ] Mã hóa Base64 để nhỏ lại
> Claim check.

## Đổi cấu trúc event, consumer cũ còn chạy. Cách an toàn?
- [ ] Đổi kiểu số sang chuỗi
- [ ] Đổi tên trường cho rõ hơn
- [ ] Xóa trường ít được dùng
- [x] Chỉ thêm trường tùy chọn
> Tương thích ngược.

## Độ sâu hàng tăng đều cả ngày. Nghĩa là?
- [ ] Message đang được giao đúng thứ tự
- [ ] Broker đang hoạt động tốt hơn
- [ ] Consumer đang rảnh việc nhiều
- [x] Xử lý không theo kịp đầu vào
> Theo dõi cả tuổi message.

## Consumer gọi API gửi SMS, API có hỗ trợ khóa idempotency. Dùng khóa nào?
- [ ] Sinh mới mỗi lần thử
- [ ] Tên của consumer gọi
- [x] Suy ra từ id của message
- [ ] Thời điểm gọi hiện tại
> Giao lại phải ra cùng khóa.

## Publish sau commit, không outbox. Cửa sổ mất event?
- [x] Chết giữa commit và publish
- [ ] Broker nhận hai lần liên tiếp
- [ ] Consumer ack quá sớm một chút
- [ ] Chết trước khi mở transaction
> Dữ liệu có mà event không.
