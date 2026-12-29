---
title: Test tuần 1: Nền tảng AWS và IAM
---

## Ranh giới chịu lỗi nhỏ nhất mà bạn nên trải workload qua để sống sót khi một trung tâm dữ liệu mất điện là gì?
- [x] Availability Zone (ít nhất 2 AZ)
- [ ] Region (ít nhất 2 Region)
- [ ] Subnet (ít nhất 2 subnet)
- [ ] Loại máy EC2 (ít nhất 2 loại)
> AZ là đơn vị chịu lỗi. Chạy ở 2 AZ trở lên thì mất một AZ vẫn phục vụ được. Hai subnet có thể nằm chung một AZ; hai Region thì sống sót được nhưng lớn và đắt hơn mức cần.

## Theo mô hình trách nhiệm chung, việc nào là của khách hàng?
- [x] Cấu hình IAM và vá hệ điều hành trên EC2
- [ ] Vá phần cứng và hypervisor chạy EC2
- [ ] Vá hệ điều hành bên dưới RDS và Lambda
- [ ] Bảo vệ vật lý và nguồn điện của AZ
> AWS lo bảo mật của đám mây; bạn lo bảo mật trong đám mây: dữ liệu, IAM, mạng, hệ điều hành trên EC2. Với RDS và Lambda thì AWS lo hệ điều hành, khác với EC2.

## Khi một câu lệnh vừa có Allow vừa có Deny rõ ràng cùng khớp, kết quả là gì?
- [x] Bị từ chối, vì Deny luôn thắng
- [ ] Được phép, vì Allow cụ thể hơn thì thắng
- [ ] Tùy câu nào nằm ở policy gắn sau
- [ ] Được phép nếu người gọi là quản trị viên
> Explicit Deny luôn có ưu tiên cao nhất. IAM không xét câu nào cụ thể hơn, khác với cách chọn route.

## Để cho phép tải object từ bucket, Resource của s3:GetObject phải là gì?
- [x] ARN của bucket kèm /* (ví dụ arn:aws:s3:::ten-bucket/*)
- [ ] ARN của bucket, không có gì thêm (ví dụ arn:aws:s3:::ten-bucket)
- [ ] Dấu * kèm điều kiện s3:prefix trỏ tới tên của bucket đó
- [ ] ARN của bucket kèm Region (ví dụ arn:aws:s3:ap-southeast-1::ten-bucket)
> GetObject áp lên đối tượng nên cần /*; ListBucket áp lên chính bucket.

## Vì sao nên dùng role cho ứng dụng chạy trên EC2 thay vì access key?
- [x] Role cấp thông tin đăng nhập tạm thời, tự làm mới, không có bí mật lâu dài để lộ
- [ ] Role có quyền rộng hơn access key nên ứng dụng ít gặp lỗi bị từ chối truy cập
- [ ] Role mã hóa access key trước khi ghi vào file cấu hình nằm trên máy
- [ ] Role không chịu ảnh hưởng của SCP nên chạy được ở mọi tài khoản trong tổ chức
> Thông tin tạm thời hết hạn nhanh và SDK tự lấy; access key dài hạn dễ lộ và khó xoay vòng. Role vẫn cần policy và vẫn chịu SCP.

## SCP làm gì?
- [x] Đặt trần quyền cho tài khoản hoặc OU, nhưng tự nó không cấp quyền
- [ ] Cấp quyền cho mọi user trong tài khoản hoặc OU, khỏi cần gắn policy
- [ ] Đặt trần quyền cho một user hoặc role cụ thể trong tài khoản
- [ ] Ghi lại các lời gọi API vượt quyền trong tài khoản hoặc OU
> SCP chỉ giới hạn; muốn thao tác được vẫn cần policy Allow và không bị SCP chặn. Trần cho một user hoặc role là permission boundary.

## Trust policy của role trả lời câu hỏi nào?
- [x] Ai được phép assume role này
- [ ] Role này được làm gì trên tài nguyên nào
- [ ] Role này bị giới hạn tối đa ở mức nào
- [ ] Phiên của role này kéo dài trong bao lâu
> Trust policy xác định Principal được assume; permission policy xác định quyền sau khi assume. Được làm gì là permission policy, giới hạn tối đa là permission boundary.

## Dịch vụ nào ghi lại ai đã gọi API gì, lúc nào?
- [x] CloudTrail
- [ ] CloudWatch
- [ ] AWS Config
- [ ] X-Ray
> CloudTrail là nhật ký kiểm toán các lời gọi API. Config ghi cấu hình thay đổi ra sao; CloudWatch giữ chỉ số và log ứng dụng.

## Nhà thầu cần đọc một bucket trong hai tuần. Cách cấp an toàn nhất?
- [x] Role tạm thời có điều kiện hết hạn
- [ ] IAM user, nhớ xóa sau hai tuần
- [ ] Presigned URL sống hai tuần cho cả bucket
- [ ] Bucket policy cho phép IP của nhà thầu
> Thông tin tạm thời, giới hạn đúng việc. Presigned URL chỉ cho một object và sống tối đa 7 ngày.

## Access key vừa bị đẩy lên GitHub. Việc đầu tiên?
- [x] Vô hiệu khóa đó
- [ ] Xóa commit trên Git
- [ ] Chuyển kho sang riêng tư
- [ ] Tra CloudTrail
> Khóa phải coi là đã lộ. Bot quét GitHub trong vài phút nên xóa commit thì đã muộn.

## Muốn biết chi phí theo từng dự án trong cùng tài khoản. Cần làm gì sớm?
- [x] Gắn tag nhất quán và bật tag chi phí
- [ ] Đặt tên tài nguyên theo dự án
- [ ] Tạo một budget cho mỗi dự án
- [ ] Bật hóa đơn chi tiết theo giờ
> Cost Explorer lọc được theo tag đã kích hoạt. Budget theo dự án cũng cần tag để biết tiền thuộc về đâu.

## Lỗi ghi: `User ... is not authorized to perform: sqs:SendMessage ... with an explicit deny in a service control policy`. Sửa ở đâu?
- [x] SCP ở Organizations
- [ ] Policy gắn vào user
- [ ] Queue policy của SQS
- [ ] Permission boundary của user
> Thông báo đã chỉ rõ nguồn của Deny. Thêm Allow vào user không thắng được Deny nằm ở SCP.

## Truy cập bucket ở tài khoản khác. Cần gì?
- [x] Cả hai phía đều cho phép
- [ ] Chỉ bucket policy cho phép
- [ ] Chỉ policy của người gọi cho phép
- [ ] Hai tài khoản cùng Organization
> Khác tài khoản thì một phía là không đủ. Một phía là đủ chỉ khi hai bên cùng tài khoản.

## Tài khoản root nên được dùng thế nào?
- [x] Bật MFA, cất đi, chỉ dùng khi bắt buộc
- [ ] Dùng hằng ngày nhưng có mật khẩu mạnh
- [ ] Tạo access key để chạy việc tự động
- [ ] Chia cho hai người quản trị để dự phòng
> Root không bị policy giới hạn. Dự phòng thì nên có role khẩn cấp riêng, không chia root.

## Lập trình viên đăng nhập 3 tài khoản bằng 3 access key trên máy. Cải thiện?
- [x] IAM Identity Center
- [ ] Dùng chung một access key cho ba tài khoản
- [ ] Cất ba key trong trình quản lý mật khẩu
- [ ] Xoay cả ba key mỗi 90 ngày
> Đăng nhập một lần, thông tin ngắn hạn. Xoay hay cất kỹ thì vẫn là khóa dài hạn nằm trên máy cá nhân.

## Role được gắn permission boundary chỉ S3, policy cho S3 và EC2. Làm được gì?
- [x] Chỉ S3
- [ ] Cả S3 và EC2
- [ ] Chỉ EC2
- [ ] Không gì cả
> Quyền thực là giao của hai bên. Boundary không cộng thêm quyền và cũng không xóa phần nằm trong trần.

## Muốn kiểm tra tài nguyên nào đang chia sẻ ra ngoài tài khoản. Công cụ?
- [x] IAM Access Analyzer
- [ ] AWS Config aggregator
- [ ] Amazon Inspector
- [ ] IAM credential report
> Nó phân tích policy tài nguyên. Credential report nói về user và khóa, không nói về tài nguyên.

## Chuỗi role (role A assume role B) bị hết hạn sau 1 giờ dù đặt 12 giờ. Vì sao?
- [x] Role chaining tối đa 1 giờ
- [ ] Phiên của role A chỉ đặt 1 giờ
- [ ] SCP giới hạn mọi phiên còn 1 giờ
- [ ] Thiếu MFA nên phiên bị rút ngắn
> Đó là giới hạn khi nối role. Phiên của A dài hơn cũng vậy, vì giới hạn áp cho phiên nối.

## Kiểm toán hỏi ai đã đọc từng file trong bucket nhạy cảm. Cần bật gì?
- [x] CloudTrail data events
- [ ] CloudTrail management events
- [ ] S3 Inventory
- [ ] VPC Flow Logs
> Đọc object là data event, không bật sẵn. Management event chỉ ghi việc tạo, xóa hay đổi cấu hình bucket.

## Một tài nguyên lạ xuất hiện ở Region chưa dùng bao giờ. Hàng rào nào nên có?
- [x] SCP chỉ cho các Region đã chọn
- [ ] Budget cho từng Region
- [ ] Config rule báo tài nguyên lạ
- [ ] Tắt Region mặc định trong CLI
> Chặn từ cấp tổ chức. Budget và Config chỉ báo sau khi tài nguyên đã được tạo.

## Ứng dụng chạy ở hai AZ nhưng database chỉ một máy ở một AZ. AZ đó mất thì sao?
- [x] Ứng dụng còn chạy nhưng không có dữ liệu
- [ ] Cả hệ thống vẫn hoạt động bình thường
- [ ] Database tự chuyển sang AZ còn lại
- [ ] Load balancer lưu tạm dữ liệu thay thế

> Độ sẵn sàng bằng mắt xích yếu nhất.

## Theo mô hình trách nhiệm chung, với Lambda bạn vẫn lo phần nào?
- [x] Mã, quyền IAM và dữ liệu
- [ ] Vá hệ điều hành máy chạy hàm
- [ ] Thay ổ đĩa hỏng trong trung tâm
- [ ] Vá runtime quản lý sẵn hằng tuần

> Dịch vụ quản lý sẵn đẩy phần hạ tầng cho AWS, không đẩy mã và quyền.

## Budget gửi cảnh báo thì tài nguyên có bị dừng không?
- [x] Không, trừ khi cấu hình hành động riêng
- [ ] Có, AWS dừng mọi máy ngay
- [ ] Có, sau 24 giờ không phản hồi
- [ ] Chỉ dừng tài nguyên mới tạo

> Cảnh báo chỉ là thông báo.

## Một đội dùng chung một IAM user "deploy". Vấn đề chính?
- [x] Không truy được ai làm và khó thu hồi
- [ ] IAM user không chạy được lệnh CLI
- [ ] AWS giới hạn một phiên mỗi user
- [ ] User dùng chung bị tính phí cao

> Mỗi người một danh tính, tốt nhất qua Identity Center.

## Trust policy cho `Principal` là `"AWS": "*"` không kèm điều kiện. Nghĩa là?
- [x] Ai ở tài khoản nào cũng có thể thử assume
- [ ] Chỉ user trong tài khoản này assume được
- [ ] Không ai assume được vì thiếu tên cụ thể
- [ ] Chỉ dịch vụ của AWS mới assume được

> Cực kỳ nguy hiểm; phải chỉ rõ principal hoặc điều kiện.

## Gọi API bị từ chối, không thấy Deny nào. Nguyên nhân hợp lý?
- [x] Chưa có Allow nào khớp
- [ ] Mặc định cho phép bị tắt tạm
- [ ] CloudTrail đang chặn lời gọi
- [ ] Region đang hết hạn mức IP

> Không có Allow là từ chối ngầm.

## Muốn chặn mọi tài khoản con tắt CloudTrail. Dùng gì?
- [x] SCP cấm `cloudtrail:StopLogging`
- [ ] Alarm gửi email khi trail tắt
- [ ] IAM group không có quyền CloudTrail
- [ ] Tag bắt buộc trên từng trail

> SCP chặn được cả quản trị viên tài khoản con; alarm chỉ báo sau.

## Có MFA trên user nhưng access key vẫn gọi API được không MFA. Muốn bắt MFA?
- [x] Thêm điều kiện MFA vào policy
- [ ] Đổi mật khẩu Console của user
- [ ] Đặt access key hết hạn một năm
- [ ] Bật log file validation cho trail

> MFA của đăng nhập Console không tự áp cho lời gọi bằng khóa.
