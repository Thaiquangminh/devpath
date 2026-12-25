---
title: Test tuần 1: Hàng đợi thông điệp: RabbitMQ và Kafka
---

## Tên nào đúng là một sự kiện?
- [x] OrderPaid
- [ ] SendEmail
- [ ] ChargeCard
- [ ] ResizeImage
> Sự kiện là việc đã xảy ra, đặt tên ở thì quá khứ.

## Trong RabbitMQ nên ack lúc nào để không mất thông điệp?
- [x] Sau khi xử lý thành công
- [ ] Ngay khi nhận
- [ ] Trước khi gọi database
- [ ] Không cần ack
> Ack sớm mà consumer sập thì thông điệp mất.

## Prefetch quá cao gây hậu quả gì?
- [x] Một consumer ôm hết việc trong khi consumer khác ngồi không
- [ ] Broker xóa thông điệp
- [ ] Mất tính bền
- [ ] Thông điệp bị nén
> Các thông điệp chưa ack bị giữ ở consumer đó.

## Topic có 6 partition, một nhóm có 10 consumer. Bao nhiêu consumer có việc?
- [x] 6
- [ ] 10
- [ ] 4
- [ ] 1
> Mỗi partition chỉ giao cho một consumer trong nhóm.

## Kafka đảm bảo thứ tự ở phạm vi nào?
- [x] Trong một partition
- [ ] Toàn bộ topic
- [ ] Toàn bộ cụm
- [ ] Trong một consumer group
> Cần thứ tự theo thực thể thì dùng mã thực thể làm khóa.

## Xử lý xong mới commit offset cho mức đảm bảo nào?
- [x] At-least-once
- [ ] At-most-once
- [ ] Exactly-once với mọi hệ thống ngoài
- [ ] Không đảm bảo gì
> Sập trước commit thì thông điệp được xử lý lại.

## Rủi ro khi tăng số partition của topic đang dùng khóa?
- [x] Sự kiện mới của một khóa có thể sang partition khác, mất thứ tự
- [ ] Mất toàn bộ dữ liệu cũ
- [ ] Consumer phải viết lại
- [ ] Offset về 0
> Partition tính từ hash của khóa chia cho số partition.

## Dead-letter queue cần kèm theo điều gì mới có ích?
- [x] Cảnh báo và cách xử lý lại
- [ ] Prefetch bằng 0
- [ ] Nhiều exchange fanout
- [ ] autoAck bằng true
> Hàng đợi lỗi không ai xem cũng như vứt thông điệp.
