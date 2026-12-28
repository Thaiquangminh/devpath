---
title: Test tuần 15: AWS căn bản: IAM, networking, compute
---

## Theo mô hình shared responsibility, ai quản lý quyền IAM của bạn?
- [x] Bạn
- [ ] AWS
- [ ] Nhà mạng
- [ ] Không ai
> AWS lo hạ tầng, bạn lo cấu hình và dữ liệu.

## Ứng dụng trên ECS truy cập S3 nên dùng gì?
- [x] IAM role cho task
- [ ] Access key trong code
- [ ] Tài khoản root
- [ ] Bucket công khai
> Role cấp thông tin tạm thời.

## Least privilege là gì?
- [x] Chỉ cấp đúng quyền cần thiết
- [ ] Cấp admin cho tiện
- [ ] Không cấp quyền nào
- [ ] Dùng chung một user
> Giảm thiệt hại khi lộ.

## Subnet private nghĩa là?
- [x] Không có đường đi trực tiếp từ internet vào
- [ ] Không có IP
- [ ] Miễn phí
- [ ] Không dùng được security group
> DB nên đặt ở đây.

## Security group có đặc điểm gì?
- [x] Stateful, chỉ có luật cho phép
- [ ] Stateless
- [ ] Chỉ chặn
- [ ] Gắn cho cả region
> Lưu lượng trả lời được tự cho phép.

## RDS giúp bạn đỡ việc gì?
- [x] Backup, vá lỗi, quản lý hạ tầng DB
- [ ] Thiết kế schema
- [ ] Viết truy vấn
- [ ] Chọn index
> Phần dữ liệu vẫn là việc của bạn.

## S3 là loại lưu trữ nào?
- [x] Object storage
- [ ] Block storage
- [ ] Cơ sở dữ liệu quan hệ
- [ ] Cache trong RAM
> Truy cập theo key.

## NAT Gateway dùng để làm gì?
- [x] Cho subnet private đi ra internet
- [ ] Cho internet vào DB
- [ ] Cân bằng tải
- [ ] Lưu log
> Lưu ý nó tính phí theo giờ.

## Theo shared responsibility, việc nào là của khách hàng?
- [x] Cấu hình IAM và security group
- [ ] Bảo vệ vật lý trung tâm dữ liệu
- [ ] Thay ổ đĩa hỏng trong máy chủ
- [ ] Vá hypervisor của hạ tầng
> Bạn lo bảo mật "in the cloud".

## Region khác Availability Zone thế nào?
- [x] Region là khu vực địa lý chứa nhiều AZ
- [ ] AZ là khu vực địa lý chứa nhiều region
- [ ] Region là một máy chủ vật lý đơn lẻ
- [ ] AZ là tên gọi khác của một VPC
> AZ là trung tâm dữ liệu tách biệt trong region.

## Trong IAM, deny tường minh và allow cùng áp dụng thì sao?
- [x] Deny thắng
- [ ] Allow thắng
- [ ] Policy mới hơn thắng
- [ ] Cả hai bị bỏ qua
> Explicit deny luôn ưu tiên.

## IAM Role khác User ở điểm nào?
- [x] Role cấp credential tạm thời khi được đảm nhận
- [ ] Role có mật khẩu đăng nhập cố định riêng
- [ ] Role chỉ dành cho tài khoản root
- [ ] Role không gắn được policy nào
> Không có khóa dài hạn để lộ.

## Least privilege nghĩa là gì?
- [x] Chỉ cấp quyền tối thiểu cần dùng
- [ ] Cấp AdministratorAccess cho tiện
- [ ] Mọi user dùng chung một role
- [ ] Chỉ cấp quyền đọc cho tất cả
> Bắt đầu từ không có gì rồi thêm dần.

## Tài khoản root AWS nên dùng thế nào?
- [x] Bật MFA và không dùng hằng ngày
- [ ] Dùng cho mọi ứng dụng production
- [ ] Chia sẻ mật khẩu cho cả đội
- [ ] Tạo access key để CI sử dụng
> Root có toàn quyền nên rủi ro lớn.

## Điều gì làm một subnet là "public"?
- [x] Có route tới Internet Gateway
- [ ] Có tên bắt đầu bằng chữ public
- [ ] Chứa một database RDS bên trong
- [ ] Có gắn NAT Gateway đi ra
> Route table quyết định.

## Security group có tính chất nào?
- [x] Stateful và chỉ có luật allow
- [ ] Stateless và phải mở cả chiều về
- [ ] Gắn cho cả region một lần duy nhất
- [ ] Chỉ lọc theo đường dẫn URL
> Phản hồi của kết nối đã cho được tự cho qua.

## Database RDS nên đặt ở đâu?
- [x] Private subnet, chỉ nhận từ SG của app
- [ ] Public subnet, mở cổng 5432 cho mọi IP
- [ ] Ngoài VPC để truy cập cho tiện
- [ ] Cùng máy với trình duyệt người dùng
> Không phơi database ra Internet.

## Lambda có giới hạn thời gian chạy tối đa bao lâu?
- [x] 15 phút
- [ ] 1 phút
- [ ] 1 giờ
- [ ] 24 giờ
> Việc dài hơn cần dịch vụ khác.

## Fargate khác EC2 ở điểm chính nào?
- [x] Chạy container mà không quản máy chủ
- [ ] Không chạy được image Docker nào
- [ ] Phải tự vá hệ điều hành của máy
- [ ] Chỉ chạy được trong 15 phút
> Đỡ vận hành hơn EC2.

## S3 key "a/b/c.jpg" thực chất là gì?
- [x] Một chuỗi định danh object
- [ ] Ba thư mục thật trên ổ đĩa
- [ ] Một bảng trong database
- [ ] Một khóa mã hóa của bucket
> S3 là object store, không phải file system.

## Versioning của S3 giúp gì?
- [x] Khôi phục khi ghi đè hoặc xóa nhầm
- [ ] Nén object để giảm dung lượng
- [ ] Tự công khai bucket ra Internet
- [ ] Tăng giới hạn thời gian của Lambda
> Giữ lại các phiên bản cũ.

## Lifecycle rule dùng để làm gì?
- [x] Tự chuyển lớp lưu trữ hoặc xóa theo tuổi
- [ ] Tự tạo một IAM user riêng cho mỗi file vừa được tải lên
- [ ] Khởi động lại bucket theo lịch
- [ ] Đổi region của object khi đọc
> Ví dụ dọn upload dở dang.

## Multi-AZ của RDS (bản standby cổ điển) chủ yếu để làm gì?
- [x] Tăng availability khi có sự cố
- [ ] Tăng tốc truy vấn đọc lên nhiều lần
- [ ] Thay cho backup và khôi phục
- [ ] Giảm một nửa chi phí database
> Muốn tăng đọc thì dùng read replica.

## Point-in-time recovery cho phép gì?
- [x] Khôi phục về một thời điểm trong hạn lưu
- [ ] Chạy truy vấn trên dữ liệu tương lai
- [ ] Đồng bộ đồng hồ giữa các instance
- [ ] Hoàn tác đúng một câu lệnh tại chỗ
> Thường khôi phục ra một instance mới.

## Tài nguyên nào tính tiền dù không có request?
- [x] NAT Gateway, ALB, RDS đang bật
- [ ] Lambda không được gọi lần nào
- [ ] Một IAM role chưa được dùng
- [ ] Một security group đã tạo
> Trả theo giờ tồn tại.

## Việc nên làm ngay khi bắt đầu dùng AWS để tránh bất ngờ về chi phí?
- [x] Đặt budget alert
- [ ] Tắt MFA cho nhanh
- [ ] Mở mọi security group
- [ ] Dùng key root trong CI
> Được cảnh báo khi chi phí vượt ngưỡng.

## AWS Pricing Calculator dùng để làm gì?
- [x] Ước tính chi phí trước khi tạo
- [ ] Tự động xóa tài nguyên thừa
- [ ] Đo latency giữa các region
- [ ] Phân quyền IAM cho người dùng
> Liệt kê cấu hình và giờ chạy.
