---
title: Test tuần 2: Mạng trên AWS
---

## Điều gì làm cho một subnet trở thành "public"?
- [x] Route table có route 0.0.0.0/0 trỏ tới Internet Gateway
- [ ] Bật tự gán IP public cho máy được tạo trong subnet
- [ ] NACL cho phép lưu lượng vào từ 0.0.0.0/0
- [ ] Có NAT Gateway và Elastic IP đặt trong subnet
> Public hay private do route table quyết định, không do tên. IP public cần cho máy, nhưng thiếu route tới IGW thì gói tin vẫn không đi đâu.

## Một subnet nằm trong phạm vi nào?
- [x] Đúng một Availability Zone
- [ ] Cả VPC, trải qua mọi AZ
- [ ] Hai Availability Zone trở lên
- [ ] Một Region, không gắn với AZ
> Subnet gắn với một AZ; muốn chịu lỗi cần subnet ở nhiều AZ. VPC mới trải qua các AZ của Region; Azure thì subnet trải qua nhiều zone.

## Security group khác NACL ở điểm nào?
- [x] Security group là stateful, NACL là stateless
- [ ] Security group là stateless, NACL là stateful
- [ ] Security group gắn vào subnet, NACL gắn vào máy
- [ ] Security group có Deny, NACL chỉ có Allow
> SG nhớ trạng thái kết nối nên phản hồi tự về; NACL phải mở cả hai chiều. Cả ba câu kia đều nói ngược hai khái niệm.

## Muốn máy ở subnet private tải gói từ Internet nhưng Internet không đi vào được, dùng gì?
- [x] NAT Gateway đặt ở subnet public
- [ ] Internet Gateway gắn vào subnet private
- [ ] NAT Gateway đặt ở subnet private
- [ ] Elastic IP gắn thẳng cho máy
> NAT cho phép chiều ra từ private; không cho kết nối khởi tạo từ ngoài vào. NAT đặt ở subnet private thì chính nó cũng không có đường ra.

## Cách rẻ và riêng tư để máy private truy cập S3 là gì?
- [x] Gateway Endpoint cho S3
- [ ] Interface Endpoint cho S3
- [ ] NAT Gateway ở mỗi AZ
- [ ] Bucket công khai có lọc IP
> Gateway Endpoint miễn phí và giữ lưu lượng trong mạng AWS, giảm phí NAT. Interface Endpoint cũng riêng tư nhưng tính phí theo giờ và theo GB.

## VPC Peering có tính chất nào sau đây?
- [x] Không bắc cầu: A-B và B-C không có nghĩa A tới được C
- [ ] Bắc cầu nếu B bật route: A-B và B-C thì A tới được C
- [ ] Cho phép CIDR trùng nhau, miễn là khác tài khoản
- [ ] Chỉ nối được các VPC cùng một Region và tài khoản
> Peering là 1-1, không transitive, và CIDR hai VPC không được chồng lấn. Peering chạy được khác Region và khác tài khoản.

## Loại load balancer nào định tuyến theo đường dẫn URL?
- [x] Application Load Balancer
- [ ] Network Load Balancer
- [ ] Gateway Load Balancer
- [ ] Classic Load Balancer
> ALB làm việc ở tầng 7 nên định tuyến theo host, path, header. NLB làm ở tầng 4 nên không nhìn thấy URL.

## Khi trỏ tên miền gốc (ví dụ example.com) tới ALB trong Route 53, nên dùng bản ghi nào?
- [x] Alias
- [ ] CNAME
- [ ] A có IP tĩnh
- [ ] TXT
> CNAME không được đặt ở gốc tên miền; Alias thì được và truy vấn miễn phí. IP của ALB thay đổi nên bản ghi A ghi cứng sẽ hỏng.

## API ở subnet private cần gọi cổng thanh toán ngoài Internet. Cần gì?
- [x] NAT Gateway và route tới nó
- [ ] Internet Gateway và IP private
- [ ] Interface Endpoint cho cổng thanh toán
- [ ] VPC peering với bên thanh toán
> NAT cho đi ra mà không cho vào. Interface Endpoint chỉ dùng được khi bên kia có mở PrivateLink.

## Một NAT ở AZ-a phục vụ cả hai AZ. AZ-a mất thì sao?
- [x] Máy ở AZ-b cũng mất đường ra
- [ ] NAT tự chuyển sang AZ-b
- [ ] Máy ở AZ-b dùng tạm Internet Gateway
- [ ] Chỉ máy ở AZ-a mất đường ra
> NAT Gateway nằm trong một AZ. Muốn AZ-b sống độc lập thì phải có NAT riêng ở đó.

## Kết nối từ app tới database bị treo rồi hết giờ. Nghi trước tiên?
- [x] Security group hoặc route chặn
- [ ] Database không chạy trên cổng đó
- [ ] Sai mật khẩu database
- [ ] Hết kết nối ở database
> Bị chặn thường biểu hiện là timeout. Cổng không có ai nghe thì bị từ chối ngay (connection refused), không treo.

## Muốn quản trị máy private mà không mở SSH. Dùng gì?
- [x] SSM Session Manager
- [ ] Bastion ở subnet public
- [ ] EC2 Serial Console
- [ ] NAT Gateway và SSH
> Không cần cổng vào và có log phiên. Bastion vẫn phải mở SSH ở máy trung gian; NAT không cho đi vào.

## 10 VPC cần nối nhau và nối văn phòng. Kiến trúc nào?
- [x] Transit Gateway
- [ ] 45 kết nối peering
- [ ] Internet Gateway cho mỗi VPC
- [ ] Interface Endpoint cho mỗi cặp
> Hub trung tâm thay cho lưới. 45 peering vẫn không cho văn phòng đi xuyên qua một VPC để tới VPC khác.

## Secrets Manager được gọi từ subnet private không NAT. Cần gì?
- [x] Interface Endpoint
- [ ] Gateway Endpoint
- [ ] Egress-only IGW
- [ ] Route `local`
> Gateway chỉ cho S3 và DynamoDB. Gateway Endpoint chỉ có cho S3 và DynamoDB.

## ALB cần đặt ở ít nhất mấy subnet, khác AZ?
- [x] 2
- [ ] 1
- [ ] 3
- [ ] Mỗi máy một subnet
> ALB yêu cầu nhiều AZ. NLB thì được phép chỉ dùng một subnet.

## Muốn đường dẫn `/api/*` vào ALB, `/img/*` vào S3 dưới một tên miền. Dùng gì?
- [x] Cache behavior của CloudFront
- [ ] Listener rule của ALB
- [ ] Bản ghi Weighted của Route 53
- [ ] Hai bản ghi Alias cùng tên
> Mỗi behavior trỏ một origin. ALB chia theo đường dẫn được nhưng không trỏ thẳng tới bucket S3; DNS thì không thấy đường dẫn.

## Bucket ảnh chỉ cho CloudFront đọc. Cấu hình nào?
- [x] Origin Access Control
- [ ] Signed URL
- [ ] Geo restriction
- [ ] Bucket policy theo IP CloudFront
> Bucket vẫn riêng tư. Signed URL giới hạn người xem qua CloudFront, không chặn đường vào thẳng bucket.

## Đổi IP backend qua DNS mà 1 giờ sau nhiều người còn vào chỗ cũ. Lẽ ra làm gì?
- [x] Hạ TTL trước khi chuyển
- [ ] Tăng TTL trước khi chuyển
- [ ] Invalidation trên CloudFront
- [ ] Thêm bản ghi thứ hai cùng tên
> Bản cache ở resolver sống theo TTL cũ. Hạ TTL phải làm trước ít nhất bằng TTL cũ thì mới có tác dụng.

## Dịch vụ TCP không phải HTTP cần IP tĩnh. Load balancer nào?
- [x] NLB
- [ ] ALB
- [ ] Gateway Load Balancer
- [ ] CloudFront
> NLB chạy tầng 4 và có IP tĩnh. ALB chỉ nhận HTTP, HTTPS và gRPC.

## Máy private gọi S3 vẫn đi qua NAT sau khi tạo Gateway Endpoint. Thiếu gì?
- [x] Gắn endpoint vào route table của subnet đó
- [ ] Mở cổng 443 cho security group của endpoint
- [ ] Bật private DNS cho endpoint
- [ ] Xóa NAT Gateway khỏi VPC
> Gateway Endpoint hoạt động bằng route. Security group và private DNS là của Interface Endpoint.

## Thứ tự NACL xử lý luật?
- [x] Số nhỏ trước, khớp là dừng
- [ ] Mọi luật gộp lại rồi so
- [ ] Luật Deny luôn được xét trước
- [ ] Luật mới tạo được xét trước

> Khác security group, nơi mọi luật Allow được gộp.

## Subnet private cần kéo image từ ECR mà không NAT. Cần những gì?
- [x] Endpoint ECR API, ECR DKR và gateway S3
- [ ] Chỉ cần một gateway endpoint cho ECR là đủ
- [ ] Một Internet Gateway gắn vào route table đó
- [ ] Public IP cho mỗi task trong subnet private

> Lớp image nằm trên S3 nên cần cả ba.

## Security group của app dùng nguồn là security group của ALB. Lợi ích?
- [x] Máy ALB đổi IP không phải sửa luật
- [ ] Lưu lượng được mã hóa giữa hai lớp
- [ ] Không tốn phí truyền giữa các AZ
- [ ] App nhận được IP thật của người dùng

> Tham chiếu theo nhóm chứ không theo địa chỉ.

## Máy ở subnet private gọi API ngoài, đối tác cần allowlist IP. Đưa IP nào?
- [x] Elastic IP của NAT Gateway
- [ ] IP private của máy gọi
- [ ] Dải CIDR của toàn VPC
- [ ] IP của ALB phía trước

> Đối tác chỉ thấy địa chỉ nguồn sau NAT.

## Route 53 failover cần gì để tự chuyển?
- [x] Health check gắn vào bản ghi chính
- [ ] TTL bằng 0 cho cả hai bản ghi
- [ ] Một NLB đứng trước hai bản ghi
- [ ] Hai bản ghi có cùng một địa chỉ IP

> Không có health check thì DNS không biết nguồn chính hỏng.

## Ứng dụng sau ALB cần IP client thật. Lấy ở đâu?
- [x] Header `X-Forwarded-For`
- [ ] Địa chỉ nguồn của kết nối TCP
- [ ] Trường `Host` của request
- [ ] VPC Flow Logs theo thời gian thực

> Kết nối tới app đến từ ALB.

## Muốn chặn truy cập trực tiếp bucket, chỉ qua CloudFront. Ngoài OAC cần gì?
- [x] Bucket policy chỉ cho distribution đó
- [ ] Bật static website hosting công khai
- [ ] Đặt ACL public-read cho từng object
- [ ] Thêm CNAME trỏ thẳng vào bucket

> OAC ký request; bucket policy phải cho đúng nguồn đó.

## Kết nối giữa hai máy cùng VPC bị từ chối ngay (refused). Nghi gì?
- [x] Đích không có tiến trình nghe cổng đó
- [ ] Security group đích đang chặn cổng
- [ ] NACL của subnet đang chặn chiều vào
- [ ] Route `local` của VPC đã bị xóa

> Lọc mạng thường làm treo; refused là máy đích trả lời.
