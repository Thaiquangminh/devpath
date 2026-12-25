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

<!-- answer -->
Tự chấm 14 điểm, mỗi câu 2 điểm, đạt từ 10:
1. Inbox với khóa chính `(consumer, message_id)`, chèn cùng transaction với `UPDATE`. Bản thứ hai chờ ở ràng buộc duy nhất rồi thấy trùng. Vẫn ack bản trùng.
2. Không để cấu trúc bảng thành hợp đồng. Đề xuất sự kiện công khai qua outbox, có phiên bản. Nếu cần gấp thì tạo view ổn định và ghi rõ thời hạn.
3. Khóa nóng (lượng ghi vào partition đó cao hơn), thông điệp độc (offset đứng yên, lỗi lặp lại), consumer giữ partition đó chậm hoặc trên máy yếu (đổi consumer thì hết).
4. Giữ trạng thái chờ → hỏi cổng thanh toán hoặc gửi lại cùng khóa → thành công thì đi tiếp, thất bại thì nhả hàng, vẫn chưa rõ thì chờ lâu dần, quá hạn thì chuyển người xử lý và đối soát.
5. Ràng buộc `UNIQUE (ngày, tài khoản)` cho bút toán là lớp bảo vệ chính; lease có fencing token để tránh làm trùng công; mỗi tài khoản một transaction để chạy tiếp khi sập.
6. Tải dồn: thử lại đồng loạt, hàng đợi tồn, cache trống. Mở lại **dần dần**: giới hạn lưu lượng vào, bỏ việc hết hạn, làm nóng cache, tăng từng bước, theo dõi rồi mới mở hết.
7. Đội nhỏ, một sản phẩm, lưu lượng vừa, nghiệp vụ còn đổi nhiều: khối đơn có module, PostgreSQL và bảng việc. Nêu được **dấu hiệu** khiến bạn đổi ý thì được điểm tối đa.
