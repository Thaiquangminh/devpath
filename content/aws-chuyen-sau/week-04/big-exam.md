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

**Phần mở rộng: xử lý tình huống** (không nhìn tài liệu)

7. Task mới liên tục bị dừng, service không đạt số mong muốn. Nêu thứ tự ba nơi bạn xem và lỗi hay gặp ở mỗi nơi.
8. ALB trả `502` và `504`. Hai mã này gợi ý hai nguyên nhân khác nhau nào?
9. Task ở subnet private không kéo được image. Liệt kê các đường cần có nếu không dùng NAT.
10. Một access key bị đẩy lên repo công khai. Viết bốn việc làm ngay theo thứ tự.

### Phần bổ sung
1. Sau khi chuyển task sang subnet private, deploy kẹt ở bước kéo image. Trình bày cách tìm và hai phương án mạng.
2. Hóa đơn NAT tăng gấp ba tuần này. Cách tìm nguồn lưu lượng và giảm.
3. ALB báo mọi target unhealthy sau bản mới dù log ứng dụng bình thường. Liệt kê những gì kiểm tra.
4. Một role CI có `iam:PassRole` trên `*`. Giải thích đường leo thang và sửa.
5. Bản phát hành đổi tên một cột. Viết trình tự triển khai không gián đoạn trên ECS.
6. Một AZ suy giảm, độ trễ tăng nhưng không chết hẳn. Bạn làm gì?

<!-- answer -->
Tự chấm, mỗi mục 1 điểm, đạt khi từ 8 điểm:
1. VPC `10.0.0.0/16`; 2 subnet public (ALB, NAT) và 2 subnet private (task) ở hai AZ; hoặc dùng VPC endpoint cho ECR, logs, S3 thay NAT.
2. `sg-alb` (443 từ Internet), `sg-app` (8080 chỉ từ `sg-alb`), `sg-db` (5432 chỉ từ `sg-app`).
3. Execution role: kéo ECR, ghi log, đọc secret. Task role: chỉ các hành động ứng dụng cần (ví dụ `s3:GetObject` trên bucket ảnh). Pipeline role: đẩy ECR và cập nhật service, nên dùng liên kết OIDC (không khóa dài hạn).
4. Task definition cố định tag theo commit; service 2 task trên 2 AZ; health check `/health`; rolling cộng circuit breaker (hoặc blue/green); rollback bằng task definition bản trước.
5. Chi phí: Budget và cảnh báo, gắn tag chi phí, endpoint thay NAT khi hợp lý, tắt môi trường dev ngoài giờ. Truy vết: CloudTrail đa Region lưu ở tài khoản log riêng, IAM Identity Center thay cho khóa dài hạn.
6. Mất một AZ thì task ở AZ còn lại tiếp tục phục vụ qua ALB; ECS tạo task thay thế ở AZ khả dụng; cần đủ dư tải (mỗi AZ chịu được toàn bộ lưu lượng) và CSDL có Multi-AZ.

Bốn điểm còn lại chấm trên toàn bài, mỗi ý 1 điểm:

- Trả lời được vì sao không dùng root, không để khóa trong mã.
- Có kế hoạch dọn dẹp tài nguyên thử nghiệm (NAT, ALB, EIP).
- Nêu được lý do chọn ECS thay vì EKS.
- Nêu được rủi ro chưa xử lý (ví dụ chưa có WAF, chưa sao lưu) và kế hoạch.

**Phần mở rộng**

7. Events của service (không đủ tài nguyên, health check hỏng); lý do dừng của task (không kéo được image, không đọc được secret, thoát với mã lỗi); CloudWatch Logs của container (ứng dụng ném lỗi lúc khởi động).
8. `502`: đích trả phản hồi hỏng hoặc đóng kết nối (ứng dụng sập, sai cổng hoặc giao thức). `504`: đích không trả lời trong thời gian chờ (chậm, treo, security group chặn).
9. Endpoint interface cho ECR (`ecr.api`, `ecr.dkr`), Gateway Endpoint cho S3 (nơi chứa lớp image), endpoint cho CloudWatch Logs và Secrets Manager nếu dùng; security group của endpoint cho phép 443 từ task.
10. Vô hiệu khóa; xem CloudTrail để biết khóa đã làm gì; thu hồi và xóa tài nguyên lạ ở mọi Region; thay bằng cách không cần khóa dài hạn và ghi lại sự cố. Xóa commit không đủ vì khóa phải coi như đã lộ.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Xem lý do dừng task; cần đường tới ECR, S3, logs: NAT, hoặc endpoint interface cho ECR cộng gateway endpoint S3; execution role và security group.
2. Flow Logs hoặc chỉ số NAT theo nguồn, Cost Explorer theo usage type; thêm gateway endpoint S3/DynamoDB, interface endpoint khi rẻ hơn, giảm tải trùng.
3. Cổng và đường dẫn health check, `sg-app` cho `sg-alb`, ứng dụng nghe `0.0.0.0`, mã trả về mong đợi, grace period.
4. CI tạo task chạy với role quản trị rồi dùng quyền đó; giới hạn ARN cụ thể và điều kiện `iam:PassedToService`.
5. Thêm cột, ghi cả hai, chép dữ liệu theo lô, chuyển đọc, rồi mới xóa ở bản sau; mỗi bước quay lui được.
6. Xác nhận bằng số đo theo AZ, rút AZ đó khỏi phục vụ (dịch chuyển vùng hoặc đổi subnet), bảo đảm đủ công suất, theo dõi database, ghi lại.
