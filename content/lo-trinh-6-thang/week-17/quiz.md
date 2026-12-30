---
title: Test tuần 17: Distributed systems: consistency và failure
---

## Theo CAP, khi mạng bị chia cắt phải chọn giữa?
- [x] Consistency và availability
- [ ] Consistency và partition tolerance
- [ ] Availability và độ trễ thấp
- [ ] Partition tolerance và durability
> P là điều xảy ra ngoài ý muốn.

## Timeout xảy ra khi gọi thanh toán, ta biết gì?
- [x] Không biết bên kia đã xử lý hay chưa
- [ ] Giao dịch đã thất bại, gọi lại được
- [ ] Giao dịch đã trừ tiền nhưng trả lời chậm
- [ ] Yêu cầu chưa tới được bên thanh toán
> Cần idempotency hoặc tra trạng thái.

## Fencing token dùng để làm gì?
- [x] Chặn chủ khóa cũ ghi sau khi khóa hết hạn
- [ ] Tự gia hạn khóa khi chủ còn đang chạy
- [ ] Ngăn hai tiến trình cùng lấy được khóa
- [ ] Nhả khóa hộ tiến trình đã chết
> Kho dữ liệu từ chối token nhỏ hơn.

## Saga xử lý thất bại bằng cách nào?
- [x] Hành động bù trừ
- [ ] Rollback một transaction trải khắp các service
- [ ] Giữ khóa mọi bước cho tới khi cùng commit
- [ ] Thử lại bước lỗi cho tới khi thành công
> Mỗi bước có bước hoàn tác nghiệp vụ.

## Vì sao không tin đồng hồ máy để sắp thứ tự sự kiện?
- [x] Đồng hồ các máy lệch nhau
- [ ] Độ phân giải đồng hồ quá thô để đo
- [ ] Múi giờ mỗi máy chủ cài khác nhau
- [ ] `UtcNow` chậm hơn việc lấy sequence
> Dùng version hoặc sequence.

## Retry storm là gì?
- [x] Nhiều tầng cùng retry làm tải nhân lên
- [ ] Một client gửi quá nhiều request mới
- [ ] Backoff làm các lần thử giãn quá thưa
- [ ] Circuit breaker mở rồi đóng liên tục
> Đặt ngân sách retry.

## Idempotency key do ai tạo thường hợp lý?
- [x] Client, một key cho mỗi thao tác
- [ ] Server, sinh mới cho mỗi request nhận
- [ ] Gateway, theo mã băm nội dung body
- [ ] Database, lấy từ sequence khi chèn
> Retry phải giữ nguyên key.

## Exactly-once thực tế thường đạt bằng?
- [x] At-least-once cộng xử lý idempotent
- [ ] Giao thức TCP bảo đảm đúng thứ tự
- [ ] Broker bật chế độ giao đúng một lần
- [ ] Ack trước khi xử lý để khỏi giao lại
> Hiệu ứng chỉ xảy ra một lần.

## Theo CAP, khi partition xảy ra phải chọn giữa gì?
- [x] Consistency và Availability
- [ ] Consistency và Partition tolerance
- [ ] Latency và Consistency
- [ ] Availability và Durability
> Partition không tránh được.

## Hệ CP làm gì khi partition?
- [x] Từ chối hoặc chờ để giữ dữ liệu đúng
- [ ] Vẫn nhận ghi ở mọi phía rồi gộp sau
- [ ] Trả dữ liệu cũ kèm cảnh báo cho client
- [ ] Chuyển sang nhân bản bất đồng bộ
> Ưu tiên consistency.

## PACELC nhắc thêm điều gì so với CAP?
- [x] Lúc bình thường vẫn đánh đổi latency với consistency
- [ ] Phải bỏ partition tolerance để nhanh
- [ ] Lúc mạng bị chia cắt vẫn giữ được cả consistency và availability
- [ ] Độ trễ chỉ đáng bàn khi có chia cắt
> "Else: Latency or Consistency".

## Timeout cho một dependency nên dựa vào gì?
- [x] p99 của nó cộng biên an toàn
- [ ] Gấp đôi độ trễ trung bình đo được
- [ ] Giá trị mặc định của thư viện HTTP
- [ ] Thời gian lâu nhất từng ghi nhận được
> Trung bình che mất đuôi chậm.

## Retry budget là gì?
- [x] Giới hạn tỷ lệ request được retry
- [ ] Số lần thử tối đa cho mỗi request
- [ ] Tổng thời gian chờ cộng của các lần thử
- [ ] Số tiền dành cho hạ tầng lúc retry
> Chặn retry khuếch đại sự cố.

## Retry request trùng Idempotency-Key đã xử lý xong nên trả gì?
- [x] Cùng kết quả như lần đầu
- [ ] 409 vì key đã được sử dụng rồi
- [ ] 201 và tạo thêm một bản ghi mới
- [ ] 202 báo yêu cầu đang được xử lý
> Client không phân biệt được đã retry.

## Vì sao lưu hash của request cùng Idempotency-Key?
- [x] Phát hiện key bị dùng lại cho nội dung khác
- [ ] Để giấu nội dung request trong database
- [ ] Để làm khóa chính thay cho key
- [ ] Để server dựng lại response cũ
> Cùng key khác body là lỗi client.

## Rủi ro lớn của distributed lock có TTL là gì?
- [x] Lock hết hạn khi chủ cũ vẫn đang chạy
- [ ] Lock không bao giờ được nhả khi chủ chết
- [ ] Hai bên cùng `SET NX` thành công một lúc
- [ ] Redis chậm làm lấy khóa thất bại
> GC pause hay chậm mạng làm hai bên cùng nghĩ mình giữ.

## Fencing token hoạt động thế nào?
- [x] Tài nguyên từ chối token cũ hơn đã thấy
- [ ] Client tự so token trước khi ghi
- [ ] Dịch vụ khóa từ chối gia hạn token cũ
- [ ] Token hết hạn thì ghi bị database hủy
> Token tăng dần mỗi lần cấp lock.

## Trước khi dùng distributed lock nên cân nhắc gì?
- [x] Cơ chế của DB như UNIQUE, FOR UPDATE
- [ ] Redlock trên nhiều node Redis
- [ ] `lock` của C# trong tiến trình
- [ ] Sticky session ở load balancer
> Đơn giản và đúng hơn.

## Compensation trong saga là gì?
- [x] Hành động nghiệp vụ đảo ngược bước đã làm
- [ ] Khôi phục database về bản chụp trước saga
- [ ] `ROLLBACK` transaction đã commit ở bước đó
- [ ] Đánh dấu bước lỗi để người sau bỏ qua
> Ví dụ hoàn tiền, hủy giữ chỗ.

## Orchestration khác choreography thế nào?
- [x] Có bộ điều phối trung tâm ra lệnh từng bước
- [ ] Mỗi service tự nghe sự kiện rồi làm tiếp
- [ ] Dùng một transaction bao cả các bước
- [ ] Bắt buộc dùng message broker ở giữa
> Choreography thì không có trung tâm.

## Clock skew là gì?
- [x] Đồng hồ các máy lệch nhau
- [ ] Độ trễ mạng giữa các máy chủ
- [ ] Thời gian đồng bộ NTP mất để chạy
- [ ] Chênh lệch múi giờ giữa các region
> Vì vậy không so timestamp giữa máy để định thứ tự.

## Sắp thứ tự tin nhắn trong một hội thoại nên dựa vào gì?
- [x] Sequence do một nơi cấp
- [ ] Giờ gửi trên máy của người gửi
- [ ] `created_at` của từng instance server
- [ ] UUID v4 sinh ở mỗi client
> Một nguồn cấp số thì thứ tự nhất quán.

## Vì sao "last write wins" theo giờ client nguy hiểm?
- [x] Đồng hồ sai làm bản mới bị ghi đè mất
- [ ] Client gửi giờ theo múi giờ khác nhau
- [ ] Hai bản ghi trùng giờ làm database lỗi
- [ ] Lần ghi trước luôn thắng lần ghi sau
> Mất dữ liệu âm thầm.

## Trong luồng nhiều bước, bước không thể hoàn tác nên đặt ở đâu?
- [x] Muộn nhất có thể
- [ ] Đầu tiên, để lỗi lộ ra thật sớm
- [ ] Ở giữa, sau các bước kiểm tra
- [ ] Song song với các bước còn lại
> Lỗi trước đó thì chưa phải bù trừ nó.

## Saga cần lưu trạng thái để làm gì?
- [x] Tiếp tục được sau khi tiến trình sập
- [ ] Rollback được mọi service cùng lúc
- [ ] Giữ khóa các bản ghi đang xử lý
- [ ] Cho client đọc lịch sử thao tác
> Biết đã tới bước nào.

## "C" trong CAP gần với khái niệm nào?
- [x] Linearizability
- [ ] Ràng buộc toàn vẹn của ACID
- [ ] Eventual consistency
- [ ] Read Committed
> Khác với "C" trong ACID.

## Hai cách làm API tạo dữ liệu trở nên idempotent là gì?
- [x] Idempotency-Key hoặc khóa nghiệp vụ duy nhất
- [ ] Đổi mọi `POST` thành `PUT`
- [ ] Retry có backoff và jitter
- [ ] Dùng transaction `Serializable` cho mọi lệnh ghi
> Cả hai dựa vào UNIQUE của DB.

## Kiểm tra-rồi-ghi trong code mà không có UNIQUE gặp lỗi gì?
- [x] Race condition tạo bản ghi trùng
- [ ] Deadlock giữa hai lệnh chèn
- [ ] Dirty read dữ liệu chưa commit
- [ ] Lỗi unique làm request trả 500
> Hai request cùng qua được bước kiểm tra.

## Kho hàng chọn AP khi chia cắt: hai vùng cùng bán món cuối. Cái giá phải xử lý?
- [x] Đền bù hoặc hủy một đơn sau khi nối lại
- [ ] Database tự gộp tồn kho về đúng số
- [ ] Vùng nhỏ hơn mất toàn bộ đơn đã nhận
- [ ] Cả hai vùng từ chối đơn lúc nối lại
> AP chấp nhận lệch rồi sửa sau.

## Client timeout khi gọi tạo đơn rồi gửi lại với key **mới**. Kết quả có thể?
- [x] Hai đơn hàng giống nhau
- [ ] Server nhận ra trùng nhờ nội dung giống
- [ ] Lần sau nhận lại kết quả của lần đầu
- [ ] Lần sau bị 409 vì đơn đã tồn tại
> Key phải giữ nguyên giữa các lần thử.

## Khóa phân tán được dùng chỉ để đỡ làm việc thừa. Hết hạn sớm thì?
- [x] Làm hai lần, phiền nhưng không sai dữ liệu
- [ ] Dữ liệu hỏng vì hai bên cùng ghi
- [ ] Tiến trình thứ hai bị chặn lại và chờ mãi mãi
- [ ] Redis hoàn tác phần việc làm sớm
> Khóa cho hiệu năng khác khóa cho tính đúng.

## Retry ở client, gateway và service, mỗi tầng 3 lần thử. Sửa gốc?
- [x] Chỉ thử lại ở một tầng
- [ ] Giảm mỗi tầng còn hai lần thử
- [ ] Thêm jitter vào cả ba tầng
- [ ] Tăng timeout của tầng ngoài cùng
> Nhân tầng là nguồn khuếch đại.

## Bước "cấp mã thẻ" không hoàn tác được. Saga nên?
- [x] Đặt nó làm bước cuối cùng
- [ ] Đặt đầu tiên để giữ chỗ mã thẻ
- [ ] Viết hành động bù xóa mã đã cấp
- [ ] Chạy song song với bước thu tiền
> Sau điểm đó chỉ còn đi tới.

## Hai máy lệch giờ 2 giây, chọn bản thắng theo giờ cập nhật. Hậu quả?
- [x] Bản ghi sau có thể thua bản ghi trước
- [ ] Database phát hiện và từ chối bản cũ
- [ ] Bản ghi sau luôn thắng vì tới sau
- [ ] Chỉ sai khi hai lần ghi cùng mili giây
> Last-write-wins phụ thuộc đồng hồ.

## Consumer lưu "đã xử lý tin X" sau khi làm việc, ở transaction khác. Kẽ hở?
- [x] Chết giữa hai bước thì làm lại lần nữa
- [ ] Broker xóa tin trước khi xử lý xong
- [ ] Đánh dấu trùng làm tin mới bị bỏ
- [ ] Tin không bao giờ được giao lại
> Đánh dấu và hiệu ứng phải cùng transaction.

## Muốn biết một thiết kế chịu lỗi ra sao, cách hỏi hữu ích ở mỗi mũi tên?
- [x] Nếu lời gọi này chậm, lỗi hay lặp thì sao
- [ ] Mũi tên này dùng giao thức nào cho nhanh
- [ ] Đội nào sở hữu service ở đầu bên kia
- [ ] Lời gọi này chiếm bao nhiêu CPU
> Đi từng tương tác với ba kiểu hỏng.
