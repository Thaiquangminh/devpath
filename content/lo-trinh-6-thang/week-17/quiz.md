---
title: Test tuần 17: Distributed systems: consistency và failure
---

## Theo CAP, khi mạng bị chia cắt phải chọn giữa?
- [x] Consistency và availability
- [ ] Consistency và partition tolerance
- [ ] Availability và độ trễ thấp
- [ ] Partition tolerance và durability
> P là điều xảy ra ngoài ý muốn. P là điều kiện xảy ra chứ không phải thứ chọn bỏ; độ trễ và durability không thuộc phát biểu CAP.

## Timeout xảy ra khi gọi thanh toán, ta biết gì?
- [x] Không biết bên kia đã xử lý hay chưa
- [ ] Giao dịch đã thất bại, gọi lại được
- [ ] Giao dịch đã trừ tiền nhưng trả lời chậm
- [ ] Yêu cầu chưa tới được bên thanh toán
> Cần idempotency hoặc tra trạng thái. Không thể kết luận thất bại, thành công hay chưa tới nơi chỉ từ việc hết giờ.

## Fencing token dùng để làm gì?
- [x] Chặn chủ khóa cũ ghi sau khi khóa hết hạn
- [ ] Tự gia hạn khóa khi chủ còn đang chạy
- [ ] Ngăn hai tiến trình cùng lấy được khóa
- [ ] Nhả khóa hộ tiến trình đã chết
> Kho dữ liệu từ chối token nhỏ hơn. Token không gia hạn, không ngăn lấy khóa và không nhả khóa.

## Saga xử lý thất bại bằng cách nào?
- [x] Hành động bù trừ
- [ ] Rollback một transaction trải khắp các service
- [ ] Giữ khóa mọi bước cho tới khi cùng commit
- [ ] Thử lại bước lỗi cho tới khi thành công
> Mỗi bước có bước hoàn tác nghiệp vụ. Không có transaction hay khóa trải nhiều service; thử lại mãi không xử lý được lỗi vĩnh viễn.

## Vì sao không tin đồng hồ máy để sắp thứ tự sự kiện?
- [x] Đồng hồ các máy lệch nhau
- [ ] Độ phân giải đồng hồ quá thô để đo
- [ ] Múi giờ mỗi máy chủ cài khác nhau
- [ ] `UtcNow` chậm hơn việc lấy sequence
> Dùng version hoặc sequence. Vấn đề là lệch giữa các máy, không phải độ mịn, múi giờ hay tốc độ.

## Retry storm là gì?
- [x] Nhiều tầng cùng retry làm tải nhân lên
- [ ] Một client gửi quá nhiều request mới
- [ ] Backoff làm các lần thử giãn quá thưa
- [ ] Circuit breaker mở rồi đóng liên tục
> Đặt ngân sách retry. Storm đến từ retry nhân lên, không phải từ lượng request mới hay backoff thưa.

## Idempotency key do ai tạo thường hợp lý?
- [x] Client, một key cho mỗi thao tác
- [ ] Server, sinh mới cho mỗi request nhận
- [ ] Gateway, theo mã băm nội dung body
- [ ] Database, lấy từ sequence khi chèn
> Retry phải giữ nguyên key. Server hay database sinh key thì lần gửi lại có key khác; băm body gộp nhầm hai thao tác giống nhau.

## Exactly-once thực tế thường đạt bằng?
- [x] At-least-once cộng xử lý idempotent
- [ ] Giao thức TCP bảo đảm đúng thứ tự
- [ ] Broker bật chế độ giao đúng một lần
- [ ] Ack trước khi xử lý để khỏi giao lại
> Hiệu ứng chỉ xảy ra một lần. TCP và broker không bao được tác dụng ở ứng dụng; ack trước thì có thể mất tin.

## Theo CAP, khi partition xảy ra phải chọn giữa gì?
- [x] Consistency và Availability
- [ ] Consistency và Partition tolerance
- [ ] Latency và Consistency
- [ ] Availability và Durability
> Partition không tránh được. Khi partition đã xảy ra thì không thể bỏ nó; các cặp kia không phải CAP.

## Hệ CP làm gì khi partition?
- [x] Từ chối hoặc chờ để giữ dữ liệu đúng
- [ ] Vẫn nhận ghi ở mọi phía rồi gộp sau
- [ ] Trả dữ liệu cũ kèm cảnh báo cho client
- [ ] Chuyển sang nhân bản bất đồng bộ
> Ưu tiên consistency. Nhận ghi mọi phía hay trả dữ liệu cũ là hành vi AP.

## PACELC nhắc thêm điều gì so với CAP?
- [x] Lúc bình thường vẫn đánh đổi latency với consistency
- [ ] Phải bỏ partition tolerance để nhanh
- [ ] Lúc mạng bị chia cắt vẫn giữ được cả consistency và availability
- [ ] Độ trễ chỉ đáng bàn khi có chia cắt
> "Else: Latency or Consistency". PACELC giữ CAP cho lúc chia cắt và thêm đánh đổi lúc bình thường.

## Timeout cho một dependency nên dựa vào gì?
- [x] p99 của nó cộng biên an toàn
- [ ] Gấp đôi độ trễ trung bình đo được
- [ ] Giá trị mặc định của thư viện HTTP
- [ ] Thời gian lâu nhất từng ghi nhận được
> Trung bình che mất đuôi chậm. Trung bình bỏ qua đuôi, mặc định thư viện quá dài, còn giá trị lớn nhất kéo timeout theo ngoại lệ.

## Retry budget là gì?
- [x] Giới hạn tỷ lệ request được retry
- [ ] Số lần thử tối đa cho mỗi request
- [ ] Tổng thời gian chờ cộng của các lần thử
- [ ] Số tiền dành cho hạ tầng lúc retry
> Chặn retry khuếch đại sự cố. Số lần mỗi request và tổng thời gian chờ là giới hạn khác, không chặn được tổng tải thêm của cả hệ.

## Retry request trùng Idempotency-Key đã xử lý xong nên trả gì?
- [x] Cùng kết quả như lần đầu
- [ ] 409 vì key đã được sử dụng rồi
- [ ] 201 và tạo thêm một bản ghi mới
- [ ] 202 báo yêu cầu đang được xử lý
> Client không phân biệt được đã retry. 409, tạo mới hay 202 đều khiến client không nhận được kết quả của thao tác đã xong.

## Vì sao lưu hash của request cùng Idempotency-Key?
- [x] Phát hiện key bị dùng lại cho nội dung khác
- [ ] Để giấu nội dung request trong database
- [ ] Để làm khóa chính thay cho key
- [ ] Để server dựng lại response cũ
> Cùng key khác body là lỗi client. Hash không dùng để giấu, làm khóa chính hay dựng lại response.

## Rủi ro lớn của distributed lock có TTL là gì?
- [x] Lock hết hạn khi chủ cũ vẫn đang chạy
- [ ] Lock không bao giờ được nhả khi chủ chết
- [ ] Hai bên cùng `SET NX` thành công một lúc
- [ ] Redis chậm làm lấy khóa thất bại
> GC pause hay chậm mạng làm hai bên cùng nghĩ mình giữ. TTL chính là để nhả khi chủ chết, và `SET NX` không cho hai bên cùng thắng trên một node.

## Fencing token hoạt động thế nào?
- [x] Tài nguyên từ chối token cũ hơn đã thấy
- [ ] Client tự so token trước khi ghi
- [ ] Dịch vụ khóa từ chối gia hạn token cũ
- [ ] Token hết hạn thì ghi bị database hủy
> Token tăng dần mỗi lần cấp lock. Client tự so không đáng tin, và database không biết hạn của token nếu không được viết để kiểm.

## Trước khi dùng distributed lock nên cân nhắc gì?
- [x] Cơ chế của DB như UNIQUE, FOR UPDATE
- [ ] Redlock trên nhiều node Redis
- [ ] `lock` của C# trong tiến trình
- [ ] Sticky session ở load balancer
> Đơn giản và đúng hơn. Redlock phức tạp hơn, `lock` chỉ trong một tiến trình, sticky session không phải khóa.

## Compensation trong saga là gì?
- [x] Hành động nghiệp vụ đảo ngược bước đã làm
- [ ] Khôi phục database về bản chụp trước saga
- [ ] `ROLLBACK` transaction đã commit ở bước đó
- [ ] Đánh dấu bước lỗi để người sau bỏ qua
> Ví dụ hoàn tiền, hủy giữ chỗ. Transaction đã commit không rollback được, khôi phục cả database làm mất việc khác, bỏ qua không đảo ngược gì.

## Orchestration khác choreography thế nào?
- [x] Có bộ điều phối trung tâm ra lệnh từng bước
- [ ] Mỗi service tự nghe sự kiện rồi làm tiếp
- [ ] Dùng một transaction bao cả các bước
- [ ] Bắt buộc dùng message broker ở giữa
> Choreography thì không có trung tâm. Tự nghe sự kiện là choreography; không kiểu nào dùng một transaction chung hay bắt buộc điều kiện broker để định nghĩa.

## Clock skew là gì?
- [x] Đồng hồ các máy lệch nhau
- [ ] Độ trễ mạng giữa các máy chủ
- [ ] Thời gian đồng bộ NTP mất để chạy
- [ ] Chênh lệch múi giờ giữa các region
> Vì vậy không so timestamp giữa máy để định thứ tự. Độ trễ, thời gian đồng bộ và múi giờ không phải độ lệch đồng hồ.

## Sắp thứ tự tin nhắn trong một hội thoại nên dựa vào gì?
- [x] Sequence do một nơi cấp
- [ ] Giờ gửi trên máy của người gửi
- [ ] `created_at` của từng instance server
- [ ] UUID v4 sinh ở mỗi client
> Một nguồn cấp số thì thứ tự nhất quán. Giờ máy gửi, `created_at` từng instance hay UUID v4 không cho thứ tự nhất quán.

## Vì sao "last write wins" theo giờ client nguy hiểm?
- [x] Đồng hồ sai làm bản mới bị ghi đè mất
- [ ] Client gửi giờ theo múi giờ khác nhau
- [ ] Hai bản ghi trùng giờ làm database lỗi
- [ ] Lần ghi trước luôn thắng lần ghi sau
> Mất dữ liệu âm thầm. Múi giờ quy đổi được; trùng giờ không gây lỗi; nguy hiểm là bản thắng bị chọn sai.

## Trong luồng nhiều bước, bước không thể hoàn tác nên đặt ở đâu?
- [x] Muộn nhất có thể
- [ ] Đầu tiên, để lỗi lộ ra thật sớm
- [ ] Ở giữa, sau các bước kiểm tra
- [ ] Song song với các bước còn lại
> Lỗi trước đó thì chưa phải bù trừ nó. Đặt sớm hay song song thì lỗi phía sau để lại việc không gỡ được.

## Saga cần lưu trạng thái để làm gì?
- [x] Tiếp tục được sau khi tiến trình sập
- [ ] Rollback được mọi service cùng lúc
- [ ] Giữ khóa các bản ghi đang xử lý
- [ ] Cho client đọc lịch sử thao tác
> Biết đã tới bước nào. Lưu trạng thái không rollback hộ hay giữ khóa.

## "C" trong CAP gần với khái niệm nào?
- [x] Linearizability
- [ ] Ràng buộc toàn vẹn của ACID
- [ ] Eventual consistency
- [ ] Read Committed
> Khác với "C" trong ACID. C của ACID là ràng buộc dữ liệu; hai mức kia yếu hơn nhiều.

## Hai cách làm API tạo dữ liệu trở nên idempotent là gì?
- [x] Idempotency-Key hoặc khóa nghiệp vụ duy nhất
- [ ] Đổi mọi `POST` thành `PUT`
- [ ] Retry có backoff và jitter
- [ ] Dùng transaction `Serializable` cho mọi lệnh ghi
> Cả hai dựa vào UNIQUE của DB. Đổi động từ, retry hay `Serializable` không tự nhận ra yêu cầu lặp.

## Kiểm tra-rồi-ghi trong code mà không có UNIQUE gặp lỗi gì?
- [x] Race condition tạo bản ghi trùng
- [ ] Deadlock giữa hai lệnh chèn
- [ ] Dirty read dữ liệu chưa commit
- [ ] Lỗi unique làm request trả 500
> Hai request cùng qua được bước kiểm tra. Không có UNIQUE thì không có lỗi unique nào; cả hai lệnh chèn đều thành công.

## Kho hàng chọn AP khi chia cắt: hai vùng cùng bán món cuối. Cái giá phải xử lý?
- [x] Đền bù hoặc hủy một đơn sau khi nối lại
- [ ] Database tự gộp tồn kho về đúng số
- [ ] Vùng nhỏ hơn mất toàn bộ đơn đã nhận
- [ ] Cả hai vùng từ chối đơn lúc nối lại
> AP chấp nhận lệch rồi sửa sau. Database không tự biết cách gộp tồn kho âm, và các đơn đã nhận không tự biến mất.

## Client timeout khi gọi tạo đơn rồi gửi lại với key **mới**. Kết quả có thể?
- [x] Hai đơn hàng giống nhau
- [ ] Server nhận ra trùng nhờ nội dung giống
- [ ] Lần sau nhận lại kết quả của lần đầu
- [ ] Lần sau bị 409 vì đơn đã tồn tại
> Key phải giữ nguyên giữa các lần thử. Với key mới, server không có cách nhận ra; nội dung giống có thể là hai đơn thật.

## Khóa phân tán được dùng chỉ để đỡ làm việc thừa. Hết hạn sớm thì?
- [x] Làm hai lần, phiền nhưng không sai dữ liệu
- [ ] Dữ liệu hỏng vì hai bên cùng ghi
- [ ] Tiến trình thứ hai bị chặn lại và chờ mãi mãi
- [ ] Redis hoàn tác phần việc làm sớm
> Khóa cho hiệu năng khác khóa cho tính đúng. Vì việc chỉ để đỡ thừa nên làm trùng không làm sai dữ liệu.

## Retry ở client, gateway và service, mỗi tầng 3 lần thử. Sửa gốc?
- [x] Chỉ thử lại ở một tầng
- [ ] Giảm mỗi tầng còn hai lần thử
- [ ] Thêm jitter vào cả ba tầng
- [ ] Tăng timeout của tầng ngoài cùng
> Nhân tầng là nguồn khuếch đại. Bớt số lần hay thêm jitter vẫn để các tầng nhân với nhau.

## Bước "cấp mã thẻ" không hoàn tác được. Saga nên?
- [x] Đặt nó làm bước cuối cùng
- [ ] Đặt đầu tiên để giữ chỗ mã thẻ
- [ ] Viết hành động bù xóa mã đã cấp
- [ ] Chạy song song với bước thu tiền
> Sau điểm đó chỉ còn đi tới. Đặt trước thì lỗi phía sau để mã đã cấp; đã không hoàn tác được thì không có hành động bù.

## Hai máy lệch giờ 2 giây, chọn bản thắng theo giờ cập nhật. Hậu quả?
- [x] Bản ghi sau có thể thua bản ghi trước
- [ ] Database phát hiện và từ chối bản cũ
- [ ] Bản ghi sau luôn thắng vì tới sau
- [ ] Chỉ sai khi hai lần ghi cùng mili giây
> Last-write-wins phụ thuộc đồng hồ. Database không biết đồng hồ nào đúng, và lệch 2 giây ảnh hưởng mọi lần ghi cách nhau dưới mức đó.

## Consumer lưu "đã xử lý tin X" sau khi làm việc, ở transaction khác. Kẽ hở?
- [x] Chết giữa hai bước thì làm lại lần nữa
- [ ] Broker xóa tin trước khi xử lý xong
- [ ] Đánh dấu trùng làm tin mới bị bỏ
- [ ] Tin không bao giờ được giao lại
> Đánh dấu và hiệu ứng phải cùng transaction. Broker không tự xóa trước, và tin chưa ack sẽ còn được giao lại.

## Muốn biết một thiết kế chịu lỗi ra sao, cách hỏi hữu ích ở mỗi mũi tên?
- [x] Nếu lời gọi này chậm, lỗi hay lặp thì sao
- [ ] Mũi tên này dùng giao thức nào cho nhanh
- [ ] Đội nào sở hữu service ở đầu bên kia
- [ ] Lời gọi này chiếm bao nhiêu CPU
> Đi từng tương tác với ba kiểu hỏng. Giao thức, đội sở hữu hay CPU không cho biết hệ thống làm gì khi lời gọi hỏng.

## Với `N = 3`, `W = 2`, `R = 2`, vì sao đọc gặp được bản ghi mới?
- [x] Tập đọc và tập ghi giao nhau
- [ ] Mọi bản sao đều được ghi
- [ ] Đọc luôn hỏi bản sao chính
- [ ] Lệnh ghi khóa toàn bộ các bản sao
> `R + W > N`.

## Request ghi bị timeout. Điều gì đúng?
- [x] Có thể đã thành công
- [ ] Chắc chắn đã thành công
- [ ] Server chưa nhận được gì
- [ ] Chắc chắn đã thất bại
> Vì thế cần thử lại an toàn hoặc hỏi trạng thái.

## Jitter giải quyết điều gì?
- [ ] Request bị xử lý hai lần ở server
- [ ] Một client thử lại quá nhiều lần
- [ ] Đồng hồ client lệch với server
- [x] Nhiều client thử lại cùng một lúc
> Ngẫu nhiên hóa thời điểm làm tải dàn ra.

## Idempotency key mới cho mỗi lần thử lại thì sao?
- [ ] Server tự gộp các request
- [ ] Request được ưu tiên hơn
- [ ] Giúp tránh xung đột dữ liệu
- [x] Mất tác dụng chống trùng
> Server coi đó là những ý định khác nhau.

## Khóa có TTL không tự bảo đảm điều gì?
- [ ] Khóa được nhả khi tiến trình chết
- [x] Chỉ một bên ghi tại mọi thời điểm
- [ ] Khóa tự biến mất sau một thời gian
- [ ] Chỉ một bên lấy được lúc khóa còn
> Tiến trình bị treo quá hạn vẫn có thể ghi; cần fencing.

## Hành động bù nên có tính chất gì?
- [ ] Chạy đúng một lần duy nhất
- [ ] Xóa mọi dấu vết của bước gốc
- [ ] Không bao giờ ghi database
- [x] Idempotent và thử lại được
> Nó cũng có thể lỗi giữa chừng.

## Đo khoảng thời gian trôi qua nên dựa vào?
- [ ] Giờ do client gửi
- [ ] Giờ hệ thống hiện tại
- [ ] Giờ của database
- [x] Đồng hồ đơn điệu
> Nó không bị chỉnh lùi.

## Phụ thuộc đồng bộ nối tiếp ảnh hưởng độ sẵn sàng thế nào?
- [ ] Cộng lại nên tăng lên
- [ ] Lấy theo cái cao nhất
- [ ] Không ảnh hưởng gì tới cả luồng
- [x] Nhân vào nhau nên giảm đi
> Hai cái 99% nối tiếp còn khoảng 98%.
