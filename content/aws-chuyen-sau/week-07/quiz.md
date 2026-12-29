---
title: Test tuần 7: Bảo mật và quan sát
---

## Trong mã hóa phong bì (envelope encryption), khóa nào không bao giờ rời KMS?
- [x] KMS key (khóa chính)
- [ ] Data key bản rõ
- [ ] Data key đã mã hóa
- [ ] Khóa công khai của ACM
> Dữ liệu được mã hóa bằng data key; chỉ KMS key dùng để bảo vệ data key và nằm trong KMS. Cả hai dạng data key đều được trả về cho ứng dụng.

## Nên dùng dịch vụ nào cho mật khẩu CSDL cần xoay vòng tự động?
- [x] Secrets Manager
- [ ] Parameter Store
- [ ] AWS KMS
- [ ] AWS Certificate Manager
> Secrets Manager hỗ trợ xoay vòng tự động tích hợp RDS. KMS xoay khóa mã hóa của nó, không xoay mật khẩu database.

## Vì sao nên chạy WAF ở chế độ Count trước khi Block?
- [x] Để kiểm tra có chặn nhầm người dùng thật không
- [ ] Để WAF học dần lưu lượng rồi tự bật Block
- [ ] Để không bị tính phí trong lúc thử
- [ ] Để chặn ở mức nhẹ hơn trước khi chặn hẳn
> Count ghi nhận mà không chặn, giúp tinh chỉnh rule. Count không chặn gì, và người phải đọc kết quả là bạn.

## GuardDuty phát hiện mối đe dọa bằng cách nào?
- [x] Phân tích CloudTrail, VPC Flow Logs, DNS logs mà không cần cài agent
- [ ] Quét các gói cài trên EC2 và image ECR để đối chiếu danh sách CVE
- [ ] Đánh giá cấu hình tài nguyên theo bộ rule bạn tự viết
- [ ] Đọc nội dung object S3 để tìm dữ liệu nhạy cảm
> GuardDuty dùng nguồn log sẵn có của AWS. Lần lượt là việc của Inspector, Config và Macie.

## AWS Config được dùng chủ yếu để làm gì?
- [x] Ghi lịch sử cấu hình và đánh giá tuân thủ bằng rule
- [ ] Ghi lại mọi lời gọi API và người gọi
- [ ] Áp cấu hình chuẩn lên máy chủ và vá theo lịch đã đặt
- [ ] Lưu tham số cấu hình cho ứng dụng
> Config giúp biết cấu hình đang đúng chuẩn hay lệch chuẩn. Lưu tham số ứng dụng là AppConfig hoặc Parameter Store.

## Cảnh báo tốt nên gắn với điều gì?
- [x] Triệu chứng người dùng thấy (tỉ lệ lỗi, độ trễ) và có runbook hành động
- [ ] Từng nguyên nhân có thể gây lỗi (CPU, RAM, đĩa) và gửi cho cả đội
- [ ] Mọi dòng log mức lỗi, để không bỏ sót điều gì xảy ra
- [ ] Chỉ số vượt trung bình tuần trước, để thấy bất thường sớm
> Cảnh báo theo triệu chứng giảm nhiễu và dẫn tới hành động rõ ràng. CPU cao mà người dùng vẫn ổn thì không đáng gọi ai dậy lúc nửa đêm.

## Error budget của SLO 99,9% trong 30 ngày xấp xỉ bao nhiêu?
- [x] Khoảng 43 phút
- [ ] Khoảng 4 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 8,8 giờ
> 0,1% của 43.200 phút là khoảng 43 phút. 8,8 giờ là ngân sách của cả năm, không phải 30 ngày.

## Luồng đăng nhập chuẩn cho ứng dụng web công khai với Cognito là gì?
- [x] Authorization Code với PKCE
- [ ] Implicit với access token
- [ ] Client Credentials
- [ ] Resource Owner Password
> Code + PKCE tránh lộ token trên URL và an toàn cho client công khai. Implicit từng được dùng cho SPA nhưng nay không còn được khuyến nghị.

## Lưu mật khẩu database có xoay vòng tự động. Dịch vụ?
- [x] Secrets Manager
- [ ] SSM Parameter Store
- [ ] AWS AppConfig
- [ ] KMS key rotation
> Có sẵn cơ chế rotation. Parameter Store giữ được `SecureString` nhưng không tự xoay.

## Chứng chỉ TLS cho ALB, tự gia hạn. Dùng?
- [x] ACM
- [ ] Secrets Manager
- [ ] IAM server certificate
- [ ] AWS Private CA
> ACM cấp và gia hạn. Chứng chỉ tải lên IAM thì phải tự gia hạn; CA riêng thì trình duyệt không tin.

## Cấu hình không bí mật, rẻ, phân cấp theo môi trường. Nơi lưu?
- [x] SSM Parameter Store
- [ ] Secrets Manager
- [ ] DynamoDB
- [ ] Biến môi trường trong image
> Parameter Store hợp cho cấu hình. Để trong image thì mỗi môi trường phải build một bản.

## Chống tấn công khối lượng lớn tầng mạng mặc định. Dịch vụ?
- [x] Shield Standard
- [ ] Shield Advanced
- [ ] AWS WAF
- [ ] Network Firewall
> Bật sẵn, không thêm phí. WAF lọc request HTTP; Shield Advanced thì phải trả phí tháng.

## Tìm dữ liệu cá nhân nằm trong bucket. Dịch vụ?
- [x] Macie
- [ ] Inspector
- [ ] GuardDuty
- [ ] Access Analyzer
> Quét nhận diện dữ liệu nhạy cảm. Access Analyzer cho biết bucket mở cho ai, không biết bên trong có gì.

## Gom phát hiện bảo mật nhiều dịch vụ về một nơi. Dùng?
- [x] Security Hub
- [ ] Detective
- [ ] Config aggregator
- [ ] CloudTrail Lake
> Tổng hợp và chấm theo chuẩn. Config aggregator gom cấu hình, không gom phát hiện của GuardDuty hay Inspector.

## Log JSON có `traceId` giúp gì?
- [x] Lọc mọi dòng của một request
- [ ] Nén log nhỏ hơn
- [ ] Ẩn dữ liệu nhạy cảm
- [ ] Giảm số dòng phải ghi
> Truy vấn theo trường. Giá trị rõ nhất khi request đi qua nhiều dịch vụ.

## Alarm kêu mỗi đêm mà không ai cần làm gì. Xử lý?
- [x] Sửa ngưỡng hoặc bỏ
- [ ] Chuyển sang kênh ít người xem
- [ ] Tăng tần suất để chắc chắn
- [ ] Tắt thông báo ban đêm
> Alarm phải dẫn tới hành động. Chuyển kênh hay tắt đêm thì alarm thật lẫn trong đó cũng bị lỡ.

## Đã tiêu hết error budget giữa tháng. Đội nên?
- [x] Ưu tiên ổn định hơn tính năng
- [ ] Nới SLO cho đủ tới cuối tháng
- [ ] Dừng đo cho tới tháng sau
- [ ] Phát hành nhanh để sớm có bản sửa
> Budget là công cụ ra quyết định. Nới mục tiêu mỗi khi vượt thì SLO không còn ý nghĩa.

## Log debug đầy đủ ở 500 request/giây làm hóa đơn tăng. Sửa?
- [x] Hạ mức log và lấy mẫu
- [ ] Giảm retention còn 1 ngày
- [ ] Chuyển log sang Region khác
- [ ] Gộp mọi log vào một group
> Phí theo dung lượng nạp. Retention ngắn giảm phí lưu, còn phí nạp vào là phần lớn thì giữ nguyên.

## Quyền đọc dữ liệu của hàm nên viết thế nào?
- [x] Đúng action trên đúng ARN
- [ ] `*` trên đúng ARN
- [ ] Đúng action trên `*`
- [ ] `ReadOnlyAccess` do AWS quản lý
> Ít quyền nhất. Đúng action mà trên `*` thì hàm đọc được dữ liệu của mọi bảng.

## WAF đặt được trước tài nguyên nào?
- [x] ALB, CloudFront, API Gateway
- [ ] EC2, NLB, NAT Gateway
- [ ] RDS, ElastiCache, S3
- [ ] VPC, subnet, route table
> WAF lọc lớp 7 ở các cửa đó. NLB làm ở tầng 4 nên WAF không gắn vào được.

## Role có `kms:Decrypt` nhưng key policy không cho phép tài khoản dùng IAM. Kết quả?
- [x] Bị từ chối
- [ ] Được phép vì IAM đã cho
- [ ] Được phép sau 24 giờ
- [ ] Chỉ mã hóa được
> Key policy là cửa đầu tiên của KMS.

## Ba thứ: bí mật database, cờ tính năng, chứng chỉ ALB. Nơi đặt?
- [x] Secrets Manager, Parameter Store, ACM
- [ ] Parameter Store, ACM, Secrets Manager
- [ ] ACM, Secrets Manager, KMS
- [ ] KMS, ACM, Parameter Store
> Mỗi dịch vụ một loại dữ liệu.

## Phòng thủ nhiều lớp nghĩa là gì?
- [x] Một lớp thủng vẫn còn lớp khác
- [ ] Mọi lớp dùng chung một khóa
- [ ] Chỉ cần lớp ngoài thật mạnh
- [ ] Mỗi lớp do một Region lo
> Không tin vào một biện pháp duy nhất.

## CloudTrail và CloudWatch Logs khác nhau cốt lõi?
- [x] Ai gọi API gì, và ứng dụng ghi gì
- [ ] Cái đầu cho ứng dụng, cái sau cho IAM
- [ ] Cả hai chỉ lưu chỉ số
- [ ] Cái đầu chỉ lưu một giờ
> Trail phục vụ kiểm toán hành động AWS.

## Muốn biết SLO có nguy cơ vỡ sớm. Cảnh báo theo?
- [x] Tốc độ tiêu error budget
- [ ] Tổng số request cả tháng
- [ ] CPU của máy lớn nhất
- [ ] Số log mỗi phút
> Burn rate cao báo trước khi hết ngân sách.

## Token truy cập sống 24 giờ. Đánh đổi?
- [x] Lộ thì bị dùng rất lâu
- [ ] Người dùng phải đăng nhập mỗi phút
- [ ] API không kiểm được chữ ký
- [ ] Refresh token ngừng hoạt động
> Access token nên ngắn, refresh token lo phiên dài.

## Log request đầy đủ gồm header `Authorization`. Vấn đề?
- [x] Token nằm trong log ai đọc cũng dùng được
- [ ] Log không nhận chuỗi dài
- [ ] CloudWatch tính giá gấp đôi theo header
- [ ] Request bị chậm một giờ
> Phải che hoặc bỏ trường nhạy cảm.

## Security Hub tự sửa lỗ hổng không?
- [x] Không, nó gom và chấm phát hiện
- [ ] Có, sửa mọi cấu hình sai
- [ ] Có, nhưng chỉ cho S3
- [ ] Không, nó chỉ lưu log ứng dụng
> Muốn tự sửa phải nối qua EventBridge và tự động hóa.
