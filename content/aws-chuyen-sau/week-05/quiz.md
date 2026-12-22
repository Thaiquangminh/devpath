---
title: Test tuần 5: Lưu trữ và cơ sở dữ liệu
---

## Cách nào cho người dùng tải ảnh lên S3 mà không đưa dữ liệu qua API của bạn?
- [x] Presigned URL cấp bởi API sau khi xác thực
- [ ] Công khai bucket cho mọi người ghi
- [ ] Gửi khóa truy cập cho trình duyệt
- [ ] Dùng FTP vào EC2
> Presigned URL cho client gửi thẳng tới S3 trong thời gian ngắn, không lộ khóa.

## Tính năng S3 nào giúp khôi phục object lỡ xóa hoặc lỡ ghi đè?
- [x] Versioning
- [ ] Transfer Acceleration
- [ ] Intelligent-Tiering
- [ ] Requester Pays
> Versioning giữ các phiên bản cũ; xóa chỉ thêm delete marker.

## Volume EBS gắn được vào máy ở đâu?
- [x] Máy trong cùng Availability Zone với volume
- [ ] Máy ở bất kỳ Region nào
- [ ] Nhiều máy ở nhiều Region
- [ ] Chỉ Lambda
> EBS nằm trong một AZ; muốn sang AZ khác thì dùng snapshot.

## Kiểu lưu trữ nào cho nhiều máy cùng mount một thư mục chia sẻ?
- [x] EFS
- [ ] Một volume EBS thường
- [ ] Instance store
- [ ] Glacier
> EFS là hệ thống tệp NFS dùng chung nhiều máy, nhiều AZ.

## Multi-AZ trong RDS thường nhằm mục đích gì?
- [x] Sẵn sàng cao với failover tự động
- [ ] Tăng tốc đọc bằng nhiều bản sao đọc được
- [ ] Giảm chi phí
- [ ] Chạy ở nhiều Region
> Multi-AZ là bản dự phòng đồng bộ để failover; tăng đọc dùng Read Replica.

## Khôi phục RDS về một thời điểm (point-in-time) tạo ra gì?
- [x] Một instance mới với endpoint mới
- [ ] Ghi đè lên instance hiện tại
- [ ] Chỉ khôi phục bảng đã chọn tại chỗ
- [ ] Một bản sao S3
> Khôi phục luôn tạo instance mới; cần đổi cấu hình kết nối.

## Thiết kế DynamoDB nên bắt đầu từ đâu?
- [x] Từ danh sách mẫu truy cập (câu truy vấn) cần phục vụ
- [ ] Từ sơ đồ ERD chuẩn hóa
- [ ] Từ số lượng bảng mong muốn
- [ ] Từ tên cột
> DynamoDB không có join, nên khóa và chỉ mục phải phục vụ đúng các truy vấn.

## Mẫu cache nào phổ biến: đọc cache trước, trượt thì đọc DB rồi nạp lại cache?
- [x] Cache-aside
- [ ] Write-behind
- [ ] Read-replica
- [ ] Sharding
> Cache-aside (lazy loading) đặt TTL và xóa khi dữ liệu đổi.
