---
title: Test tuần 4: Container trên AWS
---

## Tag nào tốt nhất để triển khai image lên production?
- [x] Tag theo commit hoặc phiên bản, bất biến
- [ ] latest
- [ ] Tag trùng tên nhánh
- [ ] Không cần tag
> Tag cố định giúp biết chính xác đang chạy gì và rollback được.

## Trong ECS, role nào dùng để ECS kéo image và đọc secret khi khởi động?
- [x] Task execution role
- [ ] Task role
- [ ] Service-linked role của S3
- [ ] Role của người dùng
> Execution role dành cho ECS; task role dành cho mã chạy trong container.

## Trong ECS, role nào dùng để mã của bạn đọc bucket S3?
- [x] Task role
- [ ] Task execution role
- [ ] Root account
- [ ] Instance profile của máy nhà
> Task role cấp quyền cho ứng dụng bên trong task.

## Chế độ mạng awsvpc của ECS có nghĩa là gì?
- [x] Mỗi task có interface mạng và IP riêng trong subnet, dùng security group riêng
- [ ] Mọi task dùng chung IP của máy
- [ ] Task không có mạng
- [ ] Task nằm ngoài VPC
> awsvpc cho từng task một ENI, thuận tiện áp security group chi tiết.

## Task Fargate ở subnet private kẹt PENDING vì không kéo được image. Nguyên nhân thường gặp là gì?
- [x] Thiếu NAT Gateway hoặc các VPC endpoint cho ECR, logs và S3
- [ ] Image quá nhỏ
- [ ] Thiếu license Windows
- [ ] Số task quá ít
> Task cần đường tới ECR và S3 (layer) và logs để khởi động.

## Chọn mặc định hợp lý cho đội nhỏ chạy một dịch vụ web trong container?
- [x] ECS Fargate
- [ ] EKS tự dựng đầy đủ
- [ ] Tự cài Kubernetes trên EC2
- [ ] Máy vật lý
> ECS Fargate ít việc vận hành nhất; EKS chỉ khi có lý do cụ thể.

## Mẫu thay đổi cơ sở dữ liệu an toàn khi hai phiên bản mã chạy chung một lúc là gì?
- [x] Expand/contract: thêm trước, chuyển dữ liệu, xóa sau ở bản khác
- [ ] Đổi tên cột ngay trong lần triển khai
- [ ] Xóa cột cũ cùng lúc với mã mới
- [ ] Tắt hệ thống để sửa
> Mã cũ vẫn phải chạy được với schema trong suốt quá trình.

## Ưu điểm lớn nhất của blue/green so với rolling là gì?
- [x] Rollback gần như tức thì bằng cách chuyển lưu lượng về môi trường cũ
- [ ] Không tốn thêm tài nguyên
- [ ] Không cần health check
- [ ] Tự sửa lỗi mã
> Môi trường cũ vẫn còn nguyên nên chuyển lại rất nhanh, đổi lại tốn tài nguyên tạm thời.
