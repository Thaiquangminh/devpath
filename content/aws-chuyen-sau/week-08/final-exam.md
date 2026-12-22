---
title: Bài test cuối khóa: toàn bộ AWS chuyên sâu
---

<!-- exercise -->
Thiết kế cho **CatHub 100.000 người dùng/ngày** (đỉnh gấp 8 lần trung bình) một kiến trúc production trên AWS và trả lời trong 60 phút:
1. Cấu trúc tài khoản và cách đăng nhập của đội (Organizations, Identity Center).
2. Mạng: VPC, subnet, security group, đường ra Internet, endpoint.
3. Tính toán và triển khai: dịch vụ chạy API, worker, co giãn, pipeline.
4. Dữ liệu: RDS hay DynamoDB, cache, ảnh ở đâu, sao lưu, DR (nêu RTO/RPO).
5. Bất đồng bộ: hàng đợi, sự kiện nào, xử lý lỗi và idempotency.
6. Bảo mật: IAM role, bí mật, mã hóa, WAF, phát hiện và phản ứng.
7. Quan sát: SLO, alarm, dashboard, log.
8. Chi phí: ba khoản lớn nhất, ba cách giảm, cách theo dõi.
9. Một sự cố giả định (mất AZ, khóa bị lộ hoặc triển khai lỗi) và cách bạn xử lý từng bước.
10. Ba đánh đổi lớn bạn đã chọn và vì sao.

<!-- answer -->
Tự chấm, mỗi mục 1 điểm, đạt khi từ 8 điểm:
1. Tài khoản riêng cho `management`, `dev`, `prod`, `log-archive`/`security`; đăng nhập qua Identity Center với permission set; SCP chặn Region và hành động nguy hiểm.
2. VPC hai AZ, subnet public (ALB) và private (task, CSDL); security group theo tầng tham chiếu lẫn nhau; Gateway Endpoint S3 và Interface Endpoint cần thiết; NAT chỉ khi cần.
3. API và worker trên ECS Fargate (hoặc lựa chọn khác có lý do), tag image theo commit, target tracking theo `RequestCountPerTarget` hoặc độ dài hàng đợi; pipeline OIDC, rollback bằng task definition cũ, circuit breaker.
4. RDS PostgreSQL Multi-AZ cho dữ liệu quan hệ; Redis cache-aside cho trang nóng; ảnh ở S3 sau CloudFront (OAC); AWS Backup và sao chép chéo Region; DR Pilot Light hoặc Warm Standby với RTO và RPO có con số và đã diễn tập.
5. SQS cho việc xử lý ảnh với DLQ; SNS/EventBridge cho sự kiện "CatAdopted"; consumer idempotent; Step Functions cho quy trình nhận nuôi nhiều bước có bù trừ.
6. Role riêng cho từng dịch vụ (task role, execution role, role pipeline), Secrets Manager có xoay vòng, KMS cho dữ liệu, WAF (managed rules, rate limit), GuardDuty và Security Hub, kế hoạch phản ứng sự cố.
7. SLO có con số và error budget, alarm theo triệu chứng, dashboard, log JSON có `traceId`, X-Ray hoặc OpenTelemetry.
8. Khoản lớn: Fargate/EC2, RDS, truyền dữ liệu (NAT, CloudFront); cách giảm: Savings Plans, endpoint, cache CDN, rightsizing, lifecycle; theo dõi bằng tag, Budgets và Anomaly Detection.
9. Mô tả chuỗi: phát hiện, cô lập, khôi phục, xác minh, viết postmortem; ví dụ mất AZ: ALB loại AZ hỏng, ECS tạo task ở AZ còn lại, RDS failover 1 đến 2 phút, ứng dụng thử lại kết nối.
10. Nêu rõ đánh đổi: ECS thay EKS (đơn giản hơn), RDS thay DynamoDB (truy vấn linh hoạt), Fargate thay EC2 (ít vận hành, giá cao hơn một chút), Pilot Light thay Active/Active (rẻ hơn, RTO dài hơn).
