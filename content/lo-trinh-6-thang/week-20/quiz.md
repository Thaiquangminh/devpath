---
title: Test tuần 20: System design case 2: chat realtime
---

## Chat hai chiều thời gian thực thường dùng?
- [x] WebSocket
- [ ] Tải lại trang
- [ ] FTP
- [ ] Cron
> SignalR hỗ trợ sẵn trong .NET.

## Server-Sent Events gửi theo chiều nào?
- [x] Server tới client
- [ ] Client tới server
- [ ] Hai chiều
- [ ] Giữa hai DB
> Phù hợp thông báo một chiều.

## Scale WebSocket nhiều instance cần gì?
- [x] Backplane để chuyển message giữa instance
- [ ] Một instance duy nhất
- [ ] Tắt load balancer
- [ ] Lưu kết nối trong DB rồi poll mỗi phút
> Ví dụ Redis backplane.

## Chống tin nhắn trùng khi client gửi lại?
- [x] clientMessageId có unique constraint
- [ ] So nội dung giống nhau
- [ ] Chặn gửi lại
- [ ] Dùng giờ máy client
> Hai tin giống chữ vẫn có thể hợp lệ.

## Thứ tự tin trong một phòng nên dựa vào?
- [x] Số thứ tự do server cấp
- [ ] Đồng hồ điện thoại
- [ ] Độ dài tin
- [ ] Tên người gửi
> Server là nguồn chuẩn.

## Lúc nào báo "đã gửi" cho người gửi?
- [x] Sau khi đã lưu bền
- [ ] Ngay khi bấm nút
- [ ] Khi người nhận đọc
- [ ] Không bao giờ
> Tránh mất tin đã báo thành công.

## Người nhận offline thì?
- [x] Lưu tin, gửi push, đồng bộ khi kết nối lại
- [ ] Bỏ tin
- [ ] Giữ trong RAM mãi
- [ ] Báo lỗi 500
> Client hỏi tin sau số thứ tự cuối.

## Tải lịch sử chat nên phân trang kiểu?
- [x] Cursor theo số thứ tự
- [ ] Offset rất lớn
- [ ] Tải hết
- [ ] Ngẫu nhiên
> Ổn định khi tin mới đến.

## Vì sao delivery semantics quan trọng trong chat?
- [x] Quyết định cách xử lý mất và trùng tin
- [ ] Quyết định màu sắc của bong bóng chat
- [ ] Quyết định ngôn ngữ lập trình ở backend
- [ ] Quyết định độ phân giải ảnh đại diện
> Ảnh hưởng tới giao thức và schema.

## Trải nghiệm "exactly-once" trong chat thường đạt bằng gì?
- [x] At-least-once cộng khử trùng theo id
- [ ] Gửi mỗi tin đúng một lần rồi bỏ qua lỗi
- [ ] Khóa toàn bộ database khi đang gửi
- [ ] Dùng polling mỗi mili giây một lần
> Retry an toàn nhờ client_msg_id.

## Vì sao nên cân nhắc kỹ tính năng presence?
- [x] Cập nhật liên tục nên khá tốn kém
- [ ] Nó không thể làm được với WebSocket
- [ ] Nó buộc phải mã hóa mọi tin nhắn
- [ ] Nó làm mất thứ tự tin trong phòng
> Hỏi xem có thật sự cần không.

## Lưu trạng thái đã đọc hiệu quả nhất theo cách nào?
- [x] last_read_seq cho mỗi người mỗi hội thoại
- [ ] Một dòng cho mỗi cặp người đọc và tin nhắn
- [ ] Một cột boolean chung trên từng tin nhắn
- [ ] Một file log riêng nằm ở phía client
> Chỉ cần cập nhật một số.

## Số tin chưa đọc tính thế nào?
- [x] last_seq trừ last_read_seq
- [ ] Đếm mọi tin từ khi tạo tài khoản
- [ ] Số thiết bị đang kết nối tới phòng
- [ ] Tổng độ dài các tin chưa hiển thị
> Rẻ vì chỉ là phép trừ.

## Index cho truy vấn lịch sử hội thoại nên là gì?
- [x] (conversation_id, seq DESC)
- [ ] (body, created_at)
- [ ] (sender_id, body)
- [ ] (client_msg_id, sender_name)
> Lọc theo hội thoại, lấy tin mới nhất trước.

## client_msg_id dùng để làm gì?
- [x] Chống tạo tin trùng khi client gửi lại
- [ ] Sắp xếp tin theo đồng hồ máy người gửi
- [ ] Phân quyền người được đọc hội thoại
- [ ] Mã hóa nội dung trên đường truyền
> Có UNIQUE theo (conversation_id, client_msg_id).

## Nhược điểm của polling định kỳ là gì?
- [x] Lãng phí request và có độ trễ
- [ ] Không chạy được trên trình duyệt
- [ ] Bắt buộc dùng giao thức UDP
- [ ] Server phải giữ socket hai chiều
> Hỏi dù không có gì mới.

## Long polling hoạt động thế nào?
- [x] Giữ request mở tới khi có dữ liệu
- [ ] Gửi request mới đều đặn mỗi giờ
- [ ] Mở kết nối hai chiều vĩnh viễn
- [ ] Server tự gọi HTTP vào trình duyệt
> Trả về rồi client hỏi tiếp.

## Vì sao WebSocket làm scale out phức tạp hơn?
- [x] Mỗi instance giữ kết nối, là trạng thái
- [ ] WebSocket không đi qua được load balancer nào
- [ ] Mỗi tin phải mở lại một kết nối TCP mới
- [ ] Database không nhận tin từ WebSocket
> Người nhận có thể ở instance khác.

## SignalR mang lại điều gì?
- [x] Tự chọn transport phù hợp và quản lý kết nối
- [ ] Đảm bảo tin được lưu bền mà không cần DB
- [ ] Loại bỏ nhu cầu backplane khi nhiều instance
- [ ] Tự mã hóa đầu cuối mọi tin nhắn gửi đi
> WebSocket, SSE hoặc long polling.

## Server nên gửi ACK "đã gửi" vào lúc nào?
- [x] Sau khi transaction ghi tin đã commit
- [ ] Ngay khi nhận byte đầu tiên từ client
- [ ] Sau khi người nhận đã đọc xong tin
- [ ] Trước khi kiểm tra quyền vào hội thoại
> Báo trước khi bền thì có thể mất tin.

## Đẩy realtime "best effort" nghĩa là gì?
- [x] Có thể lỡ, client bù lại từ database
- [ ] Đảm bảo tuyệt đối không bao giờ mất
- [ ] Chỉ đẩy cho người dùng trả phí
- [ ] Retry vô hạn cho tới khi nhận được
> Nguồn sự thật là DB.

## Cấp seq an toàn khi nhiều người cùng gửi bằng cách nào?
- [x] UPDATE last_seq + 1 RETURNING trong transaction
- [ ] Lấy MAX(seq) rồi cộng một ở tầng ứng dụng
- [ ] Dùng giờ hiện tại trên máy của người gửi
- [ ] Sinh số ngẫu nhiên đủ lớn ở client
> Khóa dòng hội thoại nên không trùng.

## Backplane giải quyết vấn đề gì?
- [x] Chuyển tin giữa các instance giữ kết nối
- [ ] Lưu trữ lâu dài lịch sử mọi hội thoại
- [ ] Nén tin nhắn trước khi gửi xuống client
- [ ] Xác thực token khi client kết nối
> Ví dụ Redis pub/sub.

## Vì sao client reconnect cần backoff?
- [x] Tránh mọi client dội lại cùng lúc
- [ ] Để tin nhắn được mã hóa lại
- [ ] Để server cấp seq nhỏ hơn
- [ ] Để tắt hẳn đồng bộ tin nhỡ
> Nhất là sau khi deploy ngắt kết nối.

## Sau khi kết nối lại, client lấy tin thiếu bằng cách nào?
- [x] Gửi seq cuối đã có, server trả phần sau
- [ ] Tải lại toàn bộ lịch sử từ tin đầu tiên
- [ ] Chờ người gửi nhắn lại lần nữa
- [ ] Đọc từ bộ nhớ của instance cũ
> Phân trang nếu thiếu nhiều.

## Push notification khác đồng bộ từ DB ở điểm nào?
- [x] Push chỉ là gợi ý, có thể không tới
- [ ] Push là nguồn dữ liệu chính xác nhất
- [ ] Push thay thế việc lưu tin nhắn
- [ ] Push luôn đúng thứ tự và đủ
> Client vẫn phải đồng bộ.

## Vì sao nên gom (debounce) thông báo?
- [x] Tránh spam người nhận khi tin tới dồn
- [ ] Để giảm số tin lưu trong database
- [ ] Để giữ thứ tự seq của hội thoại
- [ ] Để người gửi không thấy trạng thái
> Một thông báo cho nhiều tin.

## Khi nào nên chuyển sang thiết kế shard và tách dịch vụ?
- [x] Khi số liệu cho thấy bản đơn giản không đạt SLA
- [ ] Ngay từ ngày đầu để về sau khỏi bao giờ phải sửa kiến trúc
- [ ] Khi đội muốn dùng công nghệ mới hơn
- [ ] Khi có người dùng thứ một trăm đăng ký
> Ghi sẵn ngưỡng chuyển đổi.
