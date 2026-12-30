---
title: Test tuần 15: AWS căn bản: IAM, networking, compute
---

## Theo mô hình shared responsibility, ai quản lý quyền IAM của bạn?
- [x] Bạn
- [ ] AWS, vì IAM là dịch vụ của họ
- [ ] Chia đôi theo từng policy
- [ ] AWS Support, khi có hợp đồng
> AWS lo hạ tầng, bạn lo cấu hình và dữ liệu.

## Ứng dụng trên ECS truy cập S3 nên dùng gì?
- [x] IAM role cho task
- [ ] Access key lưu trong biến môi trường
- [ ] Instance role của máy chạy cụm
- [ ] Execution role dùng chung cho task
> Role cấp thông tin tạm thời.

## Least privilege là gì?
- [x] Chỉ cấp đúng quyền cần thiết
- [ ] Cấp quyền rộng rồi theo dõi log
- [ ] Mỗi người một tài khoản quyền admin
- [ ] Cấp theo nhóm cho tiện quản lý
> Giảm thiệt hại khi lộ.

## Subnet private nghĩa là?
- [x] Không có đường đi trực tiếp từ internet vào
- [ ] Không đi ra được Internet bằng cách nào
- [ ] Không có địa chỉ IP trong VPC
- [ ] Được NACL chặn mọi chiều vào
> DB nên đặt ở đây.

## Security group có đặc điểm gì?
- [x] Stateful, chỉ có luật cho phép
- [ ] Stateless, phải mở cả chiều trả lời
- [ ] Stateful, có cả luật deny theo IP
- [ ] Gắn vào subnet chứ không vào tài nguyên
> Lưu lượng trả lời được tự cho phép.

## RDS giúp bạn đỡ việc gì?
- [x] Backup, vá lỗi, quản lý hạ tầng DB
- [ ] Thiết kế schema và tối ưu truy vấn
- [ ] Phân quyền người dùng trong database
- [ ] Viết migration và seed dữ liệu
> Phần dữ liệu vẫn là việc của bạn.

## S3 là loại lưu trữ nào?
- [x] Object storage
- [ ] Block storage gắn như ổ đĩa
- [ ] File system chia sẻ kiểu NFS
- [ ] Database khóa–giá trị
> Truy cập theo key.

## NAT Gateway dùng để làm gì?
- [x] Cho subnet private đi ra internet
- [ ] Cho Internet gọi vào subnet private
- [ ] Cân bằng tải giữa các task
- [ ] Phân giải DNS cho VPC
> Lưu ý nó tính phí theo giờ.

## Theo shared responsibility, việc nào là của khách hàng?
- [x] Cấu hình IAM và security group
- [ ] Vá hypervisor của máy chủ vật lý
- [ ] Bảo vệ trung tâm dữ liệu khỏi đột nhập
- [ ] Vá hệ điều hành bên dưới Fargate
> Bạn lo bảo mật "in the cloud".

## Region khác Availability Zone thế nào?
- [x] Region là khu vực địa lý chứa nhiều AZ
- [ ] AZ là khu vực địa lý chứa nhiều region
- [ ] Region là một trung tâm dữ liệu đơn lẻ
- [ ] AZ chỉ là tên khác của edge location
> AZ là trung tâm dữ liệu tách biệt trong region.

## Trong IAM, deny tường minh và allow cùng áp dụng thì sao?
- [x] Deny thắng
- [ ] Allow thắng vì cấp sau
- [ ] Policy cụ thể hơn thắng
- [ ] Báo lỗi cấu hình
> Explicit deny luôn ưu tiên.

## IAM Role khác User ở điểm nào?
- [x] Role cấp credential tạm thời khi được đảm nhận
- [ ] Role có mật khẩu riêng để đăng nhập
- [ ] Role chỉ gắn được cho dịch vụ AWS
- [ ] Role giữ access key dài hạn an toàn hơn
> Không có khóa dài hạn để lộ.

## Least privilege nghĩa là gì?
- [x] Chỉ cấp quyền tối thiểu cần dùng
- [ ] Cấm mọi quyền rồi mở khi sự cố
- [ ] Cấp quyền đọc cho tất cả mọi người
- [ ] Gom mọi quyền vào một role duy nhất
> Bắt đầu từ không có gì rồi thêm dần.

## Tài khoản root AWS nên dùng thế nào?
- [x] Bật MFA và không dùng hằng ngày
- [ ] Dùng cho CI vì đủ mọi quyền
- [ ] Tạo access key cho root để dự phòng
- [ ] Chia mật khẩu root cho cả đội
> Root có toàn quyền nên rủi ro lớn.

## Điều gì làm một subnet là "public"?
- [x] Có route tới Internet Gateway
- [ ] Mọi máy trong đó có IP riêng
- [ ] Có NAT Gateway nằm trong route
- [ ] Security group mở cổng 443 cho mọi nơi
> Route table quyết định.

## Security group có tính chất nào?
- [x] Stateful và chỉ có luật allow
- [ ] Stateless và xét luật theo số thứ tự
- [ ] Stateful và có cả luật allow lẫn deny
- [ ] Áp cho cả subnet như một tường lửa
> Phản hồi của kết nối đã cho được tự cho qua.

## Database RDS nên đặt ở đâu?
- [x] Private subnet, chỉ nhận từ SG của app
- [ ] Public subnet, khóa bằng mật khẩu mạnh
- [ ] Public subnet, chỉ cho IP văn phòng vào
- [ ] Ngoài VPC để API gọi qua Internet
> Không phơi database ra Internet.

## Lambda có giới hạn thời gian chạy tối đa bao lâu?
- [x] 15 phút
- [ ] 5 phút
- [ ] 1 giờ
- [ ] 29 giây
> Việc dài hơn cần dịch vụ khác.

## Fargate khác EC2 ở điểm chính nào?
- [x] Chạy container mà không quản máy chủ
- [ ] Chạy được hàm mà không cần image
- [ ] Rẻ hơn EC2 ở mọi mức tải
- [ ] Cho SSH vào máy chủ bên dưới
> Đỡ vận hành hơn EC2.

## S3 key "a/b/c.jpg" thực chất là gì?
- [x] Một chuỗi định danh object
- [ ] Đường dẫn trong cây thư mục thật
- [ ] Tên file kèm ID của hai thư mục
- [ ] URL công khai của object đó
> S3 là object store, không phải file system.

## Versioning của S3 giúp gì?
- [x] Khôi phục khi ghi đè hoặc xóa nhầm
- [ ] Chép object sang region khác
- [ ] Nén các bản cũ để giảm dung lượng
- [ ] Khóa object không cho ai sửa
> Giữ lại các phiên bản cũ.

## Lifecycle rule dùng để làm gì?
- [x] Tự chuyển lớp lưu trữ hoặc xóa theo tuổi
- [ ] Sao chép object giữa hai bucket khác region
- [ ] Chạy hàm khi object được tải lên
- [ ] Đặt quyền đọc theo thời hạn
> Ví dụ dọn upload dở dang.

## Multi-AZ của RDS (bản standby cổ điển) chủ yếu để làm gì?
- [x] Tăng availability khi có sự cố
- [ ] Tăng tốc đọc bằng cách chia tải
- [ ] Giảm độ trễ cho người ở region khác
- [ ] Thay cho sao lưu khi xóa nhầm
> Muốn tăng đọc thì dùng read replica.

## Point-in-time recovery cho phép gì?
- [x] Khôi phục về một thời điểm trong hạn lưu
- [ ] Hoàn tác một câu lệnh ngay trên máy cũ
- [ ] Đưa một bảng về trước lúc bị sửa tại chỗ
- [ ] Đọc lại dữ liệu cũ bằng câu `SELECT`
> Thường khôi phục ra một instance mới.

## Tài nguyên nào tính tiền dù không có request?
- [x] NAT Gateway, ALB, RDS đang bật
- [ ] IAM role, security group, VPC
- [ ] Lambda, SQS và API không ai gọi
- [ ] Task definition và image chưa chạy
> Trả theo giờ tồn tại.

## Việc nên làm ngay khi bắt đầu dùng AWS để tránh bất ngờ về chi phí?
- [x] Đặt budget alert
- [ ] Mua Savings Plan một năm
- [ ] Bật Multi-AZ cho database
- [ ] Tắt CloudWatch Logs
> Được cảnh báo khi chi phí vượt ngưỡng.

## AWS Pricing Calculator dùng để làm gì?
- [x] Ước tính chi phí trước khi tạo
- [ ] Xem hóa đơn thực tế theo từng ngày
- [ ] Đặt trần chi tiêu cho tài khoản
- [ ] Tự tắt tài nguyên vượt ngân sách
> Liệt kê cấu hình và giờ chạy.

## Fargate chạy tốt nhưng gọi API bên ngoài bị timeout, task ở private subnet. Thiếu gì?
- [x] Route đi ra qua NAT
- [ ] Internet Gateway gắn thêm vào subnet đó
- [ ] Luật inbound 443 từ Internet ở task
- [ ] Gateway endpoint cho dịch vụ bên ngoài
> Cần đường ra Internet.

## Muốn chặn một IP tấn công ở tầng subnet. Công cụ nào có luật từ chối?
- [x] NACL
- [ ] Security group
- [ ] Route table
- [ ] Policy của IAM role
> Security group chỉ có luật cho phép.

## Gọi S3 nhận `AccessDenied` dù role có `Allow`. Chỗ nào nữa có thể chặn?
- [x] Bucket policy hoặc giới hạn của tổ chức
- [ ] Security group đặt trên bucket
- [ ] NACL gắn vào bucket
- [ ] Trust policy của role đang gọi S3
> Nhiều lớp policy cùng được xét. Trust policy chỉ quyết định ai được đảm nhận role.

## Một AZ hỏng, database Multi-AZ chuyển sang bản dự phòng. Ứng dụng cần làm gì tốt?
- [x] Nối lại và tra DNS mới
- [ ] Đổi sang địa chỉ của bản dự phòng
- [ ] Gửi ghi sang endpoint chỉ đọc
- [ ] Khôi phục theo thời điểm rồi nối lại
> Endpoint giữ nguyên tên.

## Lambda gắn vào VPC để tới RDS thì không gọi được dịch vụ công khai nữa. Vì sao?
- [x] Nó mất đường ra nếu VPC không có NAT
- [ ] Lambda trong VPC bị tắt DNS công khai
- [ ] Role mất quyền khi gắn vào VPC
- [ ] Security group của RDS chặn chiều ra
> Lưu lượng đi theo route của subnet.

## CDN đứng trước bucket riêng tư. Cách để chỉ CDN đọc được?
- [x] Origin Access Control kèm bucket policy
- [ ] Mở public và chỉ công bố URL của CDN
- [ ] CDN giữ access key để ký từng request
- [ ] Bucket policy lọc theo header `Referer`
> Người dùng không gọi thẳng S3.

## Chi phí dữ liệu qua NAT cao vì tải file lớn từ S3. Cách giảm rõ nhất?
- [x] Gateway endpoint cho S3
- [ ] Đặt NAT Gateway ở cả hai AZ
- [ ] Chuyển object sang lớp truy cập thưa
- [ ] Tải file qua presigned URL ngay trong task
> Endpoint này không tính phí xử lý.

## Ai chịu trách nhiệm cập nhật thư viện trong image chạy trên Fargate?
- [x] Khách hàng
- [ ] AWS, vì Fargate được quản lý
- [ ] Chủ của registry chứa image
- [ ] AWS Inspector tự vá
> AWS lo hạ tầng, không lo nội dung image.
