---
title: Test tuần 16: AWS triển khai ứng dụng
---

## Migration production nên chạy thế nào?
- [x] Qua pipeline, có backup và kế hoạch lùi
- [ ] Chạy tay từ máy dev sau khi test cục bộ xong
- [ ] Để app tự chạy khi khởi động ở mọi task
- [ ] Qua pipeline, lỗi thì chạy script `Down` là đủ
> Tránh chạy đua và thao tác nhầm. Chạy tay thiếu dấu vết, app tự chạy gây đua nhau, `Down` không đem lại dữ liệu đã mất.

## Đổi tên cột không downtime theo cách nào?
- [x] Expand rồi contract qua nhiều bước
- [ ] `RENAME COLUMN` trong một transaction ngắn
- [ ] Deploy code mới trước, đổi tên cột ngay sau
- [ ] Thêm view trùng tên rồi đổi tên cùng lúc với deploy
> Code cũ và mới cùng chạy được. Đổi tên trực tiếp hay kèm view trong một lần vẫn làm một trong hai bản code hỏng trong lúc chuyển.

## Upload file lớn lên S3 nên đi đường nào?
- [x] Client dùng presigned URL
- [ ] Client gửi qua API, API stream tiếp lên S3
- [ ] Client nhận access key tạm của role API
- [ ] Mở quyền ghi công khai cho một tiền tố riêng
> API chỉ cấp quyền. Đi qua API tốn băng thông và bộ nhớ; đưa khóa hay mở quyền công khai cấp quá rộng.

## Giới hạn thời gian chạy tối đa của một lần gọi Lambda?
- [x] 15 phút
- [ ] 5 phút
- [ ] 60 phút
- [ ] 29 giây
> Việc dài hơn cần giải pháp khác. 29 giây là giới hạn hay gặp của API Gateway.

## Cold start là gì?
- [x] Độ trễ khi Lambda phải tạo môi trường mới
- [ ] Độ trễ do database phải mở kết nối đầu tiên
- [ ] Thời gian API Gateway chờ hàm trả lời
- [ ] Độ trễ khi hàm bị bóp vì vượt đồng thời
> Ảnh hưởng request đầu. Kết nối database, thời gian chờ của gateway và việc bị bóp là các loại trễ khác.

## Lambda đọc SQS lỗi một phần batch nên làm gì?
- [x] Báo riêng các message lỗi
- [ ] Ném ngoại lệ để giao lại cả lô
- [ ] Tự xóa cả lô rồi ghi log message lỗi
- [ ] Gửi lại message lỗi vào queue và trả lỗi
> Tránh xử lý lại message đã xong. Ném lỗi làm giao lại cả lô; tự xóa rồi log làm mất message lỗi; gửi lại rồi trả lỗi sinh bản sao.

## Health check của ALB thất bại liên tục thì sao?
- [x] Ngừng gửi traffic tới target đó
- [ ] ALB tự khởi động lại container đó
- [ ] ALB vẫn gửi nhưng đánh dấu trong log
- [ ] ALB xóa target group khỏi listener
> ECS còn thay task lỗi. ALB chỉ định tuyến, không khởi động container hay xóa target group.

## Nên đặt cảnh báo chi phí khi nào?
- [x] Trước khi tạo tài nguyên
- [ ] Khi hóa đơn đầu tiên đã về
- [ ] Sau khi ứng dụng có người dùng thật
- [ ] Khi tài nguyên đã chạy đủ một tuần
> AWS Budgets giúp phát hiện sớm. Chờ hóa đơn hay người dùng thì tiền đã mất.

## Image build xong thường được đẩy lên đâu trên AWS?
- [x] ECR
- [ ] S3
- [ ] CodeArtifact
- [ ] Lambda layer
> ECR là registry chứa image. S3, CodeArtifact và layer không phải registry image cho ECS.

## Container trên ECS nên truy cập S3 bằng gì?
- [x] Task role
- [ ] Execution role
- [ ] Access key trong biến môi trường
- [ ] Instance profile của cụm
> Credential tạm thời, không phải xoay tay. Execution role dành cho việc kéo image và tiêm secret; khóa trong biến và instance profile không phải cách cho task.

## Vì sao cần health check khi triển khai API?
- [x] Chỉ đưa traffic vào bản đã sẵn sàng
- [ ] Để ALB biết nên cấp thêm bộ nhớ
- [ ] Để migration chạy đúng một lần
- [ ] Để log của bản cũ không bị mất
> Bản lỗi bị loại trước khi nhận request. Health check không cấp bộ nhớ, chạy migration hay giữ log.

## IaC là gì?
- [x] Mô tả hạ tầng bằng code
- [ ] Viết code ứng dụng chạy trên hạ tầng
- [ ] Chụp cấu hình từ console để lưu trữ
- [ ] Script tự sửa tài nguyên đang chạy tay
> Tái tạo được và review được. IaC không phải mã ứng dụng, ảnh chụp cấu hình hay script vá tay.

## Trước khi migrate database production cần làm gì?
- [x] Backup hoặc snapshot và thử khôi phục
- [ ] Bật Multi-AZ là đủ làm đường lùi
- [ ] Viết script `Down` và tin vào nó
- [ ] Tắt app rồi chạy thẳng trên production
> Phòng khi migration làm hỏng dữ liệu. Multi-AZ chép luôn thay đổi hỏng, còn `Down` không khôi phục dữ liệu đã xóa.

## Expand/contract nghĩa là gì?
- [x] Thêm cái mới, chuyển sang dùng, rồi mới bỏ cũ
- [ ] Tăng tài nguyên lên rồi thu nhỏ lại sau
- [ ] Đổi trực tiếp rồi mở rộng test sau
- [ ] Chạy migration trong một transaction lớn
> App cũ và mới chạy được cùng lúc. Đây là thay đổi lược đồ theo bước, không phải chỉnh tài nguyên hay một transaction lớn.

## Đổi tên cột trực tiếp khi rolling deploy gây gì?
- [x] Bản app cũ còn chạy sẽ lỗi
- [ ] Chỉ bản mới lỗi cho tới khi đủ task
- [ ] Database từ chối lệnh khi còn kết nối
- [ ] Rolling deploy tự dừng bản cũ trước
> Phiên bản cũ vẫn truy vấn tên cũ. Bản cũ mới là bản còn dùng tên cũ; database vẫn cho đổi và deploy không biết điều đó.

## CREATE INDEX CONCURRENTLY có ưu điểm gì?
- [x] Không chặn ghi trong lúc tạo index
- [ ] Tạo nhanh hơn hẳn bản thường
- [ ] Chạy được bên trong transaction
- [ ] Không để lại gì nếu bị hủy giữa chừng
> Đổi lại chậm hơn và không nằm trong transaction. Nó chậm hơn và có thể để lại index `INVALID`. Ba ý kia ngược với tính chất thật.

## Sau khi client PUT file lên S3, API nên làm gì khi xác nhận?
- [x] HeadObject kiểm tra file rồi ghi DB
- [ ] Tin `key` và kích thước client gửi rồi ghi DB
- [ ] Tải cả file về API rồi tải lên lần nữa
- [ ] Cấp thêm URL đọc để client tự kiểm
> Kiểm tra tồn tại, kích thước, loại. Giá trị client gửi không đáng tin, và kéo file qua API làm mất lợi ích của presigned URL.

## Trigger nào dùng để chạy Lambda theo lịch?
- [x] EventBridge schedule
- [ ] S3 event notification
- [ ] SQS delay queue
- [ ] CloudWatch alarm
> Lịch kiểu cron hoặc rate. Ba thứ kia phản ứng với sự kiện hay ngưỡng, không phải lịch.

## Cold start của Lambda là gì?
- [x] Độ trễ khi khởi tạo môi trường mới
- [ ] Thời gian chờ trong hàng khi bị giới hạn
- [ ] Độ trễ mạng tới region ở xa
- [ ] Thời gian hủy môi trường sau khi rảnh
> Lần gọi trên môi trường đã ấm thì không chịu. Bị bóp, độ trễ mạng và lúc hủy môi trường không phải cold start.

## Tăng memory cho Lambda còn làm tăng gì?
- [x] CPU được cấp
- [ ] Thời gian tối đa một lần chạy
- [ ] Số lần chạy đồng thời
- [ ] Dung lượng gói triển khai
> CPU tỷ lệ theo memory. Thời gian tối đa, đồng thời và dung lượng gói là các hạn mức riêng.

## Vì sao nhiều Lambda đồng thời có thể làm hại PostgreSQL?
- [x] Mỗi môi trường mở kết nối riêng
- [ ] Lambda giữ khóa bảng giữa các lần gọi
- [ ] Mỗi lần gọi chạy trong một transaction dài
- [ ] PostgreSQL chặn kết nối từ địa chỉ thay đổi
> Dùng RDS Proxy hoặc giới hạn concurrency. Lambda không giữ khóa hay mở transaction dài nếu mã không làm thế; vấn đề là số kết nối.

## AWS khuyến nghị visibility timeout của queue thế nào so với timeout Lambda?
- [x] Ít nhất gấp 6 lần
- [ ] Bằng đúng timeout của hàm
- [ ] Bằng một nửa timeout
- [ ] Bằng thời gian chạy trung bình
> Để đủ thời gian khi có retry. Bằng hoặc nhỏ hơn timeout khiến message bị giao lại khi hàm còn đang chạy.

## ReportBatchItemFailures giúp gì?
- [x] Chỉ message lỗi trong lô được giao lại
- [ ] Cả lô được xóa dù có lỗi
- [ ] Message lỗi vào DLQ ngay lần đầu
- [ ] Hàm được gọi lại cho từng message
> Tránh xử lý lại message đã thành công. Không phải xóa cả lô, đưa thẳng vào DLQ hay gọi hàm từng message.

## Parameter Store khác Secrets Manager chủ yếu ở điểm nào?
- [x] Rẻ hơn, ít tính năng xoay tự động sẵn
- [ ] Không mã hóa được giá trị
- [ ] Chỉ đọc được lúc triển khai
- [ ] Không phân quyền riêng được bằng IAM
> Secrets Manager có rotation tích hợp, tính phí. Parameter Store có `SecureString`, đọc được lúc chạy và phân quyền bằng IAM.

## Vì sao cần đặt retention cho CloudWatch Logs?
- [x] Log giữ vô hạn sẽ tốn tiền dần
- [ ] CloudWatch tự xóa log sau 7 ngày, mất dấu
- [ ] Log cũ làm truy vấn mới bị từ chối
- [ ] Quá hạn mức thì ứng dụng không ghi được nữa
> Mặc định không tự hết hạn. Log mặc định không tự xóa và không chặn ứng dụng ghi hay truy vấn.

## Cảnh báo nào cho thấy worker đang có message độc?
- [x] DLQ bắt đầu có message
- [ ] Visible messages bằng không
- [ ] Số lần gọi Lambda giảm
- [ ] Số message đã xóa tăng
> Message thất bại nhiều lần được chuyển vào DLQ. Ba tín hiệu kia không nói có message thất bại nhiều lần.

## LocalStack dùng để làm gì?
- [x] Mô phỏng dịch vụ AWS trên máy
- [ ] Kiểm quyền IAM như AWS thật
- [ ] Ước tính chi phí trước khi tạo
- [ ] Triển khai stack lên AWS rẻ hơn
> Thử S3, SQS mà không tốn tiền. Nó không kiểm quyền như AWS, không ước tính tiền và không triển khai lên AWS.

## CloudWatch Logs Insights làm được gì?
- [x] Truy vấn log tập trung
- [ ] Đo latency từng đoạn của request
- [ ] Cảnh báo khi vượt ngân sách
- [ ] Lưu log vĩnh viễn không tính phí
> Lọc và thống kê trên log. Đo từng đoạn là tracing, cảnh báo ngân sách là Budgets, và lưu log vẫn tính phí.

## Task mới liên tục khởi động rồi chết, bản cũ vẫn phục vụ. Nhờ thiết lập nào?
- [x] `minimumHealthyPercent` giữ đủ bản cũ
- [ ] `maximumPercent` chặn bản mới nhận traffic
- [ ] Deregistration delay giữ bản cũ lại
- [ ] `stopTimeout` cho bản cũ thêm thời gian
> Bản cũ chỉ bị rút khi bản mới khỏe. `maximumPercent`, deregistration delay và `stopTimeout` không quyết định việc giữ bản cũ tới khi bản mới khỏe.

## Đổi tên cột theo expand–contract, khi nào được xóa cột cũ?
- [x] Khi không còn bản nào đọc hay ghi nó
- [ ] Ngay khi code mới đã ghi cả hai cột
- [ ] Sau khi chép xong dữ liệu cũ
- [ ] Sau khi code mới chuyển sang đọc cột mới
> Xóa là bước cuối, khó quay lại. Còn bản nào ghi hay đọc cột cũ thì xóa sẽ làm nó lỗi.

## API cấp presigned URL. Ai cần quyền `s3:PutObject` trên bucket?
- [x] Role của API đã ký URL
- [ ] Người dùng cầm URL
- [ ] Trình duyệt, qua CORS
- [ ] Bucket policy cho `*`
> URL mang quyền của bên ký. Người cầm URL không cần quyền IAM, CORS không cấp quyền, và không nên mở cho `*`.

## Hàm đọc SQS có timeout 60 giây. Visibility timeout nên đặt cỡ nào?
- [x] Khoảng sáu lần timeout của hàm
- [ ] Đúng 60 giây
- [ ] Khoảng bằng nửa timeout của hàm
- [ ] Mười hai giờ
> Để có chỗ cho việc thử lại. Bằng hoặc ngắn hơn timeout gây xử lý trùng; 12 giờ làm thử lại quá muộn.

## Lambda xử lý queue làm database quá tải khi dồn việc. Van điều tiết?
- [x] Giới hạn đồng thời tối đa của nguồn SQS
- [ ] Kéo dài thêm visibility timeout của queue
- [ ] Tăng batch size và timeout
- [ ] Đặt `maxReceiveCount` bằng 1
> Queue giữ việc chờ thay vì đổ hết vào database. Visibility, batch lớn hay `maxReceiveCount` 1 không giảm số hàm chạy cùng lúc.

## Đổi mật khẩu trong Secrets Manager nhưng task đang chạy vẫn lỗi. Vì sao?
- [x] Biến tiêm lúc khởi động không tự cập nhật
- [ ] Task role chưa được cấp lại quyền
- [ ] Secrets Manager trễ 24 giờ mới áp dụng
- [ ] Execution role bị thu hồi khi xoay
> Cần triển khai lại hoặc đọc bí mật lúc chạy. Không phải quyền bị mất hay trễ 24 giờ: tiến trình vẫn giữ giá trị cũ.

## Cảnh báo dựa trên lỗi 5xx không kêu khi toàn hệ thống không nhận request. Bổ sung?
- [x] Kiểm tra từ ngoài và cảnh báo thiếu dữ liệu
- [ ] Đặt `TreatMissingData` là `notBreaching`
- [ ] Hạ ngưỡng 5xx và rút ngắn chu kỳ
- [ ] Cảnh báo CPU thấp trên từng task
> Không có request thì không có lỗi để đếm. `notBreaching` càng che im lặng, ngưỡng thấp và CPU không phát hiện việc không ai vào được.

## Hạ tầng tạo tay trên console khó dựng lại. Lợi ích chính của IaC?
- [x] Lặp lại được và xem xét thay đổi như code
- [ ] Chạy rẻ hơn vì tài nguyên được tối ưu
- [ ] Không còn cần quyền IAM khi triển khai
- [ ] Tự phát hiện và sửa lỗi của ứng dụng
> Mô tả hạ tầng nằm trong kho mã. IaC không tự làm rẻ, không bỏ IAM và không sửa lỗi ứng dụng.

## Rolling deploy hỏng, muốn tự quay về bản đang chạy tốt. Bật gì?
- [ ] Versioning cho bucket lưu bản build
- [x] Deployment circuit breaker kèm rollback
- [ ] Multi-AZ cho database
- [ ] Auto scaling theo CPU
> Circuit breaker phát hiện task mới không ổn định và quay lại.

## Migration nên chạy trước hay sau khi đổi code, nếu chỉ thêm cột mới tùy chọn?
- [ ] Trong lúc xử lý request đầu tiên
- [x] Trước khi đổi code
- [ ] Sau khi đổi code một ngày
- [ ] Không quan trọng thứ tự
> Code cũ bỏ qua cột mới, code mới cần cột đã có.

## Message độc được chuyển sang đâu?
- [x] Dead-letter queue
- [ ] Log của load balancer
- [ ] Parameter Store
- [ ] Đầu hàng đợi chính
> Nhờ đó nó không chặn và lặp mãi.

## Worker phải idempotent vì?
- [x] Message có thể được giao nhiều lần
- [ ] Database không hỗ trợ transaction cho worker
- [ ] Lambda chỉ chạy một bản mỗi lúc
- [ ] Queue xóa message trước khi giao
> Giao ít nhất một lần là mặc định của queue chuẩn.

## API cần trả URL xem ảnh riêng tư. Cách đúng?
- [ ] Gửi access key cho trình duyệt
- [ ] Chép ảnh vào database
- [x] Cấp presigned GET có hạn ngắn
- [ ] Mở công khai cả bucket
> Quyền tạm thời cho đúng một object.

## Secret được tiêm vào task qua biến môi trường. Xoay secret xong cần?
- [x] Khởi động lại task để nhận giá trị mới
- [ ] Xóa và tạo lại toàn bộ cụm ECS đang chạy
- [ ] Build lại image của ứng dụng
- [ ] Không cần làm gì thêm cả
> Giá trị chỉ được đọc lúc task khởi động.

## Muốn biết request chậm ở API hay ở database. Công cụ giúp nhất?
- [ ] Lifecycle rule
- [x] Trace phân tán
- [ ] Cost allocation tag
- [ ] Báo cáo chi phí
> Trace chia thời gian theo từng chặng.

## Hạ tầng khai báo bằng code được review trong PR. Lợi ích?
- [x] Thấy thay đổi trước khi áp dụng
- [ ] Không cần quyền IAM khi chạy
- [ ] Hạ tầng không bao giờ lỗi
- [ ] Chi phí tự giảm một nửa
> Bản kế hoạch thay đổi và lịch sử git giúp kiểm soát.
