---
title: Test tuần 17: Distributed systems: consistency và failure
---

## Theo CAP, khi mạng bị chia cắt phải chọn giữa?
- [x] Consistency và availability
- [ ] Cost và speed
- [ ] CPU và RAM
- [ ] Đọc và ghi
> P là điều xảy ra ngoài ý muốn.

## Timeout xảy ra khi gọi thanh toán, ta biết gì?
- [x] Không biết bên kia đã xử lý hay chưa
- [ ] Chắc chắn thất bại
- [ ] Chắc chắn thành công
- [ ] Mạng ổn
> Cần idempotency hoặc tra trạng thái.

## Fencing token dùng để làm gì?
- [x] Chặn chủ khóa cũ ghi sau khi khóa hết hạn
- [ ] Mã hóa mật khẩu
- [ ] Nén dữ liệu
- [ ] Phân trang
> Kho dữ liệu từ chối token nhỏ hơn.

## Saga xử lý thất bại bằng cách nào?
- [x] Hành động bù trừ
- [ ] Một ACID xuyên mọi service
- [ ] Bỏ qua
- [ ] Restart DB
> Mỗi bước có bước hoàn tác nghiệp vụ.

## Vì sao không tin đồng hồ máy để sắp thứ tự sự kiện?
- [x] Đồng hồ các máy lệch nhau
- [ ] Đồng hồ không có giây
- [ ] C# không đọc được giờ
- [ ] UTC đổi hằng ngày
> Dùng version hoặc sequence.

## Retry storm là gì?
- [x] Nhiều tầng cùng retry làm tải nhân lên
- [ ] Mất điện
- [ ] Lỗi DNS
- [ ] Cache hit cao
> Đặt ngân sách retry.

## Idempotency key do ai tạo thường hợp lý?
- [x] Client, một key cho mỗi thao tác
- [ ] DB sau khi xử lý xong
- [ ] Mỗi lần retry tạo key mới
- [ ] Load balancer
> Retry phải giữ nguyên key.

## Exactly-once thực tế thường đạt bằng?
- [x] At-least-once cộng xử lý idempotent
- [ ] Tăng timeout
- [ ] Một server duy nhất
- [ ] Bỏ ack
> Hiệu ứng chỉ xảy ra một lần.
