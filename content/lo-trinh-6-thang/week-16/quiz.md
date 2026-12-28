---
title: Test tuần 16: AWS triển khai ứng dụng
---

## Migration production nên chạy thế nào?
- [x] Qua pipeline, có backup và kế hoạch lùi
- [ ] Gõ tay trực tiếp
- [ ] Mỗi instance tự chạy đồng thời
- [ ] Không cần thử
> Tránh chạy đua và thao tác nhầm.

## Đổi tên cột không downtime theo cách nào?
- [x] Expand rồi contract qua nhiều bước
- [ ] Đổi tên ngay giờ cao điểm
- [ ] Xóa bảng
- [ ] Tắt API
> Code cũ và mới cùng chạy được.

## Upload file lớn lên S3 nên đi đường nào?
- [x] Client dùng presigned URL
- [ ] Qua API rồi giữ trong RAM
- [ ] Lưu base64 vào DB
- [ ] Gửi email
> API chỉ cấp quyền.

## Giới hạn thời gian chạy tối đa của một lần gọi Lambda?
- [x] 15 phút
- [ ] 1 phút
- [ ] 24 giờ
- [ ] Không giới hạn
> Việc dài hơn cần giải pháp khác.

## Cold start là gì?
- [x] Độ trễ khi Lambda phải tạo môi trường mới
- [ ] Máy chủ quá lạnh
- [ ] Lỗi mạng
- [ ] Hết quota S3
> Ảnh hưởng request đầu.

## Lambda đọc SQS lỗi một phần batch nên làm gì?
- [x] Báo riêng các message lỗi
- [ ] Ném lỗi cho cả batch mãi
- [ ] Bỏ qua hết
- [ ] Xóa queue
> Tránh xử lý lại message đã xong.

## Health check của ALB thất bại liên tục thì sao?
- [x] Ngừng gửi traffic tới target đó
- [ ] Xóa VPC
- [ ] Tăng giá
- [ ] Không gì cả
> ECS còn thay task lỗi.

## Nên đặt cảnh báo chi phí khi nào?
- [x] Trước khi tạo tài nguyên
- [ ] Sau khi nhận hóa đơn
- [ ] Không cần
- [ ] Mỗi năm một lần
> AWS Budgets giúp phát hiện sớm.

## Image build xong thường được đẩy lên đâu trên AWS?
- [x] ECR
- [ ] SQS
- [ ] Route 53
- [ ] CloudWatch
> ECR là registry chứa image.

## Container trên ECS nên truy cập S3 bằng gì?
- [x] Task role
- [ ] Access key trong image
- [ ] Mật khẩu root
- [ ] Bucket để công khai
> Credential tạm thời, không phải xoay tay.

## Vì sao cần health check khi triển khai API?
- [x] Chỉ đưa traffic vào bản đã sẵn sàng
- [ ] Để database tự chạy migration
- [ ] Để giảm kích thước Docker image
- [ ] Để mã hóa dữ liệu trên đường truyền
> Bản lỗi bị loại trước khi nhận request.

## IaC là gì?
- [x] Mô tả hạ tầng bằng code
- [ ] Gõ lệnh tay trên console
- [ ] Viết ứng dụng không cần server
- [ ] Lưu secret trong repository
> Tái tạo được và review được.

## Trước khi migrate database production cần làm gì?
- [x] Backup hoặc snapshot và thử khôi phục
- [ ] Xóa hết index để chạy cho nhanh
- [ ] Tắt log của database hoàn toàn
- [ ] Mở cổng database ra Internet
> Phòng khi migration làm hỏng dữ liệu.

## Expand/contract nghĩa là gì?
- [x] Thêm cái mới, chuyển sang dùng, rồi mới bỏ cũ
- [ ] Xóa cột cũ trước rồi thêm cột mới sau
- [ ] Dừng toàn hệ thống khi đổi schema
- [ ] Tăng rồi giảm số instance database
> App cũ và mới chạy được cùng lúc.

## Đổi tên cột trực tiếp khi rolling deploy gây gì?
- [x] Bản app cũ còn chạy sẽ lỗi
- [ ] Database tự giữ cả hai tên
- [ ] Dữ liệu cột bị xóa sạch
- [ ] Bản app mới không khởi động
> Phiên bản cũ vẫn truy vấn tên cũ.

## CREATE INDEX CONCURRENTLY có ưu điểm gì?
- [x] Không chặn ghi trong lúc tạo index
- [ ] Chạy nhanh hơn tạo index thường
- [ ] Chạy được bên trong một transaction
- [ ] Không tốn thêm dung lượng đĩa
> Đổi lại chậm hơn và không nằm trong transaction.

## Sau khi client PUT file lên S3, API nên làm gì khi xác nhận?
- [x] HeadObject kiểm tra file rồi ghi DB
- [ ] Tin ngay lời client và đánh dấu xong
- [ ] Tải cả file về RAM để đếm byte
- [ ] Công khai bucket để kiểm tra bằng mắt
> Kiểm tra tồn tại, kích thước, loại.

## Trigger nào dùng để chạy Lambda theo lịch?
- [x] EventBridge schedule
- [ ] Security group
- [ ] S3 versioning
- [ ] IAM policy
> Lịch kiểu cron hoặc rate.

## Cold start của Lambda là gì?
- [x] Độ trễ khi khởi tạo môi trường mới
- [ ] Hàm bị dừng vì quá 15 phút
- [ ] Lambda hết dung lượng đĩa tạm
- [ ] Queue không có message nào
> Lần gọi trên môi trường đã ấm thì không chịu.

## Tăng memory cho Lambda còn làm tăng gì?
- [x] CPU được cấp
- [ ] Timeout tối đa
- [ ] Số message trong queue
- [ ] Thời gian lưu log
> CPU tỷ lệ theo memory.

## Vì sao nhiều Lambda đồng thời có thể làm hại PostgreSQL?
- [x] Mỗi môi trường mở kết nối riêng
- [ ] Lambda luôn khóa toàn bộ bảng
- [ ] PostgreSQL không nhận kết nối SSL
- [ ] Lambda xóa index khi khởi động
> Dùng RDS Proxy hoặc giới hạn concurrency.

## AWS khuyến nghị visibility timeout của queue thế nào so với timeout Lambda?
- [x] Ít nhất gấp 6 lần
- [ ] Bằng một nửa
- [ ] Bằng đúng 1 giây
- [ ] Không liên quan
> Để đủ thời gian khi có retry.

## ReportBatchItemFailures giúp gì?
- [x] Chỉ message lỗi trong lô được giao lại
- [ ] Cả lô luôn bị xử lý lại từ đầu
- [ ] Message lỗi bị xóa vĩnh viễn
- [ ] Lambda tự tăng timeout khi lỗi
> Tránh xử lý lại message đã thành công.

## Parameter Store khác Secrets Manager chủ yếu ở điểm nào?
- [x] Rẻ hơn, ít tính năng xoay tự động sẵn
- [ ] Không mã hóa được giá trị nào
- [ ] Không dùng được với IAM role
- [ ] Chỉ lưu được file ảnh lớn
> Secrets Manager có rotation tích hợp, tính phí.

## Vì sao cần đặt retention cho CloudWatch Logs?
- [x] Log giữ vô hạn sẽ tốn tiền dần
- [ ] Log cũ làm API chạy chậm đi
- [ ] Alarm không hoạt động nếu thiếu
- [ ] Lambda không ghi log khi thiếu
> Mặc định không tự hết hạn.

## Cảnh báo nào cho thấy worker đang có message độc?
- [x] DLQ bắt đầu có message
- [ ] Số request GET tăng nhẹ
- [ ] Dung lượng image giảm
- [ ] Số IAM role tăng
> Message thất bại nhiều lần được chuyển vào DLQ.

## LocalStack dùng để làm gì?
- [x] Mô phỏng dịch vụ AWS trên máy
- [ ] Deploy thẳng lên region thật
- [ ] Thay thế cho PostgreSQL
- [ ] Giám sát chi phí tài khoản
> Thử S3, SQS mà không tốn tiền.

## CloudWatch Logs Insights làm được gì?
- [x] Truy vấn log tập trung
- [ ] Tạo VPC và subnet
- [ ] Chạy migration database
- [ ] Build image ứng dụng
> Lọc và thống kê trên log.
