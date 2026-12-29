---
title: Test tuần 16: AWS triển khai ứng dụng
---

## Migration production nên chạy thế nào?
- [x] Qua pipeline, có backup và kế hoạch lùi
- [ ] Chạy tay từ máy dev sau khi test cục bộ xong
- [ ] Để app tự chạy khi khởi động ở mọi task
- [ ] Qua pipeline, lỗi thì chạy script `Down` là đủ
> Tránh chạy đua và thao tác nhầm.

## Đổi tên cột không downtime theo cách nào?
- [x] Expand rồi contract qua nhiều bước
- [ ] `RENAME COLUMN` trong một transaction ngắn
- [ ] Deploy code mới trước, đổi tên cột ngay sau
- [ ] Thêm view trùng tên rồi đổi tên cùng lúc với deploy
> Code cũ và mới cùng chạy được.

## Upload file lớn lên S3 nên đi đường nào?
- [x] Client dùng presigned URL
- [ ] Client gửi qua API, API stream tiếp lên S3
- [ ] Client nhận access key tạm của role API
- [ ] Mở quyền ghi công khai cho một tiền tố riêng
> API chỉ cấp quyền.

## Giới hạn thời gian chạy tối đa của một lần gọi Lambda?
- [x] 15 phút
- [ ] 5 phút
- [ ] 60 phút
- [ ] 29 giây
> Việc dài hơn cần giải pháp khác.

## Cold start là gì?
- [x] Độ trễ khi Lambda phải tạo môi trường mới
- [ ] Độ trễ do database phải mở kết nối đầu tiên
- [ ] Thời gian API Gateway chờ hàm trả lời
- [ ] Độ trễ khi hàm bị bóp vì vượt đồng thời
> Ảnh hưởng request đầu.

## Lambda đọc SQS lỗi một phần batch nên làm gì?
- [x] Báo riêng các message lỗi
- [ ] Ném ngoại lệ để giao lại cả lô
- [ ] Tự xóa cả lô rồi ghi log message lỗi
- [ ] Gửi lại message lỗi vào queue và trả lỗi
> Tránh xử lý lại message đã xong.

## Health check của ALB thất bại liên tục thì sao?
- [x] Ngừng gửi traffic tới target đó
- [ ] ALB tự khởi động lại container đó
- [ ] ALB vẫn gửi nhưng đánh dấu trong log
- [ ] ALB xóa target group khỏi listener
> ECS còn thay task lỗi.

## Nên đặt cảnh báo chi phí khi nào?
- [x] Trước khi tạo tài nguyên
- [ ] Khi hóa đơn đầu tiên đã về
- [ ] Sau khi ứng dụng có người dùng thật
- [ ] Khi tài nguyên đã chạy đủ một tuần
> AWS Budgets giúp phát hiện sớm.

## Image build xong thường được đẩy lên đâu trên AWS?
- [x] ECR
- [ ] S3
- [ ] CodeArtifact
- [ ] Lambda layer
> ECR là registry chứa image.

## Container trên ECS nên truy cập S3 bằng gì?
- [x] Task role
- [ ] Execution role
- [ ] Access key trong biến môi trường
- [ ] Instance profile của cụm
> Credential tạm thời, không phải xoay tay.

## Vì sao cần health check khi triển khai API?
- [x] Chỉ đưa traffic vào bản đã sẵn sàng
- [ ] Để ALB biết nên cấp thêm bộ nhớ
- [ ] Để migration chạy đúng một lần
- [ ] Để log của bản cũ không bị mất
> Bản lỗi bị loại trước khi nhận request.

## IaC là gì?
- [x] Mô tả hạ tầng bằng code
- [ ] Viết code ứng dụng chạy trên hạ tầng
- [ ] Chụp cấu hình từ console để lưu trữ
- [ ] Script tự sửa tài nguyên đang chạy tay
> Tái tạo được và review được.

## Trước khi migrate database production cần làm gì?
- [x] Backup hoặc snapshot và thử khôi phục
- [ ] Bật Multi-AZ là đủ làm đường lùi
- [ ] Viết script `Down` và tin vào nó
- [ ] Tắt app rồi chạy thẳng trên production
> Phòng khi migration làm hỏng dữ liệu.

## Expand/contract nghĩa là gì?
- [x] Thêm cái mới, chuyển sang dùng, rồi mới bỏ cũ
- [ ] Tăng tài nguyên lên rồi thu nhỏ lại sau
- [ ] Đổi trực tiếp rồi mở rộng test sau
- [ ] Chạy migration trong một transaction lớn
> App cũ và mới chạy được cùng lúc.

## Đổi tên cột trực tiếp khi rolling deploy gây gì?
- [x] Bản app cũ còn chạy sẽ lỗi
- [ ] Chỉ bản mới lỗi cho tới khi đủ task
- [ ] Database từ chối lệnh khi còn kết nối
- [ ] Rolling deploy tự dừng bản cũ trước
> Phiên bản cũ vẫn truy vấn tên cũ.

## CREATE INDEX CONCURRENTLY có ưu điểm gì?
- [x] Không chặn ghi trong lúc tạo index
- [ ] Tạo nhanh hơn hẳn bản thường
- [ ] Chạy được bên trong transaction
- [ ] Không để lại gì nếu bị hủy giữa chừng
> Đổi lại chậm hơn và không nằm trong transaction. Nó chậm hơn và có thể để lại index `INVALID`.

## Sau khi client PUT file lên S3, API nên làm gì khi xác nhận?
- [x] HeadObject kiểm tra file rồi ghi DB
- [ ] Tin `key` và kích thước client gửi rồi ghi DB
- [ ] Tải cả file về API rồi tải lên lần nữa
- [ ] Cấp thêm URL đọc để client tự kiểm
> Kiểm tra tồn tại, kích thước, loại.

## Trigger nào dùng để chạy Lambda theo lịch?
- [x] EventBridge schedule
- [ ] S3 event notification
- [ ] SQS delay queue
- [ ] CloudWatch alarm
> Lịch kiểu cron hoặc rate.

## Cold start của Lambda là gì?
- [x] Độ trễ khi khởi tạo môi trường mới
- [ ] Thời gian chờ trong hàng khi bị giới hạn
- [ ] Độ trễ mạng tới region ở xa
- [ ] Thời gian hủy môi trường sau khi rảnh
> Lần gọi trên môi trường đã ấm thì không chịu.

## Tăng memory cho Lambda còn làm tăng gì?
- [x] CPU được cấp
- [ ] Thời gian tối đa một lần chạy
- [ ] Số lần chạy đồng thời
- [ ] Dung lượng gói triển khai
> CPU tỷ lệ theo memory.

## Vì sao nhiều Lambda đồng thời có thể làm hại PostgreSQL?
- [x] Mỗi môi trường mở kết nối riêng
- [ ] Lambda giữ khóa bảng giữa các lần gọi
- [ ] Mỗi lần gọi chạy trong một transaction dài
- [ ] PostgreSQL chặn kết nối từ địa chỉ thay đổi
> Dùng RDS Proxy hoặc giới hạn concurrency.

## AWS khuyến nghị visibility timeout của queue thế nào so với timeout Lambda?
- [x] Ít nhất gấp 6 lần
- [ ] Bằng đúng timeout của hàm
- [ ] Bằng một nửa timeout
- [ ] Bằng thời gian chạy trung bình
> Để đủ thời gian khi có retry.

## ReportBatchItemFailures giúp gì?
- [x] Chỉ message lỗi trong lô được giao lại
- [ ] Cả lô được xóa dù có lỗi
- [ ] Message lỗi vào DLQ ngay lần đầu
- [ ] Hàm được gọi lại cho từng message
> Tránh xử lý lại message đã thành công.

## Parameter Store khác Secrets Manager chủ yếu ở điểm nào?
- [x] Rẻ hơn, ít tính năng xoay tự động sẵn
- [ ] Không mã hóa được giá trị
- [ ] Chỉ đọc được lúc triển khai
- [ ] Không phân quyền riêng được bằng IAM
> Secrets Manager có rotation tích hợp, tính phí.

## Vì sao cần đặt retention cho CloudWatch Logs?
- [x] Log giữ vô hạn sẽ tốn tiền dần
- [ ] CloudWatch tự xóa log sau 7 ngày, mất dấu
- [ ] Log cũ làm truy vấn mới bị từ chối
- [ ] Quá hạn mức thì ứng dụng không ghi được nữa
> Mặc định không tự hết hạn.

## Cảnh báo nào cho thấy worker đang có message độc?
- [x] DLQ bắt đầu có message
- [ ] Visible messages bằng không
- [ ] Số lần gọi Lambda giảm
- [ ] Số message đã xóa tăng
> Message thất bại nhiều lần được chuyển vào DLQ.

## LocalStack dùng để làm gì?
- [x] Mô phỏng dịch vụ AWS trên máy
- [ ] Kiểm quyền IAM như AWS thật
- [ ] Ước tính chi phí trước khi tạo
- [ ] Triển khai stack lên AWS rẻ hơn
> Thử S3, SQS mà không tốn tiền.

## CloudWatch Logs Insights làm được gì?
- [x] Truy vấn log tập trung
- [ ] Đo latency từng đoạn của request
- [ ] Cảnh báo khi vượt ngân sách
- [ ] Lưu log vĩnh viễn không tính phí
> Lọc và thống kê trên log.

## Task mới liên tục khởi động rồi chết, bản cũ vẫn phục vụ. Nhờ thiết lập nào?
- [x] `minimumHealthyPercent` giữ đủ bản cũ
- [ ] `maximumPercent` chặn bản mới nhận traffic
- [ ] Deregistration delay giữ bản cũ lại
- [ ] `stopTimeout` cho bản cũ thêm thời gian
> Bản cũ chỉ bị rút khi bản mới khỏe.

## Đổi tên cột theo expand–contract, khi nào được xóa cột cũ?
- [x] Khi không còn bản nào đọc hay ghi nó
- [ ] Ngay khi code mới đã ghi cả hai cột
- [ ] Sau khi chép xong dữ liệu cũ
- [ ] Sau khi code mới chuyển sang đọc cột mới
> Xóa là bước cuối, khó quay lại.

## API cấp presigned URL. Ai cần quyền `s3:PutObject` trên bucket?
- [x] Role của API đã ký URL
- [ ] Người dùng cầm URL
- [ ] Trình duyệt, qua CORS
- [ ] Bucket policy cho `*`
> URL mang quyền của bên ký.

## Hàm đọc SQS có timeout 60 giây. Visibility timeout nên đặt cỡ nào?
- [x] Khoảng sáu lần timeout của hàm
- [ ] Đúng 60 giây
- [ ] Khoảng bằng nửa timeout của hàm
- [ ] Mười hai giờ
> Để có chỗ cho việc thử lại.

## Lambda xử lý queue làm database quá tải khi dồn việc. Van điều tiết?
- [x] Giới hạn đồng thời tối đa của nguồn SQS
- [ ] Kéo dài thêm visibility timeout của queue
- [ ] Tăng batch size và timeout
- [ ] Đặt `maxReceiveCount` bằng 1
> Queue giữ việc chờ thay vì đổ hết vào database.

## Đổi mật khẩu trong Secrets Manager nhưng task đang chạy vẫn lỗi. Vì sao?
- [x] Biến tiêm lúc khởi động không tự cập nhật
- [ ] Task role chưa được cấp lại quyền
- [ ] Secrets Manager trễ 24 giờ mới áp dụng
- [ ] Execution role bị thu hồi khi xoay
> Cần triển khai lại hoặc đọc bí mật lúc chạy.

## Cảnh báo dựa trên lỗi 5xx không kêu khi toàn hệ thống không nhận request. Bổ sung?
- [x] Kiểm tra từ ngoài và cảnh báo thiếu dữ liệu
- [ ] Đặt `TreatMissingData` là `notBreaching`
- [ ] Hạ ngưỡng 5xx và rút ngắn chu kỳ
- [ ] Cảnh báo CPU thấp trên từng task
> Không có request thì không có lỗi để đếm.

## Hạ tầng tạo tay trên console khó dựng lại. Lợi ích chính của IaC?
- [x] Lặp lại được và xem xét thay đổi như code
- [ ] Chạy rẻ hơn vì tài nguyên được tối ưu
- [ ] Không còn cần quyền IAM khi triển khai
- [ ] Tự phát hiện và sửa lỗi của ứng dụng
> Mô tả hạ tầng nằm trong kho mã.
