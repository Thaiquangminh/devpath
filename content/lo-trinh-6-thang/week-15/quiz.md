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
