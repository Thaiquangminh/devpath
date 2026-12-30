---
title: Bài test cuối khóa: Hệ phân tán thực hành
---

<!-- exercise -->
Trả lời trong 75 phút:
1. Consumer trừ kho nhận trùng thông điệp, đôi khi hai bản tới cùng lúc ở hai máy. Viết cách xử lý và giải thích vì sao an toàn.
2. Đội khác muốn đọc thẳng bảng `orders` của bạn qua CDC. Bạn trả lời thế nào?
3. Kafka 12 partition, lag tăng ở đúng một partition. Nêu ba nguyên nhân và cách phân biệt.
4. Thu tiền hết giờ. Trình bày đầy đủ các nhánh và lệnh tiếp theo.
5. Việc chốt lãi chạy trên 3 máy, tuyệt đối không được chốt hai lần. Thiết kế.
6. Sau sự cố 1 giờ, hệ thống vừa sống lại thì sập tiếp trong 2 phút. Giải thích và đưa kế hoạch khôi phục.
7. Khi nào bạn **không** dùng microservices, broker, hay event sourcing?

### Phần bổ sung

8. Đội bạn đổi sự kiện `OrderPaid`: thêm `currency` và đổi `amount` sang đơn vị nhỏ nhất. Lập kế hoạch cho 4 bên nhận, không dừng hệ thống.
9. Người dùng phàn nàn email xác nhận đến sau 20 phút, mọi chỉ số CPU đều thấp. Nêu các chỉ số sẽ xem theo thứ tự và kết luận từ mỗi cái.
10. Một khách hàng nhập 2 triệu sản phẩm làm việc của mọi khách khác đứng lại. Thiết kế lại hàng đợi.
11. Endpoint gửi SMS cần giới hạn theo số điện thoại trên 6 máy. Chọn thuật toán, nơi đếm và hành vi khi nơi đếm hỏng.
12. Lập ba thí nghiệm làm hỏng cho luồng đặt hàng dùng outbox và RabbitMQ: giả thuyết, cách làm, cách dừng, tiêu chí đạt.
13. Sau khi bật hai bản bộ gửi outbox, thỉnh thoảng `OrderCancelled` tới trước `OrderPaid`. Giải thích và nêu hai lớp sửa.

<!-- answer -->
Tự chấm 14 điểm, mỗi câu 2 điểm, đạt từ 10:
1. Inbox với khóa chính `(consumer, message_id)`, chèn cùng transaction với `UPDATE`. Bản thứ hai chờ ở ràng buộc duy nhất rồi thấy trùng. Vẫn ack bản trùng.
2. Không để cấu trúc bảng thành hợp đồng. Đề xuất sự kiện công khai qua outbox, có phiên bản. Nếu cần gấp thì tạo view ổn định và ghi rõ thời hạn.
3. Khóa nóng (lượng ghi vào partition đó cao hơn), thông điệp độc (offset đứng yên, lỗi lặp lại), consumer giữ partition đó chậm hoặc trên máy yếu (đổi consumer thì hết).
4. Giữ trạng thái chờ → hỏi cổng thanh toán hoặc gửi lại cùng khóa → thành công thì đi tiếp, thất bại thì nhả hàng, vẫn chưa rõ thì chờ lâu dần, quá hạn thì chuyển người xử lý và đối soát.
5. Ràng buộc `UNIQUE (ngày, tài khoản)` cho bút toán là lớp bảo vệ chính; lease có fencing token để tránh làm trùng công; mỗi tài khoản một transaction để chạy tiếp khi sập.
6. Tải dồn: thử lại đồng loạt, hàng đợi tồn, cache trống. Mở lại **dần dần**: giới hạn lưu lượng vào, bỏ việc hết hạn, làm nóng cache, tăng từng bước, theo dõi rồi mới mở hết.
7. Đội nhỏ, một sản phẩm, lưu lượng vừa, nghiệp vụ còn đổi nhiều: khối đơn có module, PostgreSQL và bảng việc. Nêu được **dấu hiệu** khiến bạn đổi ý thì được điểm tối đa.

### Phần bổ sung: đáp án và cách chấm

8. Đổi đơn vị là phá vỡ: thêm `amountMinor` và `currency` (hoặc phát `OrderPaid.v2`), bên gửi phát cả cũ lẫn mới, chuyển từng bên nhận, đo còn ai đọc bản cũ rồi mới bỏ. Không đổi nghĩa của `amount` tại chỗ. Có test hợp đồng cho từng phiên bản.
9. Dòng outbox chưa gửi cũ nhất (bộ gửi), tuổi thông điệp cũ nhất và lag (tồn đọng), thời gian xử lý mỗi việc và số lần giao lại (consumer, đối tác email chậm), hàng đợi lỗi. Cảnh báo theo thời gian từ lúc tạo tới lúc xong.
10. Tách việc nhập thành lô nhỏ vào hàng ưu tiên thấp; hàng riêng theo khách hoặc hạng, lấy xoay vòng; giới hạn số việc đang chạy mỗi khách; theo dõi tuổi việc cũ nhất theo khách.
11. Token bucket hoặc cửa sổ trượt khóa theo số điện thoại, đếm chung ở Redis bằng script Lua nguyên tử, trả 429 kèm `Retry-After`; Redis hỏng thì chặn (hoặc cho rất ít), vì gửi SMS tốn tiền và dễ bị lạm dụng.
12. Ví dụ: dừng broker 10 phút (đơn vẫn đặt được, outbox gửi bù đủ); diệt consumer trước khi ack (việc chạy lại, không trừ kho hai lần); gửi thông điệp hỏng (vào hàng lỗi, có cảnh báo, việc khác chạy). Mỗi cái nêu cách khôi phục đã thử.
13. Hai bộ gửi lấy lô song song bằng `SKIP LOCKED` nên thứ tự tới broker không được đảm bảo. Sửa phía gửi: một bộ gửi (advisory lock) hoặc chia theo mã đơn. Sửa phía nhận: mỗi sự kiện mang số phiên bản, bản cũ hoặc đến sớm được bỏ qua hay chờ.

Mỗi câu 2 điểm, tổng phần này 12, đạt từ 9.
