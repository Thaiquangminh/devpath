---
title: Test tuần 5: Lưu trữ và cơ sở dữ liệu
---

## Cách nào cho người dùng tải ảnh lên S3 mà không đưa dữ liệu qua API của bạn?
- [x] Presigned URL cấp bởi API sau khi xác thực
- [ ] Bucket công khai chỉ cho phép PutObject
- [ ] Access key S3 nhúng trong ứng dụng client
- [ ] CloudFront signed URL để tải lên qua API
> Presigned URL cho client gửi thẳng tới S3 trong thời gian ngắn, không lộ khóa. Bucket cho ghi công khai thì ai cũng đổ dữ liệu vào và bạn trả tiền.

## Tính năng S3 nào giúp khôi phục object lỡ xóa hoặc lỡ ghi đè?
- [x] Versioning
- [ ] Replication
- [ ] Lifecycle
- [ ] Object tagging
> Versioning giữ các phiên bản cũ; xóa chỉ thêm delete marker. Replication chép cả lần ghi đè sang bản kia.

## Volume EBS gắn được vào máy ở đâu?
- [x] Máy trong cùng Availability Zone với volume
- [ ] Máy bất kỳ trong cùng Region với volume
- [ ] Máy trong cùng subnet với volume
- [ ] Máy trong cùng VPC với volume
> EBS nằm trong một AZ; muốn sang AZ khác thì dùng snapshot. Hai subnet khác nhau mà cùng AZ thì vẫn gắn được.

## Kiểu lưu trữ nào cho nhiều máy cùng mount một thư mục chia sẻ?
- [x] EFS
- [ ] EBS gp3
- [ ] S3
- [ ] Instance store
> EFS là hệ thống tệp NFS dùng chung nhiều máy, nhiều AZ. S3 dùng chung được nhưng truy cập qua API, không phải thư mục được mount.

## Multi-AZ trong RDS thường nhằm mục đích gì?
- [x] Sẵn sàng cao với failover tự động
- [ ] Tăng sức đọc nhờ có thêm một bản
- [ ] Giảm độ trễ cho người dùng ở xa
- [ ] Sao lưu để khôi phục khi xóa nhầm
> Multi-AZ là bản dự phòng đồng bộ để failover; tăng đọc dùng Read Replica. Lệnh xóa nhầm được chép sang bản dự phòng ngay lập tức.

## Khôi phục RDS về một thời điểm (point-in-time) tạo ra gì?
- [x] Một instance mới với endpoint mới
- [ ] Ghi đè lên instance hiện tại
- [ ] Một snapshot để tự khôi phục
- [ ] Một read replica ở thời điểm đó
> Khôi phục luôn tạo instance mới; cần đổi cấu hình kết nối. Instance cũ vẫn chạy nên có thể so hai bên rồi chép phần cần.

## Thiết kế DynamoDB nên bắt đầu từ đâu?
- [x] Từ danh sách mẫu truy cập (câu truy vấn) cần phục vụ
- [ ] Từ sơ đồ quan hệ đã chuẩn hóa tới 3NF
- [ ] Từ kích thước item và số bản ghi mỗi ngày
- [ ] Từ danh sách thực thể, mỗi thực thể một bảng
> DynamoDB không có join, nên khóa và chỉ mục phải phục vụ đúng các truy vấn. Mỗi thực thể một bảng là thói quen từ cơ sở dữ liệu quan hệ.

## Mẫu cache nào phổ biến: đọc cache trước, trượt thì đọc DB rồi nạp lại cache?
- [x] Cache-aside
- [ ] Write-through
- [ ] Write-behind
- [ ] Read-replica
> Cache-aside (lazy loading) đặt TTL và xóa khi dữ liệu đổi. Write-through ghi cache và database cùng lúc khi có thay đổi.

## Ảnh chỉ được xem qua link sống 10 phút. Cách làm?
- [x] Presigned GET URL
- [ ] Bucket policy theo giờ
- [ ] Lifecycle xóa sau 10 phút
- [ ] Object ACL công khai
> URL ký có hạn. Lifecycle tính theo ngày, không theo phút.

## Bucket phải từ chối truy cập không mã hóa đường truyền. Điều kiện?
- [x] `aws:SecureTransport`
- [ ] `aws:SourceVpce`
- [ ] `s3:x-amz-acl`
- [ ] `aws:MultiFactorAuthPresent`
> Deny khi không dùng HTTPS. `aws:SourceVpce` giới hạn nơi gọi, không nói gì về TLS.

## Cần sao lưu tập trung EBS, RDS, EFS theo lịch. Dịch vụ?
- [x] AWS Backup
- [ ] Data Lifecycle Manager
- [ ] S3 Lifecycle
- [ ] EventBridge Scheduler
> Một kế hoạch cho nhiều dịch vụ. Data Lifecycle Manager chỉ lo snapshot EBS và AMI.

## Multi-AZ instance của RDS phục vụ gì?
- [x] Chịu lỗi, không để đọc
- [ ] Chia tải đọc khi máy chính bận
- [ ] Giảm thời gian sao lưu
- [ ] Phục vụ Region thứ hai
> Standby chỉ chờ failover. Kiểu Multi-AZ cluster thì khác: hai bản dự phòng đọc được.

## Người dùng sửa hồ sơ rồi đọc từ replica thấy cũ. Lý do?
- [x] Replica chép bất đồng bộ
- [ ] Transaction chưa commit
- [ ] Replica đã bị ngắt kết nối
- [ ] Cache trình duyệt còn hạn
> Có độ trễ chép. Ghi đã commit ở máy chính, chỉ chưa tới replica.

## Phiên đăng nhập cần tự hết hạn trong DynamoDB. Dùng?
- [x] TTL
- [ ] DynamoDB Streams
- [ ] Sort key là thời gian
- [ ] Scheduler quét mỗi phút
> Item tự bị xóa sau thời điểm. Xóa có thể trễ tới vài ngày, nên khi đọc vẫn phải kiểm thời hạn.

## Tải DynamoDB rất thất thường, khó đoán. Chế độ dung lượng?
- [x] On-demand
- [ ] Provisioned có auto scaling
- [ ] Reserved capacity
- [ ] Provisioned ở mức đỉnh
> Trả theo lượt dùng. Auto scaling phản ứng sau vài phút nên hụt khi tải tăng dựng đứng.

## Cần truy vấn thêm theo email người nhận. Thêm gì?
- [x] GSI
- [ ] LSI
- [ ] Scan có filter
- [ ] Sort key mới cho bảng
> Chỉ mục phụ với khóa khác. LSI phải giữ nguyên partition key của bảng.

## Ad-hoc report nhiều `JOIN`, giao dịch phức tạp. Chọn?
- [x] RDS
- [ ] DynamoDB có nhiều GSI
- [ ] ElastiCache
- [ ] OpenSearch
> Quan hệ hợp truy vấn linh hoạt. Mỗi GSI chỉ phục vụ một mẫu truy cập đã biết trước.

## File 6 GB tải lên S3 cần gì?
- [x] Multipart upload
- [ ] Transfer Acceleration
- [ ] Một lệnh PUT duy nhất
- [ ] Đổi sang lớp Glacier
> Một lệnh PUT giới hạn 5 GB. Transfer Acceleration giúp nhanh hơn, không nâng giới hạn của một lệnh PUT.

## Snapshot volume database nhiều đĩa phải chụp thế nào?
- [x] Đồng thời nhiều volume
- [ ] Lần lượt từng volume
- [ ] Chỉ volume chứa dữ liệu
- [ ] Volume log trước, dữ liệu sau
> Để dữ liệu nhất quán giữa các đĩa. Chụp lệch nhau vài giây thì log và dữ liệu không khớp.

## Cache đọc nhiều, ghi ít, chịu được dữ liệu trễ vài phút. Mẫu?
- [x] Cache-aside với TTL
- [ ] Write-behind
- [ ] Không TTL, xóa bằng tay
- [ ] Write-through không TTL
> Nạp khi hụt, có hạn. Write-behind hợp với ghi nhiều và chấp nhận rủi ro mất dữ liệu.

## Ảnh người dùng, database đơn hàng, thư mục cấu hình chung cho nhiều máy. Chọn lần lượt?
- [x] S3, RDS, EFS
- [ ] EBS, DynamoDB, S3
- [ ] EFS, S3, EBS
- [ ] S3, EFS, RDS
> Object, quan hệ, hệ file chia sẻ: mỗi loại một đúng chỗ.

## Multi-AZ đã bật. Ai đó chạy `DELETE` không `WHERE`. Cứu bằng gì?
- [x] Khôi phục point-in-time
- [ ] Failover sang bản dự phòng
- [ ] Đọc từ standby của Multi-AZ
- [ ] Khởi động lại instance chính
> Standby sao chép đồng bộ cả lệnh xóa.

## Cần đọc theo khóa với độ trễ thấp ở quy mô lớn, mẫu truy vấn biết trước. Nghiêng về?
- [x] DynamoDB
- [ ] RDS với nhiều join
- [ ] S3 kèm Athena
- [ ] EFS và file JSON
> DynamoDB mạnh khi thiết kế từ mẫu truy vấn đã biết.

## Bucket chứa file riêng tư phục vụ qua CloudFront. Cấu hình hợp lý?
- [x] Chặn công khai, chỉ cho CloudFront đọc
- [ ] Mở công khai bucket rồi giấu kỹ tên của nó
- [ ] Cho mọi người đọc, chặn ghi
- [ ] Đặt mật khẩu cho từng object
> Origin Access Control giữ bucket kín.

## Cache đặt trước database làm hỏng điều gì nếu không cẩn thận?
- [x] Tính mới của dữ liệu đọc ra
- [ ] Tính bền của dữ liệu đã ghi
- [ ] Khả năng tạo index mới
- [ ] Quyền truy cập của IAM
> Bản sao trong cache có thể cũ hơn nguồn.

## Sao lưu đã cấu hình đầy đủ. Điều gì chứng minh đạt RTO?
- [x] Đo thời gian một lần khôi phục thử
- [ ] Đếm số bản sao lưu hiện đang có trong vault
- [ ] Dung lượng của vault
- [ ] Lịch sao lưu chạy đúng giờ
> Chỉ khôi phục thật mới cho biết mất bao lâu.

## Bật mã hóa cho RDS đang chạy chưa mã hóa. Làm thế nào?
- [x] Sao snapshot có mã hóa rồi khôi phục
- [ ] Đổi một tùy chọn rồi khởi động lại instance
- [ ] Thêm read replica không mã hóa
- [ ] Gắn KMS key vào parameter group
> Không bật tại chỗ được; phải tạo instance mới từ bản sao mã hóa.

## Object Lock chế độ compliance, lỡ đặt 10 năm. Sửa được không?
- [x] Không, kể cả tài khoản root
- [ ] Được, nếu dùng quyền quản trị
- [ ] Được, bằng cách xóa lifecycle
- [ ] Được, sau khi tắt versioning
> Đó là mục đích của compliance, nên thử với thời hạn ngắn trước.
