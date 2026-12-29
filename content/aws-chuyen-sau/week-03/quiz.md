---
title: Test tuần 3: Compute
---

## Họ instance "t" có đặc điểm nào?
- [x] CPU dạng burst dùng credit, hợp tải nhẹ hoặc dev
- [ ] CPU cố định ở mức tối đa, hợp tải nặng chạy đều
- [ ] Nhiều bộ nhớ so với CPU, hợp database và cache
- [ ] Có đĩa NVMe gắn sẵn, hợp tải đọc ghi nhiều
> Họ t dùng cơ chế CPU credit; hết credit thì bị bóp hiệu năng (standard) hoặc bị tính thêm phí (unlimited). Nhiều bộ nhớ là họ `r`, đĩa gắn sẵn là họ `i` hoặc loại có chữ `d`.

## Dữ liệu trên instance store sẽ ra sao khi máy bị dừng hoặc hỏng?
- [x] Mất
- [ ] Giữ nguyên
- [ ] Tự chép sang EBS
- [ ] Chỉ mất khi hỏng
> Instance store gắn vật lý và tạm thời; dữ liệu cần bền phải để ở EBS, S3 hoặc DB. Khởi động lại (reboot) thì còn, nhưng dừng rồi chạy lại là sang máy vật lý khác.

## Cách trả tiền nào hợp nhất cho tải xử lý lô chịu được bị ngắt?
- [x] Spot
- [ ] Reserved
- [ ] On-Demand
- [ ] Dedicated Host
> Spot rẻ nhưng có thể bị thu hồi sau 2 phút báo trước. Dedicated Host là để đáp ứng bản quyền hoặc tuân thủ, và đắt nhất.

## Vì sao nên bật health check kiểu ELB cho Auto Scaling Group?
- [x] Máy còn chạy nhưng ứng dụng treo vẫn bị phát hiện và thay thế
- [ ] Máy bị hỏng phần cứng được phát hiện sớm hơn vài phút
- [ ] ALB ngừng gửi request tới máy hỏng, còn ASG giữ nguyên máy đó
- [ ] Máy mới được nhận lưu lượng ngay mà không phải chờ khởi động
> Health check EC2 chỉ biết máy còn sống, không biết ứng dụng có phục vụ được hay không. Hỏng phần cứng thì health check EC2 mặc định đã thấy.

## Điều kiện nào cần để ứng dụng scale ngang tốt?
- [x] Stateless: session và file nằm ở dịch vụ dùng chung
- [ ] Sticky: mỗi người dùng gắn với đúng một máy
- [ ] Vertical: mỗi máy đủ lớn để chịu đỉnh tải
- [ ] Warm: mỗi máy giữ sẵn cache và session riêng
> Máy nào cũng phải thay thế được; trạng thái đặt ở Redis, DB hoặc S3. Sticky session chia không đều và mất phiên khi máy bị gỡ.

## Cold start của Lambda là gì?
- [x] Thời gian tạo môi trường thực thi mới khi chưa có môi trường nóng
- [ ] Thời gian hàm chờ tới lượt khi đã vượt giới hạn concurrency
- [ ] Thời gian gọi database lần đầu trong một môi trường đã nóng
- [ ] Thời gian hàm bị đóng băng ở giữa hai lần gọi liên tiếp
> Khởi tạo runtime và mã lần đầu làm yêu cầu đầu chậm hơn. Vượt giới hạn concurrency thì bị từ chối (`429`), không phải chậm khởi động.

## Khởi tạo client SDK nên đặt ở đâu trong hàm Lambda?
- [x] Ngoài handler, để dùng lại giữa các lần gọi
- [ ] Trong handler, để mỗi lần gọi có client mới
- [ ] Trong một layer, để không tính vào cold start
- [ ] Trong biến môi trường, để đổi khi cần
> Môi trường được tái sử dụng nên khởi tạo ngoài handler tiết kiệm thời gian. Layer chỉ chứa mã dùng chung, việc khởi tạo vẫn chạy ở môi trường.

## Với yêu cầu mất hơn 30 giây, mẫu thiết kế phù hợp với API là gì?
- [x] Trả 202 kèm mã công việc, xử lý bất đồng bộ, client hỏi lại hoặc nhận thông báo
- [ ] Tăng timeout ở client và API Gateway rồi xử lý đồng bộ cho tới khi có kết quả
- [ ] Trả 200 ngay kèm kết quả rỗng, client tải lại trang để thấy kết quả
- [ ] Trả 504 kèm Retry-After, client gửi lại đúng yêu cầu cho tới khi xong
> API Gateway có giới hạn thời gian; việc dài nên chạy nền. Gửi lại yêu cầu là khởi động lại công việc từ đầu, còn hỏi theo mã thì không.

## Web tải đều đặn suốt năm trên EC2. Giảm giá hợp lý?
- [x] Savings Plans
- [ ] Spot cho toàn bộ
- [ ] On-Demand có Auto Scaling
- [ ] Dedicated Instance
> Cam kết cho phần tải nền. Auto Scaling bớt được máy thừa, nhưng tải đều thì không có gì để bớt.

## Tải tăng đúng 8 giờ mỗi sáng, máy mới cần 5 phút. Kiểu co giãn?
- [x] Scheduled tăng trước 8 giờ
- [ ] Target tracking theo CPU 50%
- [ ] Step scaling với bước lớn
- [ ] Tăng cooldown sau mỗi lần thêm
> Biết trước thì tăng trước. Hai kiểu kia chỉ phản ứng khi tải đã lên, rồi còn chờ 5 phút.

## Đổi AMI cho cả ASG không gián đoạn. Dùng gì?
- [x] Instance Refresh
- [ ] Sửa AMI trên từng máy đang chạy
- [ ] Đổi `desired` về 0 rồi tăng lại
- [ ] Reboot lần lượt từng máy
> Thay theo lô, giữ tỉ lệ máy khỏe. Máy đang chạy không đổi AMI được, reboot vẫn là AMI cũ.

## Lambda đặt trong VPC không gọi được API ngoài. Vì sao?
- [x] Thiếu đường ra qua NAT
- [ ] Execution role thiếu quyền ra Internet
- [ ] Security group chặn chiều ra theo mặc định
- [ ] Subnet phải là public thì hàm mới ra được
> Hàm trong VPC không tự có Internet. Đặt hàm ở subnet public cũng không ra được, vì hàm không có IP public.

## Hàm xử lý S3 lỗi sau các lần thử lại, sự kiện biến mất. Cần gì?
- [x] DLQ hoặc destination cho lỗi
- [ ] Tăng timeout của hàm
- [ ] Versioning cho bucket
- [ ] Provisioned concurrency
> Gọi bất đồng bộ cần nơi giữ sự kiện hỏng. Versioning giữ file, không giữ lại sự kiện đã báo.

## Hàm quan trọng bị hàm khác chiếm hết concurrency. Sửa?
- [x] Reserved concurrency
- [ ] Provisioned concurrency cho hàm kia
- [ ] Tăng bộ nhớ của hàm quan trọng
- [ ] Đưa hàm quan trọng vào VPC
> Chừa riêng phần cho hàm quan trọng. Đặt reserved cho hàm quan trọng thì phần đó không ai khác lấy được.

## API cần API key và hạn mức theo khách hàng. Chọn kiểu nào?
- [x] REST API
- [ ] HTTP API
- [ ] WebSocket API
- [ ] Lambda function URL
> Usage plan thuộc REST API. HTTP API rẻ hơn nhưng không có API key và usage plan.

## Token Cognito cần kiểm ở HTTP API mà không viết hàm. Dùng?
- [x] JWT authorizer
- [ ] Lambda authorizer
- [ ] IAM authorizer
- [ ] API key
> Kiểm chữ ký và claim sẵn có. Lambda authorizer làm được nhưng phải tự viết và tự kiểm.

## Ứng dụng ASP.NET nguyên khối, tải đều và cao. Nên chạy đâu?
- [x] Container trên ECS Fargate
- [ ] Lambda, mỗi endpoint một hàm
- [ ] Lambda có provisioned concurrency
- [ ] EC2 Spot trong một AZ
> Chạy nguyên khối, ít phải sửa. Tải đều và cao là lúc Lambda đắt hơn container.

## Máy `t3` chậm hẳn sau một giờ tải nặng. Nghi gì?
- [x] Hết CPU credit
- [ ] Hết IOPS của ổ gốc
- [ ] Security group giới hạn băng thông
- [ ] Máy bị AWS chuyển sang phần cứng khác
> Họ t là CPU burst. Xem `CPUCreditBalance` về 0 là xác nhận được.

## User data được sửa rồi khởi động lại máy nhưng không chạy lại. Vì sao?
- [x] Mặc định chỉ chạy ở lần khởi động đầu
- [ ] User data chỉ sửa được khi tạo máy
- [ ] Reboot giữ bản cũ, phải stop rồi start
- [ ] Script lỗi nên bị bỏ qua
> Nên dùng AMI hoặc Launch Template mới. Muốn sửa thì phải stop máy, nhưng start lại vẫn không tự chạy.

## Chạy 1.000 Lambda đồng thời làm database hết kết nối. Hai biện pháp?
- [x] Đặt trần concurrency và dùng RDS Proxy
- [ ] Tăng `max_connections` và tăng bộ nhớ Lambda
- [ ] Thêm read replica và bật Multi-AZ
- [ ] Provisioned concurrency và giảm timeout
> Giới hạn số kết nối và gộp kết nối. Provisioned concurrency giữ môi trường sống lâu hơn, càng giữ nhiều kết nối.

## Spot phù hợp với việc nào?
- [x] Worker đọc queue, chạy lại được
- [ ] Database chính một máy duy nhất
- [ ] Máy giữ phiên trong bộ nhớ
- [ ] Job không lưu tiến độ chạy 20 giờ

> Mất máy không được làm mất việc.

## Instance store và EBS khác nhau cốt lõi?
- [x] Instance store mất dữ liệu khi máy dừng
- [ ] EBS chỉ đọc được, không ghi được
- [ ] Instance store sao lưu tự động hằng ngày
- [ ] EBS gắn cứng vào phần cứng của máy chủ

> Instance store nhanh nhưng tạm.

## ALB health check path trỏ vào trang gọi database. Database chậm thì sao?
- [x] Mọi máy bị coi là hỏng cùng lúc
- [ ] Chỉ máy đang chậm nhất bị thay
- [ ] ALB chuyển sang health check EC2
- [ ] ASG tăng thêm máy database

> Health check nên nông; lỗi phụ thuộc dùng alarm.

## Cold start giảm được bằng cách nào?
- [x] Gói nhỏ, khởi tạo gọn, provisioned concurrency
- [ ] Giảm bộ nhớ hàm xuống mức thấp nhất
- [ ] Đặt timeout của hàm ngắn hơn cho mỗi lần gọi tới
- [ ] Gọi hàm bất đồng bộ thay vì đồng bộ

> Bớt bộ nhớ còn làm CPU yếu đi.

## Lambda đọc SQS, visibility timeout ngắn hơn thời gian xử lý. Hậu quả?
- [x] Message được giao lại khi đang xử lý
- [ ] Message bị xóa trước khi xử lý xong
- [ ] Lambda tự tăng timeout cho khớp
- [ ] Queue ngừng gửi message mới

> Visibility timeout phải dài hơn đáng kể.

## REST API và HTTP API: chọn HTTP API khi nào?
- [x] Cần proxy đơn giản, rẻ, có JWT
- [ ] Cần usage plan theo API key
- [ ] Cần cache phản hồi tại Gateway
- [ ] Cần biến đổi request bằng mapping

> HTTP API ít tính năng hơn nhưng rẻ và đơn giản.

## Ứng dụng cần kết nối TCP mở lâu hàng giờ. Lambda hợp không?
- [x] Không, mỗi lần gọi có giới hạn thời gian
- [ ] Có, nếu đặt bộ nhớ đủ lớn cho hàm
- [ ] Có, nếu bật thêm provisioned concurrency
- [ ] Không, vì Lambda không có mạng ra

> Tiến trình sống lâu hợp với container hoặc máy.

## Máy T với unlimited mode chạy CPU cao liên tục. Rủi ro?
- [x] Phát sinh phí vượt credit
- [ ] Máy bị tắt khi hết credit
- [ ] CPU bị hạ về mức nền
- [ ] Ổ đĩa bị giảm IOPS

> Tải đều và cao nên dùng họ M hay C.
