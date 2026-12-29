---
title: Test tuần 2: Tin cậy: không mất, không trùng, không kẹt
---

## Cách ghi nhận thông điệp đã xử lý nào an toàn?
- [x] Ghi mã thông điệp cùng transaction với thay đổi dữ liệu
- [ ] Ghi mã thông điệp ở transaction riêng ngay trước khi xử lý
- [ ] Ghi mã thông điệp ở transaction riêng ngay sau khi xử lý
- [ ] Ghi mã thông điệp vào Redis kèm thời hạn, rồi mới xử lý
> Tách ra thì sập ở giữa sẽ gây mất (ghi trước) hoặc trùng (ghi sau). Redis cũng là một hệ thống riêng nên vướng đúng chuyện này.

## Mã thông điệp dùng chống trùng nên do ai sinh?
- [x] Bên gửi, giữ nguyên khi gửi lại
- [ ] Bên gửi, tạo mới mỗi lần gửi
- [ ] Broker, gán lúc nhận tin
- [ ] Consumer, băm từ nội dung
> Mã phải sinh một lần cho một việc. Băm nội dung thì hai việc khác nhau mà nội dung giống nhau sẽ bị coi là trùng.

## Outbox cho mức đảm bảo nào?
- [x] At-least-once, nên bên nhận phải idempotent
- [ ] Exactly-once, nhờ chung transaction với dữ liệu
- [ ] At-most-once, nên có thể mất khi broker ngừng
- [ ] Exactly-once, nếu chỉ chạy một bộ gửi
> Sập sau khi gửi mà chưa đánh dấu thì sẽ gửi lại, dù chỉ có một bộ gửi. Transaction chung chỉ bảo đảm sự kiện **được ghi**.

## Vì sao bộ gửi outbox không nên chỉ nhớ id lớn nhất đã đọc?
- [x] Id nhỏ hơn có thể commit muộn hơn và bị bỏ sót
- [ ] Id bị nhảy cách khi có transaction rollback
- [ ] Hai transaction có thể được cấp cùng một id
- [ ] Id quay về đầu khi database khởi động lại
> Số thứ tự cấp lúc chèn, không phải lúc commit. Id nhảy cách là có thật nhưng vô hại, chỉ là một số không tồn tại.

## Gọi thu tiền bị hết giờ thì nên làm gì?
- [x] Hỏi trạng thái hoặc gửi lại với cùng idempotency key
- [ ] Gửi lại ngay với một idempotency key mới
- [ ] Ghi thất bại, cho khách bấm thanh toán lại
- [ ] Hủy đơn và gửi lệnh hoàn tiền cho chắc
> Hết giờ nghĩa là chưa biết kết quả. Key mới hay để khách bấm lại đều có thể trừ tiền hai lần; hoàn tiền thì có thể hoàn khoản chưa thu.

## Trong saga nên đặt bước khó hoàn tác ở đâu?
- [x] Sau các bước dễ bù trừ
- [ ] Đầu tiên, để biết lỗi sớm
- [ ] Cuối cùng, sau mọi bước khác
- [ ] Chạy song song với bước đầu
> Càng muộn thì càng ít khi phải bù trừ nó. Nhưng không nhất thiết cuối cùng: sau nó vẫn có thể là các bước chắc chắn thử lại được.

## Vì sao backoff cần jitter?
- [x] Để các client không cùng thử lại vào một thời điểm
- [ ] Để lần thử sau luôn chờ lâu hơn lần trước
- [ ] Để tổng số lần thử lại giảm xuống
- [ ] Để lần thử lại đi tới máy chủ khác
> Chờ giống nhau thì tạo ra từng đợt tải dồn. Chờ lâu dần là phần việc của backoff; jitter không giảm số lần thử.

## Dịch vụ gợi ý sản phẩm hỏng thì trang sản phẩm nên thế nào?
- [x] Ẩn phần gợi ý và vẫn hiển thị trang
- [ ] Trả 503 kèm `Retry-After` cho cả trang
- [ ] Hiện khung đang tải và thử lại liên tục
- [ ] Chờ hết timeout rồi báo lỗi ở phần đó
> Đó là phụ thuộc mềm: thiếu nó người dùng vẫn mua được hàng, nên không bắt họ chờ hay nhìn lỗi.

## `UPDATE orders SET status='paid' WHERE id=$1 AND status='pending'` nhận tin hai lần?
- [x] Lần hai không đổi dòng nào
- [ ] Lần hai ghi lại `paid`, vô hại
- [ ] Lần hai báo lỗi vi phạm ràng buộc
- [ ] Lần hai chờ khóa rồi báo deadlock

> Lúc đó `status` đã là `paid` nên điều kiện không khớp. Không lỗi gì, chỉ trả về 0 dòng, và mã nguồn dựa vào số đó để biết là trùng.

## Hai consumer khác mục đích dùng chung inbox khóa chỉ có mã tin. Lỗi?
- [x] Consumer sau tưởng mình đã xử lý
- [ ] Hai consumer khóa nhau khi cùng ghi
- [ ] Consumer trước bị giao lại tin
- [ ] Inbox lớn gấp đôi mức cần

> Mã tin đã có trong bảng nên consumer sau bỏ qua việc của mình. Khóa phải gồm tên consumer.

## Outbox bỏ được loại lỗi nào?
- [x] Dữ liệu đã lưu mà sự kiện bị mất
- [ ] Sự kiện được gửi hai lần
- [ ] Sự kiện tới sai thứ tự
- [ ] Broker mất tin đã nhận

> Ghi kép không nguyên tử. Gửi trùng thì outbox vẫn có, thứ tự thì tùy số bộ gửi.

## Dòng 101 commit trước dòng 100, bộ gửi nhớ "đã tới 101". Hậu quả?
- [x] Dòng 100 bị bỏ sót
- [ ] Dòng 100 được gửi muộn hơn 101
- [ ] Dòng 101 bị gửi lại lần nữa
- [ ] Bộ gửi dừng chờ dòng 100

> Lúc 100 hiện ra thì bộ gửi chỉ còn tìm id lớn hơn 101. Đánh dấu từng dòng.

## `NOTIFY` bị mất khi bộ gửi đang khởi động lại. Vì sao sự kiện vẫn đi?
- [x] Vẫn còn vòng hỏi định kỳ
- [ ] Postgres giữ `NOTIFY` tới khi có người nghe
- [ ] Trigger gửi lại khi chưa có xác nhận
- [ ] Outbox tự hết hạn rồi báo lần nữa

> Thông báo chỉ để đánh thức sớm; ai không nghe lúc đó là mất, Postgres không giữ lại.

## Cổng thanh toán hết giờ, gửi lại cùng idempotency key. Kết quả mong đợi?
- [x] Không bị trừ tiền lần hai
- [ ] Trừ tiền rồi tự hoàn lại
- [ ] Báo lỗi vì key đã dùng
- [ ] Trừ tiền nếu đã quá hạn chờ

> Cổng nhận ra là lệnh cũ và trả lại kết quả của lần đầu, nhờ vậy cũng biết được lần đầu thành hay bại.

## Người khác thấy đơn "đang chờ" khi saga chạy. Đây là vì?
- [x] Saga không có tính cô lập
- [ ] Saga không có tính bền vững
- [ ] Saga thiếu bước bù trừ
- [ ] Saga đang dùng choreography

> Mỗi bước commit ngay nên trạng thái trung gian lộ ra. Chuyện này có ở cả hai kiểu saga, và có bù trừ hay không cũng vậy.

## Hành động nào không bù trừ được, chỉ có thể làm thêm việc khắc phục?
- [x] Email đã gửi đi
- [ ] Tiền đã thu
- [ ] Hàng đã giữ
- [ ] Mã giảm giá đã dùng

> Người nhận đã đọc thì chỉ gửi thêm thư đính chính. Tiền thì hoàn, hàng thì nhả, mã giảm giá thì mở lại được.

## Mọi client thử lại đúng sau 1, 2, 4 giây. Vấn đề?
- [x] Cùng dội vào một lúc từng đợt
- [ ] Khoảng chờ tăng quá nhanh
- [ ] Tổng thời gian chờ vượt timeout
- [ ] Tải nhân ba ở mỗi lần thử

> Thiếu jitter: mọi client lỗi cùng lúc thì cũng quay lại cùng lúc, dù đã chờ lâu dần.

## Ba tầng, mỗi tầng tổng cộng 3 lần thử. Tầng cuối có thể nhận tối đa?
- [x] 27 lời gọi
- [ ] 9 lời gọi
- [ ] 12 lời gọi
- [ ] 81 lời gọi

> Nhân qua từng tầng: 3 × 3 × 3. 9 là khi cộng thay vì nhân.

## Bulkhead giống điều gì?
- [x] Khoang tàu kín, ngập một khoang thôi
- [ ] Cầu dao tự ngắt khi quá tải
- [ ] Van xả bớt khi áp suất cao
- [ ] Phao cứu sinh dự phòng trên tàu

> Tài nguyên tách riêng cho từng phần. Cầu dao là circuit breaker, van xả là từ chối bớt tải.

## Trạng thái saga và lệnh tiếp theo lệch nhau khi sập. Thiếu gì?
- [x] Outbox chung transaction
- [ ] Inbox ở dịch vụ nhận
- [ ] Idempotency key cho lệnh
- [ ] Khóa dòng saga khi đọc

> Ghi cùng lúc trạng thái và lệnh chờ gửi. Inbox và idempotency key xử lý lệnh **trùng**, không cứu được lệnh chưa bao giờ gửi.

## Muốn hiệu ứng đúng một lần giữa hai service. Công thức thực tế?
- [x] Gửi ít nhất một lần cộng xử lý idempotent
- [ ] Bật giao đúng một lần ở broker là đủ
- [ ] Gửi nhiều nhất một lần cộng ghi log đầy đủ
- [ ] Dùng transaction của database bên gửi
> Broker không kiểm soát được hiệu ứng ngoài nó.

## Outbox ở bên gửi và inbox ở bên nhận, mỗi cái chặn lỗi gì?
- [x] Outbox chặn mất tin, inbox chặn xử lý lặp
- [ ] Outbox chặn xử lý lặp, inbox chặn mất tin
- [ ] Cả hai cùng chặn sai thứ tự sự kiện
- [ ] Outbox chặn tin độc, inbox chặn nghẽn
> Hai nửa bổ sung nhau, không thay nhau.

## Người dùng bấm "Đặt hàng" hai lần. Cơ chế nào chặn tạo hai đơn?
- [x] Idempotency key do client sinh cho một thao tác
- [ ] Outbox ở service đơn hàng
- [ ] Inbox ở các service phía sau đơn hàng
- [ ] Retry có backoff ở phía client
> Hai request là hai thao tác với server trừ khi cùng mang một khóa.

## Saga hoàn tiền xong thì mô hình đọc vẫn hiện "đã thanh toán" vài giây. Xử lý ở giao diện?
- [x] Hiện đúng trạng thái đang xử lý
- [ ] Khóa giao diện tới khi mọi service khớp
- [ ] Đọc thẳng database của mọi service
- [ ] Ẩn đơn cho tới khi saga kết thúc hẳn
> Nhất quán cuối cùng là tính chất của thiết kế; giao diện nên nói thật.

## Retry ở client, gateway và service đều 3 lần. Vì sao circuit breaker chưa đủ cứu?
- [x] Lượng gọi đã bị nhân lên trước khi mạch mở
- [ ] Circuit breaker không đếm được lỗi hết giờ
- [ ] Mạch mở làm mọi tầng thử lại nhiều hơn
- [ ] Breaker chỉ có tác dụng với database
> Nên thử lại ở một tầng và có ngân sách thử lại.

## Vì sao load shedding nên diễn ra ở đầu chuỗi xử lý?
- [x] Để chưa tốn tài nguyên cho việc sẽ bỏ
- [ ] Vì tầng sau không trả được mã 503
- [ ] Để request bị bỏ được thử lại nhanh hơn
- [ ] Vì database không biết thời gian chờ
> Bỏ sau khi đã làm gần xong là phí toàn bộ công đó.

## Timeout 2 giây, phụ thuộc bình thường trả trong 50 ms. Đánh giá?
- [x] Quá rộng, giữ tài nguyên lâu khi nó treo
- [ ] Quá chặt, sẽ cắt nhầm nhiều request bình thường
- [ ] Hợp lý vì timeout càng dài càng an toàn
- [ ] Không quan trọng nếu đã có retry phía sau
> Nên dựa trên p99 thực tế cộng biên.

## Bảng inbox dùng chung transaction nhưng việc chính là gọi API ngoài. Còn thiếu gì?
- [x] Idempotency key gửi cho API đó
- [ ] Một index trên cột thời gian của inbox
- [ ] Tăng mức cô lập lên serializable
- [ ] Ack trước khi gọi API để khỏi lặp
> Rollback database không thu hồi được lời gọi đã đi.
