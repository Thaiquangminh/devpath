---
title: Test tuần 20: System design case 2: chat realtime
---

## Chat hai chiều thời gian thực thường dùng?
- [x] WebSocket
- [ ] HTTP polling mỗi vài giây
- [ ] Server-Sent Events
- [ ] Long polling qua REST
> SignalR hỗ trợ sẵn trong .NET.

## Server-Sent Events gửi theo chiều nào?
- [x] Server tới client
- [ ] Client tới server
- [ ] Cả hai chiều trên một kết nối
- [ ] Giữa các client với nhau
> Phù hợp thông báo một chiều.

## Scale WebSocket nhiều instance cần gì?
- [x] Backplane để chuyển message giữa instance
- [ ] Sticky session là đủ
- [ ] Database riêng cho mỗi instance
- [ ] Tăng giới hạn số kết nối trên mỗi máy
> Ví dụ Redis backplane.

## Chống tin nhắn trùng khi client gửi lại?
- [x] clientMessageId có unique constraint
- [ ] So nội dung với tin trước đó
- [ ] Khóa nút gửi ở giao diện
- [ ] Dùng timestamp phía client làm khóa
> Hai tin giống chữ vẫn có thể hợp lệ.

## Thứ tự tin trong một phòng nên dựa vào?
- [x] Số thứ tự do server cấp
- [ ] Đồng hồ của máy người gửi
- [ ] Thời điểm người nhận nhận được
- [ ] Thời gian server của từng instance
> Server là nguồn chuẩn.

## Lúc nào báo "đã gửi" cho người gửi?
- [x] Sau khi đã lưu bền
- [ ] Ngay khi người dùng bấm nút
- [ ] Khi tin đã vào hàng đợi trong RAM
- [ ] Sau khi mọi người nhận đã đọc
> Tránh mất tin đã báo thành công.

## Người nhận offline thì?
- [x] Lưu tin, gửi push, đồng bộ khi kết nối lại
- [ ] Giữ trong RAM tới khi họ vào
- [ ] Người gửi phải tự gửi lại vào lúc khác
- [ ] Bỏ tin, chỉ gửi push
> Client hỏi tin sau số thứ tự cuối.

## Tải lịch sử chat nên phân trang kiểu?
- [x] Cursor theo số thứ tự
- [ ] Số trang với `OFFSET`
- [ ] Tải toàn bộ rồi cắt ở client
- [ ] Theo ngày, mỗi ngày một trang
> Ổn định khi tin mới đến.

## Vì sao delivery semantics quan trọng trong chat?
- [x] Quyết định cách xử lý mất và trùng tin
- [ ] Vì nó quyết định loại database phải dùng
- [ ] Vì nó làm kết nối WebSocket nhanh hơn
- [ ] Để chọn định dạng tin nhắn gửi đi
> Ảnh hưởng tới giao thức và schema.

## Trải nghiệm "exactly-once" trong chat thường đạt bằng gì?
- [x] At-least-once cộng khử trùng theo id
- [ ] Một broker cam kết exactly-once đầu cuối
- [ ] TCP đã đảm bảo nên không cần gì
- [ ] At-most-once cộng gửi lại thủ công
> Retry an toàn nhờ client_msg_id.

## Vì sao nên cân nhắc kỹ tính năng presence?
- [x] Cập nhật liên tục nên khá tốn kém
- [ ] Không làm được nếu thiếu broker
- [ ] Lộ nội dung tin của người dùng
- [ ] Chiếm nhiều dung lượng đĩa
> Hỏi xem có thật sự cần không.

## Lưu trạng thái đã đọc hiệu quả nhất theo cách nào?
- [x] last_read_seq cho mỗi người mỗi hội thoại
- [ ] Một cờ đã đọc trên mỗi tin
- [ ] Một dòng cho mỗi cặp tin và người
- [ ] Danh sách id đã đọc trong cột JSON
> Chỉ cần cập nhật một số.

## Số tin chưa đọc tính thế nào?
- [x] last_seq trừ last_read_seq
- [ ] Đếm mọi tin trong bảng
- [ ] last_read_seq trừ last_seq
- [ ] Số tin gửi trong 24 giờ qua
> Rẻ vì chỉ là phép trừ.

## Index cho truy vấn lịch sử hội thoại nên là gì?
- [x] (conversation_id, seq DESC)
- [ ] (sender_id, created_at)
- [ ] (seq)
- [ ] (created_at DESC)
> Lọc theo hội thoại, lấy tin mới nhất trước.

## client_msg_id dùng để làm gì?
- [x] Chống tạo tin trùng khi client gửi lại
- [ ] Sắp xếp tin trong phòng
- [ ] Xác thực danh tính người gửi từng tin
- [ ] Đánh số tin chưa đọc
> Có UNIQUE theo (conversation_id, client_msg_id).

## Nhược điểm của polling định kỳ là gì?
- [x] Lãng phí request và có độ trễ
- [ ] Không chạy được qua proxy
- [ ] Server phải giữ trạng thái kết nối
- [ ] Không gửi được kiểu JSON
> Hỏi dù không có gì mới.

## Long polling hoạt động thế nào?
- [x] Giữ request mở tới khi có dữ liệu
- [ ] Client hỏi lại mỗi giây một lần
- [ ] Mở một kết nối hai chiều lâu dài
- [ ] Server gọi webhook tới trình duyệt
> Trả về rồi client hỏi tiếp.

## Vì sao WebSocket làm scale out phức tạp hơn?
- [x] Mỗi instance giữ kết nối, là trạng thái
- [ ] Giao thức không qua được load balancer
- [ ] Mỗi tin phải ghi database hai lần
- [ ] Trình duyệt chỉ mở được một socket
> Người nhận có thể ở instance khác.

## SignalR mang lại điều gì?
- [x] Tự chọn transport phù hợp và quản lý kết nối
- [ ] Lưu toàn bộ tin nhắn bền vững vào database
- [ ] Đảm bảo giao đúng một lần
- [ ] Tự thay cho backplane khi scale
> WebSocket, SSE hoặc long polling.

## Server nên gửi ACK "đã gửi" vào lúc nào?
- [x] Sau khi transaction ghi tin đã commit
- [ ] Ngay khi nhận được từ socket
- [ ] Sau khi phát tới mọi người nhận
- [ ] Trước khi mở transaction ghi
> Báo trước khi bền thì có thể mất tin.

## Đẩy realtime "best effort" nghĩa là gì?
- [x] Có thể lỡ, client bù lại từ database
- [ ] Luôn tới nơi nhưng có thể trễ
- [ ] Server thử lại tới khi có ACK
- [ ] Chỉ người online lâu mới nhận
> Nguồn sự thật là DB.

## Cấp seq an toàn khi nhiều người cùng gửi bằng cách nào?
- [x] UPDATE last_seq + 1 RETURNING trong transaction
- [ ] Đọc `max(seq)` rồi cộng thêm 1 ở tầng ứng dụng
- [ ] Lấy timestamp mili giây làm seq
- [ ] Đếm số dòng rồi cộng thêm 1
> Khóa dòng hội thoại nên không trùng.

## Backplane giải quyết vấn đề gì?
- [x] Chuyển tin giữa các instance giữ kết nối
- [ ] Lưu lịch sử tin lâu dài
- [ ] Cấp seq cho từng hội thoại
- [ ] Cân bằng các kết nối mới giữa các máy
> Ví dụ Redis pub/sub.

## Vì sao client reconnect cần backoff?
- [x] Tránh mọi client dội lại cùng lúc
- [ ] Để server kịp xóa tin cũ
- [ ] Vì WebSocket cấm nối lại ngay
- [ ] Để tin được cấp seq mới
> Nhất là sau khi deploy ngắt kết nối.

## Sau khi kết nối lại, client lấy tin thiếu bằng cách nào?
- [x] Gửi seq cuối đã có, server trả phần sau
- [ ] Tải lại toàn bộ lịch sử phòng
- [ ] Đợi server tự đẩy lại qua socket
- [ ] Đọc lại từ thông báo push đã nhận
> Phân trang nếu thiếu nhiều.

## Push notification khác đồng bộ từ DB ở điểm nào?
- [x] Push chỉ là gợi ý, có thể không tới
- [ ] Push đảm bảo tới đủ và đúng thứ tự
- [ ] Push chứa toàn bộ lịch sử thiếu
- [ ] Push thay được database khi offline
> Client vẫn phải đồng bộ.

## Vì sao nên gom (debounce) thông báo?
- [x] Tránh spam người nhận khi tin tới dồn
- [ ] Để tin được lưu nhanh hơn
- [ ] Để giảm dung lượng bảng tin nhắn
- [ ] Để cấp seq không bị hổng
> Một thông báo cho nhiều tin.

## Khi nào nên chuyển sang thiết kế shard và tách dịch vụ?
- [x] Khi số liệu cho thấy bản đơn giản không đạt SLA
- [ ] Ngay từ đầu để khỏi viết lại
- [ ] Khi đội có nhiều hơn một lập trình viên backend
- [ ] Khi công nghệ mới trở nên phổ biến
> Ghi sẵn ngưỡng chuyển đổi.

## Ứng dụng chỉ cần nhận thông báo vài lần mỗi giờ, trễ 30 giây chấp nhận được. Đủ dùng?
- [x] Polling định kỳ
- [ ] WebSocket cộng Redis backplane
- [ ] Hàng đợi Kafka tới từng trình duyệt
- [ ] gRPC streaming hai chiều
> Yêu cầu thấp thì giải pháp đơn giản.

## Gửi tin: thứ tự ba bước đúng?
- [x] Lưu, commit, rồi ACK và phát
- [ ] Phát, ACK, rồi mới lưu
- [ ] ACK, lưu, rồi commit
- [ ] Lưu, phát, rồi mới commit
> Chỉ hứa điều đã bền vững.

## Client thấy `seq` cuối là 40, server đang là 45. Gọi gì?
- [x] Lấy các tin có `seq > 40`
- [ ] Lấy các tin có `seq < 40`
- [ ] Lấy lại toàn bộ từ `seq = 1`
- [ ] Chỉ lấy tin có `seq = 45`
> Đồng bộ theo mốc đã có.

## Hai thiết bị cùng cập nhật "đã đọc tới". Công thức gộp an toàn?
- [x] Lấy giá trị lớn nhất
- [ ] Lấy giá trị tới sau cùng
- [ ] Lấy giá trị nhỏ nhất
- [ ] Cộng hai giá trị lại
> Con trỏ đọc chỉ đi tới.

## Lịch sử chat đang cuộn, có tin mới. Vì sao `OFFSET` hỏng?
- [x] Vị trí bị dịch nên trùng hoặc sót
- [ ] `OFFSET` không dùng được index nào
- [ ] Tin mới làm đổi giá trị `seq` cũ
- [ ] Database khóa bảng khi có tin mới
> Keyset bám theo giá trị.

## Thêm instance thứ hai, một nửa tin không tới. Thiếu gì?
- [x] Kênh chuyển tin giữa các instance
- [ ] Sticky session ở load balancer
- [ ] Index trên bảng tin nhắn
- [ ] Unique constraint cho mã tin
> Người nhận có thể nối vào máy khác.

## Database của chat quá tải ghi vì lưu "đang gõ". Sửa?
- [x] Chỉ phát qua, không lưu
- [ ] Ghi "đang gõ" vào bảng riêng
- [ ] Thêm read replica cho chat
- [ ] Gộp "đang gõ" rồi ghi mỗi giây
> Dữ liệu chóng tàn không cần bền.

## Broker giao ít nhất một lần. Người dùng không thấy tin lặp nhờ?
- [x] Khử trùng theo id ở server và client
- [ ] Broker hứa không giao trùng nữa
- [ ] Client tải lại trang sau mỗi tin
- [ ] Sắp xếp tin theo giờ gửi
> Idempotent ở hai đầu.
