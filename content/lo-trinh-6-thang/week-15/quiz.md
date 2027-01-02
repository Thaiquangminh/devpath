---
title: Test tuần 15: AWS căn bản: IAM, networking, compute
---

## Theo mô hình shared responsibility, ai quản lý quyền IAM của bạn?
- [x] Bạn
- [ ] AWS, vì IAM là dịch vụ của họ
- [ ] Chia đôi theo từng policy
- [ ] AWS Support, khi có hợp đồng
> AWS lo hạ tầng, bạn lo cấu hình và dữ liệu. Dịch vụ IAM do AWS vận hành, nhưng ai được làm gì là do bạn cấu hình.

## Ứng dụng trên ECS truy cập S3 nên dùng gì?
- [x] IAM role cho task
- [ ] Access key lưu trong biến môi trường
- [ ] Instance role của máy chạy cụm
- [ ] Execution role dùng chung cho task
> Role cấp thông tin tạm thời. Access key là khóa dài hạn; instance role và execution role không phải role dành cho mã của task.

## Least privilege là gì?
- [x] Chỉ cấp đúng quyền cần thiết
- [ ] Cấp quyền rộng rồi theo dõi log
- [ ] Mỗi người một tài khoản quyền admin
- [ ] Cấp theo nhóm cho tiện quản lý
> Giảm thiệt hại khi lộ. Quyền rộng rồi theo dõi chỉ phát hiện sau khi thiệt hại đã xảy ra.

## Subnet private nghĩa là?
- [x] Không có đường đi trực tiếp từ internet vào
- [ ] Không đi ra được Internet bằng cách nào
- [ ] Không có địa chỉ IP trong VPC
- [ ] Được NACL chặn mọi chiều vào
> DB nên đặt ở đây. Private subnet vẫn đi ra được qua NAT và vẫn có IP riêng; không cần NACL chặn hết.

## Security group có đặc điểm gì?
- [x] Stateful, chỉ có luật cho phép
- [ ] Stateless, phải mở cả chiều trả lời
- [ ] Stateful, có cả luật deny theo IP
- [ ] Gắn vào subnet chứ không vào tài nguyên
> Lưu lượng trả lời được tự cho phép. Stateless và có deny là tính chất của NACL.

## RDS giúp bạn đỡ việc gì?
- [x] Backup, vá lỗi, quản lý hạ tầng DB
- [ ] Thiết kế schema và tối ưu truy vấn
- [ ] Phân quyền người dùng trong database
- [ ] Viết migration và seed dữ liệu
> Phần dữ liệu vẫn là việc của bạn. RDS không thiết kế lược đồ, phân quyền hay viết migration cho bạn.

## S3 là loại lưu trữ nào?
- [x] Object storage
- [ ] Block storage gắn như ổ đĩa
- [ ] File system chia sẻ kiểu NFS
- [ ] Database khóa–giá trị
> Truy cập theo key. Không gắn như ổ đĩa, không chia sẻ kiểu file system và không phải database truy vấn.

## NAT Gateway dùng để làm gì?
- [x] Cho subnet private đi ra internet
- [ ] Cho Internet gọi vào subnet private
- [ ] Cân bằng tải giữa các task
- [ ] Phân giải DNS cho VPC
> Lưu ý nó tính phí theo giờ. NAT chỉ cho chiều khởi tạo từ trong ra; cân bằng tải và DNS là dịch vụ khác.

## Theo shared responsibility, việc nào là của khách hàng?
- [x] Cấu hình IAM và security group
- [ ] Vá hypervisor của máy chủ vật lý
- [ ] Bảo vệ trung tâm dữ liệu khỏi đột nhập
- [ ] Vá hệ điều hành bên dưới Fargate
> Bạn lo bảo mật "in the cloud". Hypervisor, trung tâm dữ liệu và hệ điều hành dưới Fargate do AWS lo.

## Region khác Availability Zone thế nào?
- [x] Region là khu vực địa lý chứa nhiều AZ
- [ ] AZ là khu vực địa lý chứa nhiều region
- [ ] Region là một trung tâm dữ liệu đơn lẻ
- [ ] AZ chỉ là tên khác của edge location
> AZ là trung tâm dữ liệu tách biệt trong region. Quan hệ là region chứa AZ, không ngược lại; edge location là nơi khác dùng cho CDN.

## Trong IAM, deny tường minh và allow cùng áp dụng thì sao?
- [x] Deny thắng
- [ ] Allow thắng vì cấp sau
- [ ] Policy cụ thể hơn thắng
- [ ] Báo lỗi cấu hình
> Explicit deny luôn ưu tiên. IAM không xét theo thứ tự hay mức cụ thể, và đây không phải lỗi cấu hình.

## IAM Role khác User ở điểm nào?
- [x] Role cấp credential tạm thời khi được đảm nhận
- [ ] Role có mật khẩu riêng để đăng nhập
- [ ] Role chỉ gắn được cho dịch vụ AWS
- [ ] Role giữ access key dài hạn an toàn hơn
> Không có khóa dài hạn để lộ. Role không có mật khẩu hay khóa dài hạn, và người dùng hay tài khoản khác cũng đảm nhận được.

## Least privilege nghĩa là gì?
- [x] Chỉ cấp quyền tối thiểu cần dùng
- [ ] Cấm mọi quyền rồi mở khi sự cố
- [ ] Cấp quyền đọc cho tất cả mọi người
- [ ] Gom mọi quyền vào một role duy nhất
> Bắt đầu từ không có gì rồi thêm dần. Quyền đọc cho mọi người hay gom vào một role đều vượt mức cần.

## Tài khoản root AWS nên dùng thế nào?
- [x] Bật MFA và không dùng hằng ngày
- [ ] Dùng cho CI vì đủ mọi quyền
- [ ] Tạo access key cho root để dự phòng
- [ ] Chia mật khẩu root cho cả đội
> Root có toàn quyền nên rủi ro lớn. CI và sao lưu nên dùng role hoặc người dùng riêng; root không nên có access key hay chia sẻ.

## Điều gì làm một subnet là "public"?
- [x] Có route tới Internet Gateway
- [ ] Mọi máy trong đó có IP riêng
- [ ] Có NAT Gateway nằm trong route
- [ ] Security group mở cổng 443 cho mọi nơi
> Route table quyết định. NAT là đường ra của private subnet; IP riêng và security group không làm subnet thành public.

## Security group có tính chất nào?
- [x] Stateful và chỉ có luật allow
- [ ] Stateless và xét luật theo số thứ tự
- [ ] Stateful và có cả luật allow lẫn deny
- [ ] Áp cho cả subnet như một tường lửa
> Phản hồi của kết nối đã cho được tự cho qua. Đánh số luật và có deny là NACL; security group gắn vào tài nguyên, không vào subnet.

## Database RDS nên đặt ở đâu?
- [x] Private subnet, chỉ nhận từ SG của app
- [ ] Public subnet, khóa bằng mật khẩu mạnh
- [ ] Public subnet, chỉ cho IP văn phòng vào
- [ ] Ngoài VPC để API gọi qua Internet
> Không phơi database ra Internet. Mật khẩu mạnh hay lọc IP vẫn để database lộ ra Internet.

## Lambda có giới hạn thời gian chạy tối đa bao lâu?
- [x] 15 phút
- [ ] 5 phút
- [ ] 1 giờ
- [ ] 29 giây
> Việc dài hơn cần dịch vụ khác. 29 giây là giới hạn hay gặp của API Gateway, không phải của Lambda.

## Fargate khác EC2 ở điểm chính nào?
- [x] Chạy container mà không quản máy chủ
- [ ] Chạy được hàm mà không cần image
- [ ] Rẻ hơn EC2 ở mọi mức tải
- [ ] Cho SSH vào máy chủ bên dưới
> Đỡ vận hành hơn EC2. Fargate chạy container từ image, không cho SSH vào máy chủ và không phải lúc nào cũng rẻ hơn.

## S3 key "a/b/c.jpg" thực chất là gì?
- [x] Một chuỗi định danh object
- [ ] Đường dẫn trong cây thư mục thật
- [ ] Tên file kèm ID của hai thư mục
- [ ] URL công khai của object đó
> S3 là object store, không phải file system. Dấu `/` chỉ là ký tự trong key; không có thư mục thật và không tự thành URL công khai.

## Versioning của S3 giúp gì?
- [x] Khôi phục khi ghi đè hoặc xóa nhầm
- [ ] Chép object sang region khác
- [ ] Nén các bản cũ để giảm dung lượng
- [ ] Khóa object không cho ai sửa
> Giữ lại các phiên bản cũ. Sao chép vùng, nén và khóa object là các tính năng khác.

## Lifecycle rule dùng để làm gì?
- [x] Tự chuyển lớp lưu trữ hoặc xóa theo tuổi
- [ ] Sao chép object giữa hai bucket khác region
- [ ] Chạy hàm khi object được tải lên
- [ ] Đặt quyền đọc theo thời hạn
> Ví dụ dọn upload dở dang. Sao chép là việc của replication, chạy hàm là event notification, quyền theo hạn là presigned URL.

## Multi-AZ của RDS (bản standby cổ điển) chủ yếu để làm gì?
- [x] Tăng availability khi có sự cố
- [ ] Tăng tốc đọc bằng cách chia tải
- [ ] Giảm độ trễ cho người ở region khác
- [ ] Thay cho sao lưu khi xóa nhầm
> Muốn tăng đọc thì dùng read replica. Standby cổ điển không phục vụ đọc, cùng region và chép cả lệnh xóa.

## Point-in-time recovery cho phép gì?
- [x] Khôi phục về một thời điểm trong hạn lưu
- [ ] Hoàn tác một câu lệnh ngay trên máy cũ
- [ ] Đưa một bảng về trước lúc bị sửa tại chỗ
- [ ] Đọc lại dữ liệu cũ bằng câu `SELECT`
> Thường khôi phục ra một instance mới. Nó không sửa tại chỗ trên máy cũ, mà dựng lại dữ liệu ở máy mới.

## Tài nguyên nào tính tiền dù không có request?
- [x] NAT Gateway, ALB, RDS đang bật
- [ ] IAM role, security group, VPC
- [ ] Lambda, SQS và API không ai gọi
- [ ] Task definition và image chưa chạy
> Trả theo giờ tồn tại. IAM, security group, VPC hay Lambda không được gọi thì gần như không tốn theo giờ.

## Việc nên làm ngay khi bắt đầu dùng AWS để tránh bất ngờ về chi phí?
- [x] Đặt budget alert
- [ ] Mua Savings Plan một năm
- [ ] Bật Multi-AZ cho database
- [ ] Tắt CloudWatch Logs
> Được cảnh báo khi chi phí vượt ngưỡng. Cam kết hay Multi-AZ làm tăng tiền, còn tắt log không cảnh báo được gì.

## AWS Pricing Calculator dùng để làm gì?
- [x] Ước tính chi phí trước khi tạo
- [ ] Xem hóa đơn thực tế theo từng ngày
- [ ] Đặt trần chi tiêu cho tài khoản
- [ ] Tự tắt tài nguyên vượt ngân sách
> Liệt kê cấu hình và giờ chạy. Công cụ này chỉ ước tính, không xem hóa đơn, không đặt trần và không tắt gì.

## Fargate chạy tốt nhưng gọi API bên ngoài bị timeout, task ở private subnet. Thiếu gì?
- [x] Route đi ra qua NAT
- [ ] Internet Gateway gắn thêm vào subnet đó
- [ ] Luật inbound 443 từ Internet ở task
- [ ] Gateway endpoint cho dịch vụ bên ngoài
> Cần đường ra Internet. Internet Gateway gắn ở VPC chứ không cho task không IP công cộng đi ra; gateway endpoint chỉ cho S3 và DynamoDB.

## Muốn chặn một IP tấn công ở tầng subnet. Công cụ nào có luật từ chối?
- [x] NACL
- [ ] Security group
- [ ] Route table
- [ ] Policy của IAM role
> Security group chỉ có luật cho phép. Security group không có deny, route table không lọc theo IP nguồn, IAM không chặn gói mạng.

## Gọi S3 nhận `AccessDenied` dù role có `Allow`. Chỗ nào nữa có thể chặn?
- [x] Bucket policy hoặc giới hạn của tổ chức
- [ ] Security group đặt trên bucket
- [ ] NACL gắn vào bucket
- [ ] Trust policy của role đang gọi S3
> Nhiều lớp policy cùng được xét. Trust policy chỉ quyết định ai được đảm nhận role. Bucket không có security group hay NACL, và trust policy không cấp quyền S3.

## Một AZ hỏng, database Multi-AZ chuyển sang bản dự phòng. Ứng dụng cần làm gì tốt?
- [x] Nối lại và tra DNS mới
- [ ] Đổi sang địa chỉ của bản dự phòng
- [ ] Gửi ghi sang endpoint chỉ đọc
- [ ] Khôi phục theo thời điểm rồi nối lại
> Endpoint giữ nguyên tên. Endpoint giữ nguyên tên nên không đổi địa chỉ tay; failover không cần khôi phục dữ liệu.

## Lambda gắn vào VPC để tới RDS thì không gọi được dịch vụ công khai nữa. Vì sao?
- [x] Nó mất đường ra nếu VPC không có NAT
- [ ] Lambda trong VPC bị tắt DNS công khai
- [ ] Role mất quyền khi gắn vào VPC
- [ ] Security group của RDS chặn chiều ra
> Lưu lượng đi theo route của subnet. DNS và quyền IAM không mất vì gắn VPC; SG của RDS không chi phối đường ra Internet.

## CDN đứng trước bucket riêng tư. Cách để chỉ CDN đọc được?
- [x] Origin Access Control kèm bucket policy
- [ ] Mở public và chỉ công bố URL của CDN
- [ ] CDN giữ access key để ký từng request
- [ ] Bucket policy lọc theo header `Referer`
> Người dùng không gọi thẳng S3. Công bố URL hay lọc `Referer` đều bị đi vòng, còn CDN không nên giữ khóa dài hạn.

## Chi phí dữ liệu qua NAT cao vì tải file lớn từ S3. Cách giảm rõ nhất?
- [x] Gateway endpoint cho S3
- [ ] Đặt NAT Gateway ở cả hai AZ
- [ ] Chuyển object sang lớp truy cập thưa
- [ ] Tải file qua presigned URL ngay trong task
> Endpoint này không tính phí xử lý. Thêm NAT hay đổi lớp lưu trữ vẫn để dữ liệu đi qua NAT; presigned URL cũng vậy nếu đường mạng không đổi.

## Ai chịu trách nhiệm cập nhật thư viện trong image chạy trên Fargate?
- [x] Khách hàng
- [ ] AWS, vì Fargate được quản lý
- [ ] Chủ của registry chứa image
- [ ] AWS Inspector tự vá
> AWS lo hạ tầng, không lo nội dung image. AWS và registry không sửa nội dung image của bạn; Inspector quét và báo chứ không tự vá.

## Task ECS cần mật khẩu database. Cách đưa vào hợp lý?
- [ ] Đặt trong tag của service
- [ ] Commit tệp cấu hình vào git
- [ ] Ghi thẳng vào Dockerfile lúc build
- [x] Tham chiếu từ Secrets Manager
> Bí mật không nằm trong image hay mã nguồn.

## API ở private subnet, ALB ở public subnet. Security group của API nên nhận từ?
- [ ] Địa chỉ IP hiện tại của ALB
- [x] Security group của ALB
- [ ] `0.0.0.0/0` trên cổng ứng dụng
- [ ] Toàn bộ dải của VPC khác
> Tham chiếu SG bền hơn IP, vì IP của ALB thay đổi.

## Role có quyền `s3:*` trên `*` cho một job chỉ đọc một bucket. Nên sửa?
- [x] Chỉ giữ quyền đọc trên bucket đó
- [ ] Thêm MFA cho task đang chạy
- [ ] Giữ nguyên và bật log đầy đủ
- [ ] Đổi role đó thành một IAM user riêng
> Log giúp điều tra nhưng không thu hẹp thiệt hại.

## Ứng dụng cần tải trọng nhỏ, thất thường, nhiều lúc bằng không. Compute phù hợp?
- [ ] Hai task Fargate cố định
- [x] Lambda
- [ ] Cụm EKS
- [ ] EC2 bật liên tục
> Không có request thì không trả tiền chạy.

## Read replica của RDS dùng chủ yếu để làm gì?
- [ ] Tăng tốc lệnh ghi dữ liệu
- [ ] Tự chuyển đổi khi máy chính hỏng
- [ ] Thay cho backup hằng ngày
- [x] Chia bớt truy vấn đọc
> Replica sao chép bất đồng bộ; Multi-AZ mới nhằm tự failover.

## Multi-AZ chịu được sự cố nào tốt?
- [ ] Lỗi migration ghi sai dữ liệu
- [ ] Cả region không truy cập được
- [x] Một AZ mất điện
- [ ] Xóa nhầm một bảng
> Thao tác sai được sao chép sang bản dự phòng ngay.

## VPC endpoint cho S3 giúp gì?
- [ ] Tăng giới hạn kích thước object
- [ ] Cho người ngoài đọc bucket
- [ ] Mã hóa object khi lưu trữ
- [x] Tới S3 mà không đi qua NAT
> Lưu lượng đi đường riêng của AWS và bớt phí xử lý NAT.

## Thấy access key của mình bị đẩy lên kho công khai. Việc làm đầu tiên?
- [ ] Đợi xem có phát sinh chi phí
- [ ] Xóa commit rồi chờ theo dõi
- [x] Vô hiệu hóa khóa đó ngay
- [ ] Đổi kho sang chế độ riêng tư
> Khóa đã lộ phải coi là đã bị lấy; xóa lịch sử không đủ.
