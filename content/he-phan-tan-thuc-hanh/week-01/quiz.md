---
title: Test tuần 1: Hàng đợi thông điệp: RabbitMQ và Kafka
---

## Tên nào đúng là một sự kiện?
- [x] OrderPaid
- [ ] PayOrder
- [ ] OrderPayment
- [ ] ProcessPaidOrder
> Sự kiện là việc đã xảy ra, đặt tên ở thì quá khứ. `ProcessPaidOrder` có chữ "Paid" nhưng vẫn là lệnh yêu cầu xử lý.

## Trong RabbitMQ nên ack lúc nào để không mất thông điệp?
- [x] Sau khi xử lý thành công
- [ ] Ngay khi nhận, trước khi xử lý
- [ ] Sau khi đọc được nội dung hợp lệ
- [ ] Khi broker giao, bằng `autoAck`
> Ack sớm mà consumer sập thì thông điệp mất. Đọc được nội dung chưa có nghĩa là việc đã xong.

## Prefetch quá cao gây hậu quả gì?
- [x] Một consumer ôm hết việc trong khi consumer khác ngồi không
- [ ] Broker chặn producer vì consumer nhận không kịp
- [ ] Thông điệp chưa ack bị chuyển sang dead-letter vì quá hạn
- [ ] Thông điệp được giao cho nhiều consumer cùng lúc
> Các thông điệp chưa ack bị giữ ở consumer đó, người khác không lấy được.

## Topic có 6 partition, một nhóm có 10 consumer. Bao nhiêu consumer có việc?
- [x] 6
- [ ] 10
- [ ] 4
- [ ] 5
> Mỗi partition chỉ giao cho một consumer trong nhóm, nên 4 consumer còn lại đứng chờ.

## Kafka đảm bảo thứ tự ở phạm vi nào?
- [x] Trong một partition
- [ ] Trong một topic
- [ ] Trong một consumer group
- [ ] Trong một producer
> Cần thứ tự theo thực thể thì dùng mã thực thể làm khóa. Một producer gửi vào nhiều partition thì giữa các partition cũng không có thứ tự.

## Xử lý xong mới commit offset cho mức đảm bảo nào?
- [x] At-least-once
- [ ] At-most-once
- [ ] Exactly-once
- [ ] Exactly-once trong một nhóm
> Sập trước commit thì thông điệp được xử lý lại. At-most-once là khi commit **trước** rồi mới xử lý.

## Rủi ro khi tăng số partition của topic đang dùng khóa?
- [x] Sự kiện mới của một khóa có thể sang partition khác, mất thứ tự
- [ ] Dữ liệu cũ bị chia lại, consumer phải đọc lại từ đầu
- [ ] Offset đã commit của nhóm không còn dùng được nữa
- [ ] Số bản sao của mỗi partition giảm đi tương ứng
> Partition tính từ hash của khóa chia cho số partition. Dữ liệu cũ và offset cũ vẫn nguyên chỗ.

## Dead-letter queue cần kèm theo điều gì mới có ích?
- [x] Cảnh báo và cách xử lý lại
- [ ] TTL để tự dọn tin cũ
- [ ] Consumer tự gửi lại ngay
- [ ] Một bản sao trên Kafka
> Hàng đợi lỗi không ai xem cũng như vứt thông điệp. Tự gửi lại ngay thì tin lỗi vĩnh viễn chạy vòng mãi.

## Cần biết ngay mã giảm giá còn dùng được không. Cách tích hợp?
- [x] Gọi trực tiếp và chờ trả lời
- [ ] Gửi lệnh, nhận kết quả qua sự kiện
- [ ] Phát sự kiện, bên mã giảm giá tự kiểm
- [ ] Cho dùng trước rồi đối soát sau

> Cần câu trả lời để hiển thị ngay. Trả lời qua sự kiện vẫn được nhưng phải chờ và ghép kết quả, phức tạp mà không lợi gì.

## Publisher confirms bảo đảm điều gì?
- [x] Broker đã nhận thông điệp
- [ ] Consumer đã nhận thông điệp
- [ ] Thông điệp đã vào ít nhất một queue
- [ ] Thông điệp chỉ được ghi một lần

> Chỉ về chặng gửi. Không queue nào khớp thì vẫn được xác nhận; mất xác nhận rồi gửi lại thì có hai bản.

## `basic.nack` requeue trên quorum queue (bản 4.4 đã kiểm) với thông điệp độc?
- [x] Quay vòng mãi dù có giới hạn
- [ ] Vào dead-letter khi chạm giới hạn
- [ ] Bị xóa khi chạm giới hạn
- [ ] Bị khóa tới khi có người xử lý

> Kiểu trả về này không tăng bộ đếm, nên giới hạn không bao giờ chạm tới.

## Hai nhóm consumer cùng đọc một topic Kafka thì?
- [x] Mỗi nhóm nhận đủ, offset riêng
- [ ] Chia nhau partition, mỗi nhóm một phần
- [ ] Nhóm sau chỉ nhận tin nhóm trước bỏ lại
- [ ] Mỗi nhóm nhận đủ, chung một offset

> Đọc độc lập. Chia nhau partition chỉ xảy ra giữa các consumer trong **cùng** một nhóm.

## Cách giữ đúng thứ tự mà vẫn xử lý song song trong một consumer?
- [x] Chia theo khóa vào các hàng đợi riêng
- [ ] Chia đều lần lượt cho các worker
- [ ] Chạy song song, sắp xếp lại khi commit
- [ ] Khóa chung quanh phần ghi dữ liệu

> Cùng khóa một worker. Khóa chung chỉ tránh ghi đồng thời, không bảo đảm tin nào vào trước.

## Khách hàng lớn gây partition nóng nhưng cần thứ tự theo từng đơn. Khóa nên là?
- [x] Mã đơn hàng
- [ ] Mã khách kèm số ngẫu nhiên
- [ ] Mã sản phẩm
- [ ] Mã khách kèm ngày

> Mịn hơn, vẫn đúng thứ tự cần giữ. Thêm số ngẫu nhiên cũng chia đều nhưng tách sự kiện của một đơn ra nhiều partition.

## `acks=all`, 3 bản sao, `min.insync.replicas=2`, hai máy bản sao chết. Gửi thì sao?
- [x] Bị từ chối, không đủ bản sao
- [ ] Thành công, hai bản kia chép bù sau
- [ ] Chờ mãi tới khi một máy trở lại
- [ ] Thành công nhưng chỉ đọc được bản cũ

> Đổi sẵn sàng lấy an toàn: thà báo lỗi còn hơn xác nhận thứ chỉ có một bản. Chép bù sau là cách của `acks=1`.

## Sự kiện nên đặt tên ở thì nào và vì sao?
- [x] Quá khứ, vì việc đã xảy ra
- [ ] Hiện tại, vì vừa xảy ra
- [ ] Mệnh lệnh, vì bên nhận phải làm
- [ ] Quá khứ, vì sẽ được đọc sau

> Ví dụ `OrderPaid`. Lý do nằm ở ý nghĩa: việc đã rồi, bên nhận không từ chối được.

## Việc rất nhanh, broker ở xa, prefetch đang là 1. Vấn đề?
- [x] Phí thời gian đi về cho mỗi tin
- [ ] Các consumer nhận tin không đều
- [ ] Broker phải giữ nhiều tin chưa ack
- [ ] Tin bị giao lại vì ack quá chậm

> Xong một tin mới được giao tin kế tiếp, nên phần lớn thời gian là chờ mạng. Tăng lên vài chục.

## Consumer lag bằng 0 nghĩa là?
- [x] Đã commit tới offset mới nhất
- [ ] Mọi thông điệp đã xử lý thành công
- [ ] Consumer đang nhanh hơn producer
- [ ] Không còn tin nào nằm trong topic

> Lag đo theo offset đã commit. Commit trước rồi xử lý lỗi, hoặc bỏ qua tin hỏng, thì lag vẫn bằng 0.

## Commit offset 11 khi offset 10 chưa xử lý xong, rồi sập. Hậu quả?
- [x] Thông điệp 10 bị mất
- [ ] Thông điệp 10 và 11 đều chạy lại
- [ ] Thông điệp 11 bị bỏ qua
- [ ] Kafka báo lỗi vì thiếu offset 10

> Khởi động lại đọc từ sau 11. Kafka chỉ giữ một mốc, không biết 10 còn dở.

## Exchange nhận tin mà không queue nào khớp, muốn giữ lại để xem. Dùng?
- [x] Alternate exchange
- [ ] Dead-letter exchange
- [ ] Publisher confirms
- [ ] Queue durable

> Hoặc cờ `mandatory`. Dead-letter chỉ nhận tin **đã nằm trong queue** rồi bị từ chối hay hết hạn.

## Cần gửi một lệnh cho đúng một worker làm, và một thông báo cho ba dịch vụ. Thiết kế RabbitMQ hợp?
- [x] Một queue chung cho lệnh, mỗi dịch vụ một queue cho thông báo
- [ ] Một queue duy nhất cho tất cả và phân biệt bằng nội dung tin
- [ ] Mỗi worker một queue cho lệnh, ba dịch vụ dùng chung một queue
- [ ] Hai exchange kiểu fanout, không cần queue nào ở phía nhận
> Chia việc là cùng queue; phát cho nhiều bên là mỗi bên một queue.

## Nhóm phân tích muốn chạy lại dữ liệu 3 ngày trước sau khi sửa lỗi. Công nghệ nào làm sẵn được?
- [x] Kafka, bằng cách đặt lại offset của nhóm
- [ ] RabbitMQ, bằng cách tăng prefetch của consumer
- [ ] RabbitMQ, vì thông điệp đã ack vẫn còn trong queue thường
- [ ] Bất kỳ broker nào, vì đều giữ lịch sử đã giao
> Log lưu giữ cho phép đọc lại. Queue truyền thống xóa sau khi ack.

## Consumer ghi database rồi ack. Đảo thành ack rồi ghi thì đổi mức đảm bảo thế nào?
- [x] Từ ít nhất một lần thành nhiều nhất một lần
- [ ] Từ nhiều nhất một lần thành đúng một lần
- [ ] Từ đúng một lần thành ít nhất một lần
- [ ] Không đổi vì broker tự lo phần giao lại
> Sập sau ack thì việc mất; sập trước ack (thứ tự cũ) thì làm lại.

## Hàng đợi tăng 100 tin mỗi giây suốt một giờ. Cách nào không giải quyết được gốc?
- [x] Tăng dung lượng đĩa của broker
- [ ] Thêm consumer khi việc chia được song song
- [ ] Làm mỗi việc nhanh hơn bằng cách gộp ghi theo lô
- [ ] Giảm tốc độ bên gửi khi bên nhận không theo kịp
> Đĩa to chỉ hoãn sự cố. Tốc độ xử lý phải lớn hơn tốc độ đến.

## `x-delivery-limit` đặt 5 và có dead-letter exchange. Thông điệp độc đi đâu sau khi vượt?
- [x] Sang dead-letter exchange
- [ ] Trở lại đầu queue và được thử tiếp mãi
- [ ] Bị xóa mà không để lại dấu vết nào
- [ ] Sang consumer có prefetch cao nhất để xử lý
> Giới hạn giao lại chặn vòng lặp. Không có DLX thì tin bị bỏ.

## Producer Kafka nhận lỗi hết giờ khi gửi. Kết luận đúng nhất?
- [x] Tin có thể đã được ghi hoặc chưa
- [ ] Tin chắc chắn chưa được ghi vào broker nào cả
- [ ] Tin chắc chắn đã được ghi nhưng chưa sao chép
- [ ] Topic đã bị đầy nên mọi tin sau đều bị từ chối
> Không có trả lời không cho biết kết quả, nên gửi lại phải an toàn.

## Ba consumer, việc nặng nhẹ rất khác nhau, prefetch 100. Điều dễ thấy?
- [x] Có consumer ngồi không trong khi tin chờ ở consumer khác
- [ ] Tin được chia lại liên tục cho consumer rảnh nhất
- [ ] Broker giảm prefetch tự động theo thời gian xử lý
- [ ] Cả ba xử lý chậm đi vì phải chờ lẫn nhau từng tin
> Tin đã giao thì nằm ở consumer đó. Prefetch thấp chia đều hơn với việc nặng.

## Vì sao gửi nguyên file 50 MB trong thông điệp là ý tồi?
- [x] Broker phải chép và giữ khối lớn, chậm mọi tin khác
- [ ] Giao thức của broker không chứa được dữ liệu nhị phân
- [ ] Consumer không thể ack thông điệp lớn hơn 1 MB
- [ ] Thứ tự thông điệp bị mất khi kích thước vượt ngưỡng
> Lưu file ở object storage, gửi đường dẫn và mã kiểm.
