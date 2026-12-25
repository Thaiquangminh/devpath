---
title: Test tuần 2: Tin cậy: không mất, không trùng, không kẹt
---

## Cách ghi nhận thông điệp đã xử lý nào an toàn?
- [x] Ghi mã thông điệp cùng transaction với thay đổi dữ liệu
- [ ] Ghi trước ở transaction riêng
- [ ] Ghi sau ở transaction riêng
- [ ] Lưu trong bộ nhớ của consumer
> Tách transaction sẽ gây mất hoặc trùng khi sập ở giữa.

## Mã thông điệp dùng chống trùng nên do ai sinh?
- [x] Bên gửi, giữ nguyên khi gửi lại
- [ ] Consumer lúc nhận
- [ ] Broker mỗi lần giao
- [ ] Database lúc ghi inbox
> Mã sinh lúc nhận thì mỗi lần giao lại khác nhau.

## Outbox cho mức đảm bảo nào?
- [x] At-least-once, nên bên nhận phải idempotent
- [ ] Exactly-once tới mọi bên nhận
- [ ] At-most-once
- [ ] Không gửi lại bao giờ
> Sập sau khi gửi mà chưa đánh dấu thì sẽ gửi lại.

## Vì sao bộ gửi outbox không nên chỉ nhớ id lớn nhất đã đọc?
- [x] Id nhỏ hơn có thể commit muộn hơn và bị bỏ sót
- [ ] Id có thể âm
- [ ] Id bị trùng
- [ ] PostgreSQL không cho đọc id
> Số thứ tự cấp lúc chèn, không phải lúc commit.

## Gọi thu tiền bị hết giờ thì nên làm gì?
- [x] Hỏi trạng thái hoặc gửi lại với cùng idempotency key
- [ ] Coi như thất bại và hủy đơn
- [ ] Coi như thành công
- [ ] Thu lại với khóa mới
> Hết giờ nghĩa là chưa biết kết quả.

## Trong saga nên đặt bước khó hoàn tác ở đâu?
- [x] Sau các bước dễ bù trừ
- [ ] Đầu tiên
- [ ] Ở bất kỳ đâu
- [ ] Ngoài saga và không theo dõi
> Càng muộn thì càng ít khi phải bù trừ nó.

## Vì sao backoff cần jitter?
- [x] Để các client không cùng thử lại vào một thời điểm
- [ ] Để thời gian chờ ngắn hơn
- [ ] Để mã hóa yêu cầu
- [ ] Để thay cho circuit breaker
> Chờ giống nhau thì tạo ra từng đợt tải dồn.

## Dịch vụ gợi ý sản phẩm hỏng thì trang sản phẩm nên thế nào?
- [x] Ẩn phần gợi ý và vẫn hiển thị trang
- [ ] Trả lỗi 500
- [ ] Chờ tới khi dịch vụ sống lại
- [ ] Chuyển về trang chủ
> Đó là phụ thuộc mềm.
