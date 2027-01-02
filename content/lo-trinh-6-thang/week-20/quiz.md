---
title: Test tuần 20: System design case 2: chat realtime
---

## Chat hai chiều thời gian thực thường dùng?
- [x] WebSocket
- [ ] HTTP polling mỗi vài giây
- [ ] Server-Sent Events
- [ ] Long polling qua REST
> SignalR hỗ trợ sẵn trong .NET. Polling và long polling tốn request, SSE chỉ một chiều.

## Server-Sent Events gửi theo chiều nào?
- [x] Server tới client
- [ ] Client tới server
- [ ] Cả hai chiều trên một kết nối
- [ ] Giữa các client với nhau
> Phù hợp thông báo một chiều. SSE không gửi chiều lên, không hai chiều và không nối client với nhau.

## Scale WebSocket nhiều instance cần gì?
- [x] Backplane để chuyển message giữa instance
- [ ] Sticky session là đủ
- [ ] Database riêng cho mỗi instance
- [ ] Tăng giới hạn số kết nối trên mỗi máy
> Ví dụ Redis backplane. Sticky session chỉ giữ client ở một máy, không chuyển tin sang máy khác.

## Chống tin nhắn trùng khi client gửi lại?
- [x] clientMessageId có unique constraint
- [ ] So nội dung với tin trước đó
- [ ] Khóa nút gửi ở giao diện
- [ ] Dùng timestamp phía client làm khóa
> Hai tin giống chữ vẫn có thể hợp lệ. So chữ bỏ nhầm tin hợp lệ, khóa nút không chặn retry mạng, timestamp có thể trùng hoặc đổi.

## Thứ tự tin trong một phòng nên dựa vào?
- [x] Số thứ tự do server cấp
- [ ] Đồng hồ của máy người gửi
- [ ] Thời điểm người nhận nhận được
- [ ] Thời gian server của từng instance
> Server là nguồn chuẩn. Đồng hồ client, lúc nhận hay giờ từng instance có thể lệch nhau.

## Lúc nào báo "đã gửi" cho người gửi?
- [x] Sau khi đã lưu bền
- [ ] Ngay khi người dùng bấm nút
- [ ] Khi tin đã vào hàng đợi trong RAM
- [ ] Sau khi mọi người nhận đã đọc
> Tránh mất tin đã báo thành công. Bấm nút hay vào RAM chưa bảo đảm gì, đợi mọi người đọc là trạng thái khác.

## Người nhận offline thì?
- [x] Lưu tin, gửi push, đồng bộ khi kết nối lại
- [ ] Giữ trong RAM tới khi họ vào
- [ ] Người gửi phải tự gửi lại vào lúc khác
- [ ] Bỏ tin, chỉ gửi push
> Client hỏi tin sau số thứ tự cuối. RAM mất khi restart, bắt người gửi làm lại hay chỉ dựa vào push đều có thể mất tin.

## Tải lịch sử chat nên phân trang kiểu?
- [x] Cursor theo số thứ tự
- [ ] Số trang với `OFFSET`
- [ ] Tải toàn bộ rồi cắt ở client
- [ ] Theo ngày, mỗi ngày một trang
> Ổn định khi tin mới đến. `OFFSET` bị dịch khi có tin mới, tải hết quá nặng, chia theo ngày cho trang lệch cỡ.

## Vì sao delivery semantics quan trọng trong chat?
- [x] Quyết định cách xử lý mất và trùng tin
- [ ] Vì nó quyết định loại database phải dùng
- [ ] Vì nó làm kết nối WebSocket nhanh hơn
- [ ] Để chọn định dạng tin nhắn gửi đi
> Ảnh hưởng tới giao thức và schema. Nó không quyết định loại database, tốc độ kết nối hay định dạng tin.

## Trải nghiệm "exactly-once" trong chat thường đạt bằng gì?
- [x] At-least-once cộng khử trùng theo id
- [ ] Một broker cam kết exactly-once đầu cuối
- [ ] TCP đã đảm bảo nên không cần gì
- [ ] At-most-once cộng gửi lại thủ công
> Retry an toàn nhờ client_msg_id. Broker không bảo đảm được tới người dùng, TCP không lo việc gửi lại ở tầng ứng dụng, at-most-once có thể mất.

## Vì sao nên cân nhắc kỹ tính năng presence?
- [x] Cập nhật liên tục nên khá tốn kém
- [ ] Không làm được nếu thiếu broker
- [ ] Lộ nội dung tin của người dùng
- [ ] Chiếm nhiều dung lượng đĩa
> Hỏi xem có thật sự cần không. Làm được không cần broker, không lộ nội dung và tốn ít đĩa; cái tốn là cập nhật.

## Lưu trạng thái đã đọc hiệu quả nhất theo cách nào?
- [x] last_read_seq cho mỗi người mỗi hội thoại
- [ ] Một cờ đã đọc trên mỗi tin
- [ ] Một dòng cho mỗi cặp tin và người
- [ ] Danh sách id đã đọc trong cột JSON
> Chỉ cần cập nhật một số. Ba cách còn lại đều lớn dần theo số tin.

## Số tin chưa đọc tính thế nào?
- [x] last_seq trừ last_read_seq
- [ ] Đếm mọi tin trong bảng
- [ ] last_read_seq trừ last_seq
- [ ] Số tin gửi trong 24 giờ qua
> Rẻ vì chỉ là phép trừ. Đếm mọi tin hay đếm 24 giờ không trừ phần đã đọc, đảo phép trừ ra số âm.

## Index cho truy vấn lịch sử hội thoại nên là gì?
- [x] (conversation_id, seq DESC)
- [ ] (sender_id, created_at)
- [ ] (seq)
- [ ] (created_at DESC)
> Lọc theo hội thoại, lấy tin mới nhất trước. Ba index kia không lọc theo hội thoại.

## client_msg_id dùng để làm gì?
- [x] Chống tạo tin trùng khi client gửi lại
- [ ] Sắp xếp tin trong phòng
- [ ] Xác thực danh tính người gửi từng tin
- [ ] Đánh số tin chưa đọc
> Có UNIQUE theo (conversation_id, client_msg_id). Thứ tự là việc của `seq`, danh tính lấy từ phiên, đếm chưa đọc dùng mốc đọc.

## Nhược điểm của polling định kỳ là gì?
- [x] Lãng phí request và có độ trễ
- [ ] Không chạy được qua proxy
- [ ] Server phải giữ trạng thái kết nối
- [ ] Không gửi được kiểu JSON
> Hỏi dù không có gì mới. Polling chạy tốt qua proxy, gửi JSON được và server không giữ kết nối.

## Long polling hoạt động thế nào?
- [x] Giữ request mở tới khi có dữ liệu
- [ ] Client hỏi lại mỗi giây một lần
- [ ] Mở một kết nối hai chiều lâu dài
- [ ] Server gọi webhook tới trình duyệt
> Trả về rồi client hỏi tiếp. Hỏi mỗi giây là polling thường, hai chiều là WebSocket, trình duyệt không nhận webhook.

## Vì sao WebSocket làm scale out phức tạp hơn?
- [x] Mỗi instance giữ kết nối, là trạng thái
- [ ] Giao thức không qua được load balancer
- [ ] Mỗi tin phải ghi database hai lần
- [ ] Trình duyệt chỉ mở được một socket
> Người nhận có thể ở instance khác. Giao thức qua được load balancer, không buộc ghi hai lần hay giới hạn một socket.

## SignalR mang lại điều gì?
- [x] Tự chọn transport phù hợp và quản lý kết nối
- [ ] Lưu toàn bộ tin nhắn bền vững vào database
- [ ] Đảm bảo giao đúng một lần
- [ ] Tự thay cho backplane khi scale
> WebSocket, SSE hoặc long polling. SignalR không lưu tin, không bảo đảm đúng một lần và vẫn cần backplane.

## Server nên gửi ACK "đã gửi" vào lúc nào?
- [x] Sau khi transaction ghi tin đã commit
- [ ] Ngay khi nhận được từ socket
- [ ] Sau khi phát tới mọi người nhận
- [ ] Trước khi mở transaction ghi
> Báo trước khi bền thì có thể mất tin. Vừa nhận thì chưa bền, đợi phát hết thì quá muộn.

## Đẩy realtime "best effort" nghĩa là gì?
- [x] Có thể lỡ, client bù lại từ database
- [ ] Luôn tới nơi nhưng có thể trễ
- [ ] Server thử lại tới khi có ACK
- [ ] Chỉ người online lâu mới nhận
> Nguồn sự thật là DB. Không có hứa tới nơi, không tự thử tới khi ACK và không phân biệt người online lâu hay mới.

## Cấp seq an toàn khi nhiều người cùng gửi bằng cách nào?
- [x] UPDATE last_seq + 1 RETURNING trong transaction
- [ ] Đọc `max(seq)` rồi cộng thêm 1 ở tầng ứng dụng
- [ ] Lấy timestamp mili giây làm seq
- [ ] Đếm số dòng rồi cộng thêm 1
> Khóa dòng hội thoại nên không trùng. `max + 1` bị đua, timestamp có thể trùng, đếm dòng sai khi có xóa hoặc gửi đồng thời.

## Backplane giải quyết vấn đề gì?
- [x] Chuyển tin giữa các instance giữ kết nối
- [ ] Lưu lịch sử tin lâu dài
- [ ] Cấp seq cho từng hội thoại
- [ ] Cân bằng các kết nối mới giữa các máy
> Ví dụ Redis pub/sub. Lưu lịch sử là database, cấp `seq` là transaction, chia kết nối là load balancer.

## Vì sao client reconnect cần backoff?
- [x] Tránh mọi client dội lại cùng lúc
- [ ] Để server kịp xóa tin cũ
- [ ] Vì WebSocket cấm nối lại ngay
- [ ] Để tin được cấp seq mới
> Nhất là sau khi deploy ngắt kết nối. Backoff không liên quan việc xóa tin hay cấp `seq`, và giao thức không cấm nối ngay.

## Sau khi kết nối lại, client lấy tin thiếu bằng cách nào?
- [x] Gửi seq cuối đã có, server trả phần sau
- [ ] Tải lại toàn bộ lịch sử phòng
- [ ] Đợi server tự đẩy lại qua socket
- [ ] Đọc lại từ thông báo push đã nhận
> Phân trang nếu thiếu nhiều. Tải lại tất cả quá nặng, socket không giữ tin cũ, push không bảo đảm đủ.

## Push notification khác đồng bộ từ DB ở điểm nào?
- [x] Push chỉ là gợi ý, có thể không tới
- [ ] Push đảm bảo tới đủ và đúng thứ tự
- [ ] Push chứa toàn bộ lịch sử thiếu
- [ ] Push thay được database khi offline
> Client vẫn phải đồng bộ. Push không bảo đảm tới, không chứa toàn bộ phần thiếu và không thay database.

## Vì sao nên gom (debounce) thông báo?
- [x] Tránh spam người nhận khi tin tới dồn
- [ ] Để tin được lưu nhanh hơn
- [ ] Để giảm dung lượng bảng tin nhắn
- [ ] Để cấp seq không bị hổng
> Một thông báo cho nhiều tin. Gom thông báo không ảnh hưởng tốc độ lưu, dung lượng hay `seq`.

## Khi nào nên chuyển sang thiết kế shard và tách dịch vụ?
- [x] Khi số liệu cho thấy bản đơn giản không đạt SLA
- [ ] Ngay từ đầu để khỏi viết lại
- [ ] Khi đội có nhiều hơn một lập trình viên backend
- [ ] Khi công nghệ mới trở nên phổ biến
> Ghi sẵn ngưỡng chuyển đổi. Làm sớm hay chạy theo đội ngũ, xu hướng là trả chi phí khi chưa cần.

## Ứng dụng chỉ cần nhận thông báo vài lần mỗi giờ, trễ 30 giây chấp nhận được. Đủ dùng?
- [x] Polling định kỳ
- [ ] WebSocket cộng Redis backplane
- [ ] Hàng đợi Kafka tới từng trình duyệt
- [ ] gRPC streaming hai chiều
> Yêu cầu thấp thì giải pháp đơn giản. Ba phương án còn lại thêm hạ tầng cho nhu cầu mà vài request định kỳ đáp ứng được.

## Gửi tin: thứ tự ba bước đúng?
- [x] Lưu, commit, rồi ACK và phát
- [ ] Phát, ACK, rồi mới lưu
- [ ] ACK, lưu, rồi commit
- [ ] Lưu, phát, rồi mới commit
> Chỉ hứa điều đã bền vững. Phát hay ACK trước commit là hứa điều có thể bị rollback.

## Client thấy `seq` cuối là 40, server đang là 45. Gọi gì?
- [x] Lấy các tin có `seq > 40`
- [ ] Lấy các tin có `seq < 40`
- [ ] Lấy lại toàn bộ từ `seq = 1`
- [ ] Chỉ lấy tin có `seq = 45`
> Đồng bộ theo mốc đã có. `< 40` lấy tin đã có hoặc cũ, tải hết lãng phí, chỉ lấy 45 thì sót 41–44.

## Hai thiết bị cùng cập nhật "đã đọc tới". Công thức gộp an toàn?
- [x] Lấy giá trị lớn nhất
- [ ] Lấy giá trị tới sau cùng
- [ ] Lấy giá trị nhỏ nhất
- [ ] Cộng hai giá trị lại
> Con trỏ đọc chỉ đi tới. Giá trị tới sau có thể cũ hơn, nhỏ nhất làm lùi, cộng lại vô nghĩa.

## Lịch sử chat đang cuộn, có tin mới. Vì sao `OFFSET` hỏng?
- [x] Vị trí bị dịch nên trùng hoặc sót
- [ ] `OFFSET` không dùng được index nào
- [ ] Tin mới làm đổi giá trị `seq` cũ
- [ ] Database khóa bảng khi có tin mới
> Keyset bám theo giá trị. `OFFSET` vẫn dùng index được, tin mới không đổi `seq` cũ và không khóa bảng.

## Thêm instance thứ hai, một nửa tin không tới. Thiếu gì?
- [x] Kênh chuyển tin giữa các instance
- [ ] Sticky session ở load balancer
- [ ] Index trên bảng tin nhắn
- [ ] Unique constraint cho mã tin
> Người nhận có thể nối vào máy khác. Sticky, index và unique không đưa tin sang instance đang giữ người nhận.

## Database của chat quá tải ghi vì lưu "đang gõ". Sửa?
- [x] Chỉ phát qua, không lưu
- [ ] Ghi "đang gõ" vào bảng riêng
- [ ] Thêm read replica cho chat
- [ ] Gộp "đang gõ" rồi ghi mỗi giây
> Dữ liệu chóng tàn không cần bền. Bảng riêng hay gộp vẫn là ghi thừa, read replica không giảm tải ghi.

## Broker giao ít nhất một lần. Người dùng không thấy tin lặp nhờ?
- [x] Khử trùng theo id ở server và client
- [ ] Broker hứa không giao trùng nữa
- [ ] Client tải lại trang sau mỗi tin
- [ ] Sắp xếp tin theo giờ gửi
> Idempotent ở hai đầu. Broker vẫn có thể giao lại, tải lại trang hay sắp xếp không loại bản trùng.

## Người dùng gửi tin, mạng đứt trước khi có ACK. Client làm gì?
- [ ] Gửi lại với id hoàn toàn mới
- [ ] Coi tin đã mất và xóa đi
- [ ] Chờ người dùng gõ lại tin
- [x] Gửi lại với cùng id tin
> Server khử trùng theo id.

## Presence dựa trên heartbeat sai khi nào?
- [ ] Người dùng đăng xuất đúng cách
- [ ] Server có nhiều instance chạy
- [ ] Người dùng gửi nhiều tin liên tục
- [x] Thiết bị mất mạng chưa quá hạn
> Trạng thái luôn trễ một khoảng.

## Typing indicator nên xử lý thế nào?
- [ ] Lưu mỗi lần gõ phím vào database
- [x] Phát tạm thời, không lưu database
- [ ] Gửi qua push tới mọi thiết bị
- [ ] Đưa vào queue bền để không mất tín hiệu nào
> Mất một tín hiệu gõ không sao.

## Hai tin tạo cùng mili giây. Sắp xếp dựa vào?
- [ ] Độ dài nội dung tin
- [ ] Thứ tự tên người gửi
- [x] `seq` do server cấp
- [ ] Đồng hồ thiết bị gửi
> Timestamp có thể trùng hoặc lệch.

## Sticky session dùng để làm gì?
- [ ] Mã hóa nội dung tin nhắn giữa hai client
- [x] Giữ một client vào đúng một instance
- [ ] Lưu tin nhắn lâu dài cho client đó
- [ ] Chia đều tin cho mọi instance
> Cần cho các transport gồm nhiều request HTTP.

## Số chưa đọc hiện trên badge nên tính từ?
- [ ] Số lần người dùng mở ứng dụng trong ngày
- [x] Dữ liệu server theo vị trí đã đọc
- [ ] Số tin client giữ trong bộ nhớ
- [ ] Số push đã gửi tới thiết bị
> Push có thể mất hoặc trùng.

## Lịch sử dài, tải thế nào khi mở phòng?
- [x] Trang mới nhất trước, cũ hơn khi cuộn
- [ ] Lấy ngẫu nhiên vài tin để tải cho nhanh
- [ ] Chỉ một tin cuối cùng của phòng
- [ ] Toàn bộ lịch sử trong một lần gọi
> Keyset theo seq.

## Vì sao chat khó hơn CRUD thông thường?
- [ ] Không phân trang được lịch sử
- [ ] Không thể xác thực người dùng được
- [x] Kết nối sống lâu và có trạng thái
- [ ] Dữ liệu chữ khó lưu trong database
> Nó ảnh hưởng deploy, scale và lỗi mạng.
