---
title: Test tuần 10: Messaging và event-driven systems
---

## Khi nào nên dùng queue thay vì gọi đồng bộ?
- [x] Việc không cần kết quả ngay và cần đệm tải
- [ ] Người dùng cần kết quả tức thì
- [ ] Để giảm số bảng
- [ ] Để bỏ idempotency
> Queue tách tốc độ bên gửi và bên nhận.

## At-least-once delivery nghĩa là?
- [x] Message có thể được giao hơn một lần
- [ ] Đúng một lần
- [ ] Có thể mất tùy ý
- [ ] Luôn đúng thứ tự
> Consumer phải idempotent.

## Visibility timeout trong SQS là gì?
- [x] Thời gian message bị ẩn khi đang được xử lý
- [ ] Thời gian lưu message
- [ ] Thời gian tạo queue
- [ ] Độ trễ mạng
> Không xóa kịp thì message hiện lại.

## Dead-letter queue dùng để làm gì?
- [x] Giữ message xử lý lỗi nhiều lần để điều tra
- [ ] Tăng tốc
- [ ] Lưu cache
- [ ] Xóa message ngay
> Tránh message độc chặn hàng đợi.

## Outbox pattern giải quyết gì?
- [x] Ghi DB và phát event không bị lệch nhau
- [ ] Chống SQL injection
- [ ] Nén message
- [ ] Xác thực người dùng
> Event được ghi cùng giao dịch rồi mới gửi.

## SQS FIFO đảm bảo thứ tự trong phạm vi nào?
- [x] Cùng message group
- [ ] Toàn bộ tài khoản
- [ ] Mọi queue
- [ ] Theo consumer
> Group khác nhau xử lý song song.

## Eventual consistency là?
- [x] Các bản dữ liệu sẽ khớp sau một khoảng trễ
- [ ] Luôn khớp tức thì
- [ ] Không bao giờ khớp
- [ ] Chỉ có ở SQL
> UI cần xử lý khoảng trễ này.

## Consumer chống xử lý trùng bằng cách nào?
- [x] Lưu message id đã xử lý với unique constraint
- [ ] Tăng timeout
- [ ] Thêm consumer
- [ ] Bỏ ack
> Ghi id cùng giao dịch nghiệp vụ.
