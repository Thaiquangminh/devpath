---
title: Test lớn 3 (tuần 9–12): Hệ phân tán, bảo mật, kiến trúc
---

<!-- exercise -->
1. Vẽ (bằng chữ) kiến trúc API chạy 2 instance, có health check.
2. Đảm bảo duyệt đơn thì event `ApplicationApproved` không bị mất.
3. Chặn người dùng xem đơn của người khác.
4. Đặt quy tắc "chỉ duyệt đơn khi mèo available" vào tầng nào?

<!-- answer -->
1. Client → load balancer (kiểm readiness) → 2 API stateless → PostgreSQL và Redis; cần dự phòng DB.
2. Outbox: cập nhật đơn và chèn event cùng giao dịch; publisher gửi vào queue; consumer lưu message id để chống trùng; có DLQ.
3. Query lọc theo `user_id` lấy từ token, hoặc kiểm tra quyền sở hữu ở server; trả 404.
4. Domain (method `Approve` kiểm tra trạng thái), cộng điều kiện ở câu UPDATE để an toàn khi đồng thời.
