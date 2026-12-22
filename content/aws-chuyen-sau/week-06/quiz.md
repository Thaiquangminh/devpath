---
title: Test tuần 6: Messaging và tích hợp
---

## Vì sao consumer SQS phải idempotent?
- [x] Thông điệp có thể được giao nhiều hơn một lần
- [ ] Hàng đợi luôn mất thông điệp
- [ ] SQS không hỗ trợ xóa
- [ ] Do giới hạn 256 KB
> Standard queue giao ít nhất một lần, và thông điệp hiện lại khi hết visibility timeout.

## Visibility timeout đặt quá nhỏ so với thời gian xử lý sẽ gây ra điều gì?
- [x] Thông điệp hiện lại và bị xử lý trùng khi consumer đầu chưa xong
- [ ] Thông điệp bị xóa ngay
- [ ] Hàng đợi chuyển thành FIFO
- [ ] Không ảnh hưởng gì
> Hết timeout mà chưa xóa thì thông điệp xuất hiện lại cho consumer khác.

## Mục đích của Dead-Letter Queue là gì?
- [x] Giữ thông điệp lỗi nhiều lần để điều tra mà không chặn hàng đợi chính
- [ ] Tăng tốc độ gửi
- [ ] Mã hóa dữ liệu
- [ ] Thay thế SNS
> Sau maxReceiveCount lần, thông điệp được chuyển sang DLQ.

## Mẫu fan-out phổ biến trên AWS là gì?
- [x] SNS topic đẩy tới nhiều hàng đợi SQS
- [ ] Một hàng đợi có nhiều producer cùng xóa
- [ ] Lambda gọi lẫn nhau theo vòng
- [ ] S3 chép sang S3
> Mỗi dịch vụ có hàng đợi riêng nên tốc độ và thử lại độc lập.

## EventBridge khác SNS ở điểm nào?
- [x] Định tuyến theo nội dung sự kiện bằng quy tắc, tích hợp nguồn AWS và SaaS
- [ ] Chỉ gửi email
- [ ] Không có đích Lambda
- [ ] Chỉ chạy trong một AZ
> EventBridge khớp event pattern và gửi tới nhiều loại target; có cả lịch.

## Step Functions Standard phù hợp nhất với trường hợp nào?
- [x] Quy trình nghiệp vụ nhiều bước, chạy lâu, cần lịch sử từng bước
- [ ] Xử lý hàng trăm nghìn sự kiện ngắn mỗi giây
- [ ] Lưu trữ tệp
- [ ] Phân giải DNS
> Standard chạy được tới một năm và ghi lại từng bước; Express dành cho khối lượng lớn ngắn.

## Khác biệt chính giữa Kinesis Data Streams và SQS là gì?
- [x] Bản ghi Kinesis vẫn còn sau khi đọc và có thể phát lại, nhiều consumer đọc độc lập
- [ ] Kinesis không có thứ tự
- [ ] SQS lưu vĩnh viễn
- [ ] Kinesis chỉ có một consumer
> Kinesis là nhật ký có thời hạn lưu; SQS xóa thông điệp sau khi xử lý.

## Trong Kinesis, thứ tự được bảo đảm trong phạm vi nào?
- [x] Trong cùng một shard (cùng partition key)
- [ ] Toàn bộ stream giữa mọi key
- [ ] Toàn bộ tài khoản
- [ ] Không bao giờ
> Cùng partition key vào cùng shard nên giữ thứ tự cho key đó.
