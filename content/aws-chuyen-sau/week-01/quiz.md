---
title: Test tuần 1: Nền tảng AWS và IAM
---

## Ranh giới chịu lỗi nhỏ nhất mà bạn nên trải workload qua để sống sót khi một trung tâm dữ liệu mất điện là gì?
- [x] Availability Zone (ít nhất 2 AZ)
- [ ] Một EC2 lớn hơn
- [ ] Một edge location
- [ ] Một bucket S3
> AZ là đơn vị chịu lỗi. Chạy ở 2 AZ trở lên thì mất một AZ vẫn phục vụ được.

## Theo mô hình trách nhiệm chung, việc nào là của khách hàng?
- [x] Cấu hình IAM và vá hệ điều hành trên EC2
- [ ] Bảo vệ vật lý trung tâm dữ liệu
- [ ] Thay ổ cứng hỏng của máy chủ vật lý
- [ ] Bảo trì hypervisor
> AWS lo bảo mật của đám mây; bạn lo bảo mật trong đám mây: dữ liệu, IAM, mạng, hệ điều hành trên EC2.

## Khi một câu lệnh vừa có Allow vừa có Deny rõ ràng cùng khớp, kết quả là gì?
- [x] Bị từ chối, vì Deny luôn thắng
- [ ] Được phép, vì Allow đến trước
- [ ] Tùy thứ tự viết trong policy
- [ ] Được phép nếu là admin
> Explicit Deny luôn có ưu tiên cao nhất.

## Để cho phép tải object từ bucket, Resource của s3:GetObject phải là gì?
- [x] ARN của bucket kèm /* (ví dụ arn:aws:s3:::ten-bucket/*)
- [ ] Chỉ ARN của bucket, không có /*
- [ ] Dấu * cho mọi Region
- [ ] Tên Region
> GetObject áp lên đối tượng nên cần /*; ListBucket áp lên chính bucket.

## Vì sao nên dùng role cho ứng dụng chạy trên EC2 thay vì access key?
- [x] Role cấp thông tin đăng nhập tạm thời, tự làm mới, không có bí mật lâu dài để lộ
- [ ] Role rẻ hơn access key
- [ ] Access key không dùng được trên EC2
- [ ] Role chạy nhanh hơn
> Thông tin tạm thời hết hạn nhanh và SDK tự lấy; access key dài hạn dễ lộ và khó xoay vòng.

## SCP làm gì?
- [x] Đặt trần quyền cho tài khoản hoặc OU, nhưng tự nó không cấp quyền
- [ ] Cấp quyền admin cho tài khoản
- [ ] Mã hóa dữ liệu S3
- [ ] Lưu nhật ký API
> SCP chỉ giới hạn; muốn thao tác được vẫn cần policy Allow và không bị SCP chặn.

## Trust policy của role trả lời câu hỏi nào?
- [x] Ai được phép assume role này
- [ ] Role làm được những gì
- [ ] Role hết hạn lúc nào
- [ ] Role nằm ở Region nào
> Trust policy xác định Principal được assume; permission policy xác định quyền sau khi assume.

## Dịch vụ nào ghi lại ai đã gọi API gì, lúc nào?
- [x] CloudTrail
- [ ] CloudWatch Metrics
- [ ] Route 53
- [ ] Budgets
> CloudTrail là nhật ký kiểm toán các lời gọi API.
