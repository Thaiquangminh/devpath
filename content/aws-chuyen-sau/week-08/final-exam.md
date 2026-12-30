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

**Phần mở rộng: câu hỏi ngắn**

11. Đơn nhận nuôi được ghi vào database nhưng email không bao giờ tới. Nêu hai chỗ có thể mất sự kiện và cách vá từng chỗ.
12. p99 tăng gấp năm nhưng CPU của API vẫn thấp. Bạn xem gì tiếp?
13. Tính sẵn sàng của chuỗi ALB 99,99% → API 99,95% → database 99,95%.
14. Sau khi xoay mật khẩu database, một nửa request lỗi xác thực. Giải thích và sửa.

### Phần bổ sung
1. Khách bị trừ cọc hai lần trong một đợt mạng chập chờn. Phân tích đường đi và vá.
2. Một access key của CI cũ xuất hiện trên mạng. Kế hoạch 1 giờ đầu và việc dài hạn.
3. Ứng dụng chậm lúc 20:00 mỗi ngày. Nêu cách dùng số đo để khoanh vùng từ CloudFront tới database.
4. Yêu cầu RPO 5 phút, RTO 1 giờ cho database ở Region khác. Đề xuất và cách diễn tập.
5. Chi phí cần giảm 30% mà không hạ SLO. Trình tự việc làm.
6. DLQ tăng đều suốt đêm không ai biết. Thiết kế phát hiện và xử lý.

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

**Phần mở rộng**

11. Giữa lúc commit và lúc publish (dùng outbox); ở consumer khi xử lý lỗi quá số lần (DLQ, alarm, redrive sau khi sửa).
12. Thời gian chờ phụ thuộc: số kết nối và độ trễ database, pool cạn, lời gọi dịch vụ ngoài, trace trong X-Ray để biết đoạn nào chiếm thời gian.
13. 0,9999 × 0,9995 × 0,9995 ≈ 99,89%.
14. Task giữ mật khẩu cũ (biến môi trường nạp lúc khởi động hoặc cache). Đọc lại secret khi gặp lỗi xác thực, phát hành lại service, hoặc dùng kiểu xoay hai user.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Client thử lại và message lặp; khóa idempotency từ client tới cổng thanh toán, ràng buộc duy nhất ở database, đối soát và hoàn tiền.
2. Vô hiệu khóa, xem CloudTrail mọi Region, xóa tài nguyên lạ, báo người liên quan; sau đó chuyển sang OIDC, quét bí mật, SCP, cảnh báo.
3. So p99 theo từng tầng: cache hit, ALB target time, CPU và bộ nhớ task, kết nối và wait của database, trace; kiểm việc định kỳ chạy lúc đó.
4. Sao lưu hoặc replica chéo Region cộng PITR, hạ tầng bằng mã, đo thời gian khôi phục thật theo lịch, có đường quay về.
5. Đo theo dịch vụ và tag, xóa thứ không dùng, rightsizing, endpoint và cache, rồi Savings Plans; theo dõi SLO sau mỗi bước.
6. Alarm trên số message và tuổi message của DLQ, người trực và runbook, sửa lỗi rồi redrive, consumer idempotent.
