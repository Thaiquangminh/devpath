---
title: Test tuần 7: Bảo mật và quan sát
---

## Trong mã hóa phong bì (envelope encryption), khóa nào không bao giờ rời KMS?
- [x] KMS key (khóa chính)
- [ ] Data key bản rõ
- [ ] Mật khẩu người dùng
- [ ] Khóa SSH
> Dữ liệu được mã hóa bằng data key; chỉ KMS key dùng để bảo vệ data key và nằm trong KMS.

## Nên dùng dịch vụ nào cho mật khẩu CSDL cần xoay vòng tự động?
- [x] Secrets Manager
- [ ] Biến môi trường trong Dockerfile
- [ ] User data
- [ ] Tag của EC2
> Secrets Manager hỗ trợ xoay vòng tự động tích hợp RDS.

## Vì sao nên chạy WAF ở chế độ Count trước khi Block?
- [x] Để kiểm tra có chặn nhầm người dùng thật không
- [ ] Để tắt log
- [ ] Vì Count nhanh hơn
- [ ] Vì Block bị cấm
> Count ghi nhận mà không chặn, giúp tinh chỉnh rule.

## GuardDuty phát hiện mối đe dọa bằng cách nào?
- [x] Phân tích CloudTrail, VPC Flow Logs, DNS logs mà không cần cài agent
- [ ] Cài phần mềm diệt virus vào mọi EC2
- [ ] Quét mã nguồn
- [ ] Chặn mọi cổng
> GuardDuty dùng nguồn log sẵn có của AWS.

## AWS Config được dùng chủ yếu để làm gì?
- [x] Ghi lịch sử cấu hình và đánh giá tuân thủ bằng rule
- [ ] Tăng tốc mạng
- [ ] Lưu bí mật
- [ ] Cân tải
> Config giúp biết cấu hình đang đúng chuẩn hay lệch chuẩn.

## Cảnh báo tốt nên gắn với điều gì?
- [x] Triệu chứng người dùng thấy (tỉ lệ lỗi, độ trễ) và có runbook hành động
- [ ] Mọi chỉ số có thể đo
- [ ] Chỉ CPU của máy
- [ ] Không cần hành động
> Cảnh báo theo triệu chứng giảm nhiễu và dẫn tới hành động rõ ràng.

## Error budget của SLO 99,9% trong 30 ngày xấp xỉ bao nhiêu?
- [x] Khoảng 43 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 4 phút
- [ ] Không có
> 0,1% của 43.200 phút là khoảng 43 phút.

## Luồng đăng nhập chuẩn cho ứng dụng web công khai với Cognito là gì?
- [x] Authorization Code với PKCE
- [ ] Implicit flow
- [ ] Gửi mật khẩu thẳng cho API
- [ ] Lưu mật khẩu trong localStorage
> Code + PKCE tránh lộ token trên URL và an toàn cho client công khai.
