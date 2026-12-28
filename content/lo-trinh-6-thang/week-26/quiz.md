---
title: Test tuần 26: Tổng kết, phỏng vấn system design và kế hoạch tiếp theo
---

## Trong phỏng vấn system design, nên làm gì sau khi nhận đề?
- [x] Hỏi làm rõ yêu cầu
- [ ] Vẽ ngay
- [ ] Kể công nghệ yêu thích
- [ ] Im lặng 20 phút
> Thống nhất phạm vi trước.

## Index giúp đọc nhưng đánh đổi gì?
- [x] Ghi chậm hơn và tốn đĩa
- [ ] Mất dữ liệu
- [ ] Không đọc được
- [ ] Mất transaction
> Mọi index phải được cập nhật khi ghi.

## Cách chọn SQL hay NoSQL?
- [x] Theo mẫu truy cập và yêu cầu nhất quán
- [ ] Theo trào lưu
- [ ] Luôn NoSQL
- [ ] Theo logo
> Nêu đánh đổi cụ thể.

## Khi nào tách microservice hợp lý?
- [x] Cần triển khai hoặc scale độc lập và đủ năng lực vận hành
- [ ] Ngay từ ngày đầu
- [ ] Khi code có 10 file
- [ ] Để tránh viết test
> Phân tán thêm nhiều chi phí.

## Thiết kế chịu lỗi cần?
- [x] Timeout, retry có giới hạn, dự phòng, quan sát
- [ ] Một server mạnh
- [ ] Không log
- [ ] Retry vô hạn
> Giả định mọi thứ có thể hỏng.

## Khi không biết câu trả lời nên?
- [x] Nói rõ giả định và cách kiểm chứng
- [ ] Bịa
- [ ] Bỏ về
- [ ] Đổi chủ đề
> Trung thực được đánh giá cao.

## Retrospective hữu ích khi?
- [x] Rút ra hành động cụ thể tiếp theo
- [ ] Chỉ khen
- [ ] Chỉ chê
- [ ] Không ghi lại
> Gắn hành động với thời hạn.

## Bằng chứng tốt nhất về năng lực?
- [x] Sản phẩm chạy được có số đo và ADR
- [ ] Số video đã xem
- [ ] Số tab đang mở
- [ ] Số sách đã mua
> Làm ra và giải thích được.

## Cách nào kiểm tra mình thật sự hiểu một chủ đề?
- [x] Giải thích lại không nhìn tài liệu
- [ ] Đọc lướt tài liệu thêm một lần
- [ ] Đánh dấu vàng toàn bộ trang
- [ ] Lưu link để đọc sau
> Kỹ thuật Feynman.

## Khi ôn thấy chỗ giải thích bị vấp thì sao?
- [x] Ghi lại và học lại đúng chỗ đó
- [ ] Bỏ qua vì đã đọc rồi
- [ ] Học lại từ tuần đầu tiên
- [ ] Xóa chủ đề khỏi danh sách
> Chỗ vấp là chỗ chưa hiểu.

## Câu "vì sao index (a,b) không giúp WHERE b=?" kiểm tra kiến thức nào?
- [x] Quy tắc tiền tố bên trái
- [ ] Isolation level
- [ ] Cache stampede
- [ ] Visibility timeout
> Composite index xếp theo a trước.

## Trả lời "async làm gì" cho đúng là gì?
- [x] Trả thread về pool khi chờ I/O
- [ ] Chạy mỗi hàm trên CPU mới
- [ ] Làm phép tính nặng nhanh hơn
- [ ] Tự song song mọi vòng lặp
> Lợi ích là phục vụ được nhiều request.

## Với mỗi chủ đề backend khi ôn, nên nêu được gì?
- [x] Vấn đề nó giải, cách dùng, lỗi hay gặp
- [ ] Tên tác giả, năm ra đời và logo của từng thư viện
- [ ] Số sao GitHub và giá license
- [ ] Thứ tự file trong thư mục
> Hiểu để dùng, không thuộc lòng.

## Khung thiết kế 45 phút bắt đầu bằng gì?
- [x] Yêu cầu và giả định
- [ ] Đào sâu nút cổ chai
- [ ] Trade-off và rủi ro
- [ ] Chọn thư viện cụ thể
> Rồi ước lượng, API, kiến trúc.

## Trong phỏng vấn system design, nên trình bày theo hướng nào?
- [x] Từ tổng thể rồi xuống chi tiết
- [ ] Từ chi tiết nhỏ nhất đi lên
- [ ] Chỉ nói về công nghệ yêu thích
- [ ] Vẽ xong mới hỏi yêu cầu
> Người nghe theo được mạch.

## Được hỏi "tải tăng 100 lần thì sao?", nên làm gì?
- [x] Chỉ ra thứ nghẽn trước và cách tiến hóa
- [ ] Trả lời chỉ cần thêm một server
- [ ] Nói thiết kế đã đúng mọi quy mô
- [ ] Đổi toàn bộ sang công nghệ khác
> Gắn với nút cổ chai cụ thể.

## Lợi ích của ghi âm mock interview là gì?
- [x] Nghe lại thấy lan man, thiếu ý
- [ ] Người phỏng vấn thật sẽ nghe thay
- [ ] Không cần chuẩn bị kiến thức
- [ ] Tự động chấm điểm chính xác
> Tự đánh giá khách quan hơn.

## Mẫu tư duy chính của distributed systems là gì?
- [x] Mọi thứ có thể hỏng, trùng, chậm, lệch thứ tự
- [ ] Mạng luôn tin cậy và không có độ trễ
- [ ] Mỗi message đến đúng một lần duy nhất
- [ ] Đồng hồ các máy luôn khớp nhau
> Thiết kế để chịu được những điều đó.

## Outbox và idempotent consumer bổ sung nhau thế nào?
- [x] Outbox không mất event, consumer chịu trùng
- [ ] Outbox chống trùng, consumer chống mất event
- [ ] Cả hai chỉ để tăng tốc truy vấn đọc
- [ ] Cả hai thay cho database transaction
> Ghép lại thành "exactly-once" thực tế.

## Saga dùng khi nào?
- [x] Nghiệp vụ nhiều bước qua nhiều dịch vụ
- [ ] Một lệnh UPDATE trên một bảng
- [ ] Đọc một danh sách có phân trang
- [ ] Nén file trước khi tải lên
> Không có transaction chung.

## Mỗi mẫu distributed khi ôn nên nhớ kèm gì?
- [x] Cái giá phải trả
- [ ] Năm được đặt tên
- [ ] Hình logo đại diện
- [ ] Số dòng mã mẫu
> Không có giải pháp miễn phí.

## Với mỗi dịch vụ AWS khi ôn, nên trả lời ba điều gì?
- [x] Dùng làm gì, bảo mật chính, chi phí chính
- [ ] Màu icon, tên viết tắt, năm ra mắt
- [ ] Số region, số nhân viên, giá cổ phiếu
- [ ] Tên SDK, tên CLI, tên console
> Đủ để ra quyết định.

## Retrospective nên dựa trên gì?
- [x] Bằng chứng về đầu ra thật
- [ ] Cảm giác trong ngày cuối
- [ ] So sánh với người khác trên mạng
- [ ] Số giờ ngồi trước máy
> Code, tài liệu, benchmark.

## Kiến thức "chắc" được hiểu là gì?
- [x] Giải thích được và đã áp dụng
- [ ] Đã nghe tên một lần
- [ ] Đã lưu bài viết để đọc
- [ ] Đã xem video ở tốc độ nhanh
> Phân biệt với "biết" và "yếu".

## Mục tiêu 90 ngày nên có đặc điểm gì?
- [x] Ít, có đầu ra kiểm được
- [ ] Thật nhiều và chung chung
- [ ] Không cần đầu ra cụ thể
- [ ] Chọn theo trào lưu tuần này
> Ba mục tiêu là đủ tập trung.

## Chọn mục tiêu tiếp theo nên dựa vào đâu?
- [x] Nhu cầu công việc và khoảng trống
- [ ] Công nghệ có tên nghe hay nhất
- [ ] Chủ đề mình đã giỏi nhất
- [ ] Gợi ý ngẫu nhiên của bạn bè
> Đầu tư vào chỗ tạo khác biệt.

## Đa số bài thiết kế nên chọn giải pháp nào trước?
- [x] Đơn giản nhất đáp ứng yêu cầu
- [ ] Phức tạp nhất để gây ấn tượng
- [ ] Nhiều microservices nhất có thể
- [ ] Công nghệ mới ra gần đây nhất
> Nêu rõ khi nào sẽ tiến hóa.

## RPO/RTO thuộc phần ôn nào?
- [x] Cloud và production
- [ ] Cú pháp SQL căn bản
- [ ] Thiết kế giao diện
- [ ] Unit test của domain
> Gắn với backup và khôi phục.
