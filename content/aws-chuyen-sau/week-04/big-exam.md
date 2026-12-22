---
title: Test lớn 1 (tuần 1–4): Đưa API CatHub lên AWS
---

<!-- exercise -->
Thiết kế và mô tả việc đưa **API CatHub** lên AWS trong một tài khoản `cathub-prod`:
1. Sơ đồ mạng: VPC, subnet public/private ở 2 AZ, nơi đặt ALB, ECS task, NAT hoặc endpoint.
2. Danh sách security group và quy tắc theo tầng.
3. Danh sách IAM role (execution role, task role, role cho pipeline) kèm quyền tối thiểu cho từng role.
4. Cách triển khai: ECS Fargate, ECR, health check, chiến lược release và rollback.
5. Ba biện pháp kiểm soát chi phí và hai biện pháp truy vết (ai làm gì).
6. Viết ngắn: điều gì xảy ra nếu một AZ mất điện?

<!-- answer -->
Tự chấm, mỗi mục 1 điểm, đạt khi từ 8 điểm:
1. VPC `10.0.0.0/16`; 2 subnet public (ALB, NAT) và 2 subnet private (task) ở hai AZ; hoặc dùng VPC endpoint cho ECR, logs, S3 thay NAT.
2. `sg-alb` (443 từ Internet), `sg-app` (8080 chỉ từ `sg-alb`), `sg-db` (5432 chỉ từ `sg-app`).
3. Execution role: kéo ECR, ghi log, đọc secret. Task role: chỉ các hành động ứng dụng cần (ví dụ `s3:GetObject` trên bucket ảnh). Pipeline role: đẩy ECR và cập nhật service, nên dùng liên kết OIDC (không khóa dài hạn).
4. Task definition cố định tag theo commit; service 2 task trên 2 AZ; health check `/health`; rolling cộng circuit breaker (hoặc blue/green); rollback bằng task definition bản trước.
5. Chi phí: Budget và cảnh báo, gắn tag chi phí, endpoint thay NAT khi hợp lý, tắt môi trường dev ngoài giờ. Truy vết: CloudTrail đa Region lưu ở tài khoản log riêng, IAM Identity Center thay cho khóa dài hạn.
6. Mất một AZ thì task ở AZ còn lại tiếp tục phục vụ qua ALB; ECS tạo task thay thế ở AZ khả dụng; cần đủ dư tải (mỗi AZ chịu được toàn bộ lưu lượng) và CSDL có Multi-AZ.
7. Trả lời được vì sao không dùng root, không để khóa trong mã.
8. Có kế hoạch dọn dẹp tài nguyên thử nghiệm (NAT, ALB, EIP).
9. Nêu được lý do chọn ECS thay vì EKS.
10. Nêu được rủi ro chưa xử lý (ví dụ chưa có WAF, chưa sao lưu) và kế hoạch.
