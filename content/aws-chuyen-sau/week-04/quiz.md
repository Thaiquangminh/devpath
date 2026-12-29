---
title: Test tuần 4: Container trên AWS
---

## Tag nào tốt nhất để triển khai image lên production?
- [x] Tag theo commit hoặc phiên bản, bất biến
- [ ] latest, vì luôn là bản mới nhất đã qua kiểm thử
- [ ] Tag theo môi trường như prod, ghi đè mỗi lần
- [ ] Tag theo ngày phát hành, dễ đọc và dễ nhớ
> Tag cố định giúp biết chính xác đang chạy gì và rollback được. Tag `prod` bị ghi đè nên không biết hôm qua chạy gì.

## Trong ECS, role nào dùng để ECS kéo image và đọc secret khi khởi động?
- [x] Task execution role
- [ ] Task role
- [ ] ECS service-linked role
- [ ] EC2 instance profile
> Execution role dành cho ECS; task role dành cho mã chạy trong container. Service-linked role để ECS quản lý ENI và load balancer.

## Trong ECS, role nào dùng để mã của bạn đọc bucket S3?
- [x] Task role
- [ ] Task execution role
- [ ] ECS service-linked role
- [ ] Role của pipeline
> Task role cấp quyền cho ứng dụng bên trong task. Cấp nhầm vào execution role là lỗi `AccessDenied` hay gặp nhất với ECS.

## Chế độ mạng awsvpc của ECS có nghĩa là gì?
- [x] Mỗi task có interface mạng và IP riêng trong subnet, dùng security group riêng
- [ ] Các task trên một máy dùng chung IP của máy, phân biệt nhau bằng cổng động
- [ ] Mỗi task có mạng ảo Docker riêng, đi ra ngoài qua NAT của máy chủ
- [ ] Mỗi service có một IP cố định dùng chung cho mọi task của service đó
> awsvpc cho từng task một ENI, thuận tiện áp security group chi tiết. Cổng động và NAT của máy là kiểu `bridge`.

## Task Fargate ở subnet private kẹt PENDING vì không kéo được image. Nguyên nhân thường gặp là gì?
- [x] Thiếu NAT Gateway hoặc các VPC endpoint cho ECR, logs và S3
- [ ] Thiếu task role có quyền đọc ECR, logs và S3
- [ ] Thiếu Internet Gateway trong route của subnet private
- [ ] Security group của task chưa mở cổng 443 chiều vào
> Task cần đường tới ECR và S3 (layer) và logs để khởi động. Kéo image dùng execution role và chỉ cần chiều ra.

## Chọn mặc định hợp lý cho đội nhỏ chạy một dịch vụ web trong container?
- [x] ECS Fargate
- [ ] EKS có node group
- [ ] ECS trên EC2
- [ ] Docker trên một EC2
> ECS Fargate ít việc vận hành nhất; EKS chỉ khi có lý do cụ thể. ECS trên EC2 rẻ hơn khi tải lớn, nhưng phải tự vá và co giãn máy.

## Mẫu thay đổi cơ sở dữ liệu an toàn khi hai phiên bản mã chạy chung một lúc là gì?
- [x] Expand/contract: thêm trước, chuyển dữ liệu, xóa sau ở bản khác
- [ ] Migrate trước khi triển khai: đổi tên và xóa cột trong cùng một bản
- [ ] Migrate sau khi triển khai: chờ mã mới chạy hết rồi mới đổi schema
- [ ] Dual database: mỗi phiên bản mã có một database, gộp lại sau
> Mã cũ vẫn phải chạy được với schema trong suốt quá trình. Đổi trước thì mã cũ hỏng, đổi sau thì mã mới hỏng.

## Ưu điểm lớn nhất của blue/green so với rolling là gì?
- [x] Rollback gần như tức thì bằng cách chuyển lưu lượng về môi trường cũ
- [ ] Tốn ít tài nguyên hơn vì chỉ thay từng phần nhỏ của hệ thống
- [ ] Database không cần tương thích giữa hai phiên bản mã
- [ ] Người dùng được chuyển dần nên lỗi chỉ ảnh hưởng một nhóm nhỏ
> Môi trường cũ vẫn còn nguyên nên chuyển lại rất nhanh, đổi lại tốn tài nguyên tạm thời. Chuyển dần là canary; database dùng chung nên vẫn phải tương thích.

## Task mới dừng với `CannotPullContainerError` ở subnet private. Kiểm tra gì?
- [x] Đường tới ECR, S3 và quyền execution role
- [ ] Task role và quyền đọc bucket của ứng dụng
- [ ] Health check path và cổng của container
- [ ] Bộ nhớ và CPU khai trong task
> Kéo image cần mạng và quyền. Health check sai thì task chạy lên rồi mới bị dừng.

## ECS đưa mật khẩu database vào container đúng cách?
- [x] Mục `secrets` của task
- [ ] Mục `environment` của task
- [ ] Build arg lúc tạo image
- [ ] File `.env` mã hóa trong image
> Giá trị không nằm trong task definition. `environment` nằm nguyên văn trong task definition.

## Ứng dụng bỏ qua `SIGTERM`. Khi deploy điều gì xảy ra?
- [x] Request dở bị cắt khi hết `stopTimeout`
- [ ] ECS chờ tới khi request xong
- [ ] Task được chuyển sang máy khác
- [ ] Task bị dừng ngay, không chờ
> Hết giờ thì bị giết. Mặc định ECS chờ 30 giây rồi gửi `SIGKILL`.

## Đặt task sau ALB với `awsvpc` trên Fargate, target group kiểu gì?
- [x] ip
- [ ] instance
- [ ] lambda
- [ ] alb
> Mỗi task có IP riêng. Trên Fargate không có EC2 instance nào của bạn để đăng ký.

## Service cần thêm task theo lượng request mỗi target. Dùng chỉ số?
- [x] `RequestCountPerTarget`
- [ ] `HealthyHostCount`
- [ ] `TargetResponseTime`
- [ ] `ActiveConnectionCount`
> Target tracking theo tải thật. Độ trễ có thể tăng vì database chậm, khi đó thêm task không giúp.

## Lambda muốn chuyển 10% lưu lượng sang phiên bản mới. Dùng gì?
- [x] Alias có trọng số
- [ ] Hai biến môi trường
- [ ] Reserved concurrency 10%
- [ ] Layer phiên bản mới
> Alias chia lưu lượng giữa hai phiên bản. Reserved concurrency giới hạn số lần chạy, không chọn phiên bản.

## Rollback mã xong vẫn lỗi vì migration đã xóa cột. Bài học?
- [x] Chỉ xóa cột ở bản sau khi không còn ai dùng
- [ ] Phải sao lưu trước rồi mới xóa cột
- [ ] Phải rollback migration cùng lúc với mã
- [ ] Phải xóa cột vào giờ ít người dùng
> Schema phải tương thích với bản trước. Rollback migration tạo lại được cột nhưng dữ liệu trong đó đã mất.

## Quét image báo 40 CVE. Ưu tiên nào?
- [x] Mức nặng, đã có vá, mã có dùng tới
- [ ] Mức nặng trước, kể cả khi chưa có vá
- [ ] Vá hết 40 rồi mới được phát hành
- [ ] CVE mới công bố gần đây nhất
> Xếp theo rủi ro thật. Chưa có vá thì chỉ giảm nhẹ hoặc theo dõi được, không sửa ngay được.

## Đội đã dùng Helm và operator nhiều năm. Lựa chọn trên AWS?
- [x] EKS
- [ ] ECS Fargate
- [ ] Lambda
- [ ] Elastic Beanstalk
> Có lý do cụ thể và đủ kinh nghiệm. ECS ít việc hơn, nhưng Helm và operator không chạy được trên đó.

## Pod nằm `Pending` dù node còn CPU, lỗi hết địa chỉ IP. Nguyên nhân?
- [x] Hết IP cấp cho Pod
- [ ] `requests` CPU quá cao
- [ ] Security group của node đầy
- [ ] Metrics Server chưa cài
> VPC CNI cấp IP thật cho Pod. `requests` quá cao thì thông báo sẽ là thiếu CPU, không phải thiếu IP.

## Dự án mới định dùng App Runner vào tháng 12/2026. Lưu ý?
- [x] Dịch vụ không nhận khách hàng mới
- [ ] Chỉ chạy được ở một AZ
- [ ] Không hỗ trợ container .NET
- [ ] Phải tự quản máy EC2
> Ngừng nhận mới từ 30/4/2026. Tài liệu cũ vẫn khuyên dùng nên phải kiểm tra tình trạng dịch vụ trước.

## Muốn xem lớp nào làm image .NET to 900 MB. Lệnh?
- [x] `docker history`
- [ ] `docker inspect`
- [ ] `docker images`
- [ ] `docker stats`
> Liệt kê kích thước từng lớp. `docker images` chỉ cho tổng dung lượng.

## Fargate task ở private subnet không NAT, không endpoint. Kéo image ECR?
- [x] Không được
- [ ] Được vì ECR cùng Region
- [ ] Được nhờ execution role
- [ ] Được nếu image công khai nhỏ

> Quyền IAM không thay được đường mạng.

## Ứng dụng nhận `SIGTERM`. Nên làm gì?
- [x] Ngừng nhận mới, làm nốt rồi thoát
- [ ] Thoát ngay lập tức cho deploy nhanh
- [ ] Bỏ qua và chờ `SIGKILL`
- [ ] Khởi động lại chính mình

> ECS chờ `stopTimeout` rồi mới giết.

## Execution role thiếu quyền đọc secret. Triệu chứng?
- [x] Task không khởi động được
- [ ] Ứng dụng chạy, lỗi khi gọi S3
- [ ] ALB trả lỗi 403 cho client
- [ ] Image bị xóa khỏi ECR

> Secret được ECS lấy trước khi container chạy.

## Muốn mỗi service ECS có quyền riêng. Đặt ở đâu?
- [x] Task role riêng cho từng service
- [ ] Instance role chung của cả cụm
- [ ] Execution role chung cho tất cả
- [ ] Access key trong biến môi trường

> Quyền vừa đủ theo từng workload.

## Autoscaling ECS theo CPU nhưng worker chủ yếu đọc SQS và chờ. Chỉ số tốt hơn?
- [x] Số message chờ trên mỗi task
- [ ] Số byte mạng vào của task
- [ ] Dung lượng image trên ECR
- [ ] Số revision của task definition

> Đo đúng lượng việc đang tồn.

## Image chạy bằng user thường, ứng dụng muốn nghe cổng 80. Cách đơn giản?
- [x] Nghe cổng 8080 và map qua ALB
- [ ] Chạy lại container bằng root
- [ ] Bật chế độ privileged
- [ ] Đổi ALB sang NLB

> ALB gửi tới cổng nào cũng được.

## Deploy xong lỗi 5xx tăng. Cơ chế tự quay lại trong ECS dựa vào đâu?
- [x] Circuit breaker hoặc CloudWatch alarm
- [ ] Lifecycle policy của kho image trên ECR
- [ ] Cost Explorer theo ngày
- [ ] Trust policy của task role

> Cần khai tín hiệu lỗi và bật rollback.

## Khi nào chọn EKS thay vì ECS là khó biện minh?
- [x] Một API nhỏ, đội chưa biết Kubernetes
- [ ] Công ty đã chạy nhiều cụm Kubernetes
- [ ] Cần operator sẵn có trong hệ sinh thái
- [ ] Phải chạy cùng cấu hình ở nhiều nơi

> Chi phí học và vận hành lớn hơn lợi ích.
