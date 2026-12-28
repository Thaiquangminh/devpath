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

## Theo CAP, khi partition xảy ra phải chọn giữa gì?
- [x] Consistency và Availability
- [ ] Latency và chi phí hạ tầng
- [ ] Atomicity và Durability
- [ ] Bảo mật và hiệu năng
> Partition không tránh được.

## Hệ CP làm gì khi partition?
- [x] Từ chối hoặc chờ để giữ dữ liệu đúng
- [ ] Luôn trả lời, chấp nhận dữ liệu cũ
- [ ] Tắt mạng để không còn partition
- [ ] Ghi ở cả hai phía rồi bỏ qua lệch
> Ưu tiên consistency.

## PACELC nhắc thêm điều gì so với CAP?
- [x] Lúc bình thường vẫn đánh đổi latency với consistency
- [ ] Partition không bao giờ xảy ra khi mọi thứ chạy trên cloud
- [ ] Availability luôn quan trọng hơn mọi thứ
- [ ] Consistency trong CAP giống hệt trong ACID
> "Else: Latency or Consistency".

## Timeout cho một dependency nên dựa vào gì?
- [x] p99 của nó cộng biên an toàn
- [ ] Latency trung bình của chính nó
- [ ] Một con số 100 giây cho mọi nơi
- [ ] Latency nhanh nhất từng đo được
> Trung bình che mất đuôi chậm.

## Retry budget là gì?
- [x] Giới hạn tỷ lệ request được retry
- [ ] Số tiền chi cho mỗi lần gọi lại
- [ ] Thời gian lưu log của retry
- [ ] Số instance dành riêng cho retry
> Chặn retry khuếch đại sự cố.

## Retry request trùng Idempotency-Key đã xử lý xong nên trả gì?
- [x] Cùng kết quả như lần đầu
- [ ] Tạo thêm một bản ghi mới
- [ ] Lỗi 500 để client thử tiếp
- [ ] Kết quả rỗng và mã 200
> Client không phân biệt được đã retry.

## Vì sao lưu hash của request cùng Idempotency-Key?
- [x] Phát hiện key bị dùng lại cho nội dung khác
- [ ] Giúp truy vấn key nhanh hơn gấp đôi
- [ ] Thay cho ràng buộc UNIQUE của key
- [ ] Mã hóa dữ liệu khi truyền đi
> Cùng key khác body là lỗi client.

## Rủi ro lớn của distributed lock có TTL là gì?
- [x] Lock hết hạn khi chủ cũ vẫn đang chạy
- [ ] Lock không bao giờ được nhả ra được
- [ ] Redis không lưu được chuỗi giá trị
- [ ] Chỉ một instance kết nối được Redis
> GC pause hay chậm mạng làm hai bên cùng nghĩ mình giữ.

## Fencing token hoạt động thế nào?
- [x] Tài nguyên từ chối token cũ hơn đã thấy
- [ ] Client tự đoán lock còn hạn hay không
- [ ] Redis mã hóa giá trị của lock
- [ ] Lock được gia hạn vô thời hạn
> Token tăng dần mỗi lần cấp lock.

## Trước khi dùng distributed lock nên cân nhắc gì?
- [x] Cơ chế của DB như UNIQUE, FOR UPDATE
- [ ] Thêm sleep ngẫu nhiên trước khi ghi
- [ ] Biến static trong từng instance
- [ ] Tắt bớt instance còn một cái
> Đơn giản và đúng hơn.

## Compensation trong saga là gì?
- [x] Hành động nghiệp vụ đảo ngược bước đã làm
- [ ] Rollback ACID xuyên qua mọi dịch vụ
- [ ] Tiền bồi thường cho sự cố hạ tầng
- [ ] Retry vô hạn bước đang bị lỗi
> Ví dụ hoàn tiền, hủy giữ chỗ.

## Orchestration khác choreography thế nào?
- [x] Có bộ điều phối trung tâm ra lệnh từng bước
- [ ] Các dịch vụ tự phản ứng với sự kiện của nhau
- [ ] Không cần lưu trạng thái của quy trình
- [ ] Dùng một transaction chung cho mọi DB
> Choreography thì không có trung tâm.

## Clock skew là gì?
- [x] Đồng hồ các máy lệch nhau
- [ ] Đồng hồ CPU chạy quá tải
- [ ] Múi giờ lưu sai trong DB
- [ ] Thời gian timeout quá ngắn
> Vì vậy không so timestamp giữa máy để định thứ tự.

## Sắp thứ tự tin nhắn trong một hội thoại nên dựa vào gì?
- [x] Sequence do một nơi cấp
- [ ] Giờ trên điện thoại người gửi
- [ ] Thứ tự client nhận được
- [ ] Độ dài của nội dung tin
> Một nguồn cấp số thì thứ tự nhất quán.

## Vì sao "last write wins" theo giờ client nguy hiểm?
- [x] Đồng hồ sai làm bản mới bị ghi đè mất
- [ ] Client không gửi được timestamp
- [ ] Database không so sánh được thời gian
- [ ] Nó buộc phải khóa toàn bộ bảng
> Mất dữ liệu âm thầm.

## Trong luồng nhiều bước, bước không thể hoàn tác nên đặt ở đâu?
- [x] Muộn nhất có thể
- [ ] Ngay đầu tiên
- [ ] Trước khi validate
- [ ] Ngoài mọi quy trình
> Lỗi trước đó thì chưa phải bù trừ nó.

## Saga cần lưu trạng thái để làm gì?
- [x] Tiếp tục được sau khi tiến trình sập
- [ ] Bỏ được mọi bước bù trừ vì trạng thái đã thay cho rollback
- [ ] Đạt isolation Serializable
- [ ] Tránh phải idempotent
> Biết đã tới bước nào.

## "C" trong CAP gần với khái niệm nào?
- [x] Linearizability
- [ ] Ràng buộc khóa ngoại
- [ ] Nén dữ liệu
- [ ] Tính bền vững
> Khác với "C" trong ACID.

## Hai cách làm API tạo dữ liệu trở nên idempotent là gì?
- [x] Idempotency-Key hoặc khóa nghiệp vụ duy nhất
- [ ] Tăng timeout của client hoặc tăng số lần retry ở server
- [ ] Dùng GET hoặc tắt hết validation
- [ ] Cache response hoặc xóa constraint
> Cả hai dựa vào UNIQUE của DB.

## Kiểm tra-rồi-ghi trong code mà không có UNIQUE gặp lỗi gì?
- [x] Race condition tạo bản ghi trùng
- [ ] Deadlock xảy ra ở mọi lần có hai request cùng ghi vào bảng
- [ ] Index bị hỏng vĩnh viễn
- [ ] Kết nối bị đóng sớm
> Hai request cùng qua được bước kiểm tra.
