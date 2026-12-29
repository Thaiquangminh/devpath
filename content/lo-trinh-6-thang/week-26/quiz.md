---
title: Test tuần 26: Tổng kết, phỏng vấn system design và kế hoạch tiếp theo
---

## Trong phỏng vấn system design, nên làm gì sau khi nhận đề?
- [x] Hỏi làm rõ yêu cầu
- [ ] Vẽ ngay sơ đồ kiến trúc quen thuộc
- [ ] Chọn database sẽ dùng trước
- [ ] Ước lượng số server cần thuê
> Thống nhất phạm vi trước.

## Index giúp đọc nhưng đánh đổi gì?
- [x] Ghi chậm hơn và tốn đĩa
- [ ] Làm truy vấn đọc khác chậm đi
- [ ] Mất tính nhất quán của dữ liệu
- [ ] Bảng bị khóa khi có người đọc
> Mọi index phải được cập nhật khi ghi.

## Cách chọn SQL hay NoSQL?
- [x] Theo mẫu truy cập và yêu cầu nhất quán
- [ ] NoSQL luôn, vì dễ scale hơn
- [ ] SQL luôn, vì quen thuộc hơn
- [ ] Theo công nghệ đang phổ biến trên thị trường
> Nêu đánh đổi cụ thể.

## Khi nào tách microservice hợp lý?
- [x] Cần triển khai hoặc scale độc lập và đủ năng lực vận hành
- [ ] Khi codebase vượt một số dòng và build bắt đầu chậm hẳn đi
- [ ] Khi đội muốn thử công nghệ mới
- [ ] Khi monolith có hơn mười bảng
> Phân tán thêm nhiều chi phí.

## Thiết kế chịu lỗi cần?
- [x] Timeout, retry có giới hạn, dự phòng, quan sát
- [ ] Retry vô hạn, không giãn cách, tới khi thành công
- [ ] Một server mạnh và thật đắt tiền
- [ ] Bắt mọi exception rồi bỏ qua
> Giả định mọi thứ có thể hỏng.

## Khi không biết câu trả lời nên?
- [x] Nói rõ giả định và cách kiểm chứng
- [ ] Trả lời chắc chắn để giữ uy tín
- [ ] Im lặng chờ câu hỏi tiếp theo
- [ ] Nói câu đó nằm ngoài công việc
> Trung thực được đánh giá cao.

## Retrospective hữu ích khi?
- [x] Rút ra hành động cụ thể tiếp theo
- [ ] Liệt kê đủ mọi việc đã làm
- [ ] Tìm người chịu trách nhiệm lỗi
- [ ] Khen nhau để giữ tinh thần đội
> Gắn hành động với thời hạn.

## Bằng chứng tốt nhất về năng lực?
- [x] Sản phẩm chạy được có số đo và ADR
- [ ] Danh sách khóa học đã hoàn thành
- [ ] Số công nghệ liệt kê trong CV
- [ ] Số giờ học ghi trong nhật ký
> Làm ra và giải thích được.

## Cách nào kiểm tra mình thật sự hiểu một chủ đề?
- [x] Giải thích lại không nhìn tài liệu
- [ ] Đọc lại ghi chú thấy quen mắt
- [ ] Đánh dấu hết các mục đã học
- [ ] Xem video về chủ đề đó lần nữa
> Kỹ thuật Feynman.

## Khi ôn thấy chỗ giải thích bị vấp thì sao?
- [x] Ghi lại và học lại đúng chỗ đó
- [ ] Bỏ qua vì chỉ là diễn đạt kém
- [ ] Học thuộc lòng nguyên câu trả lời
- [ ] Đọc lại toàn bộ từ đầu tuần một
> Chỗ vấp là chỗ chưa hiểu.

## Câu "vì sao index (a,b) không giúp WHERE b=?" kiểm tra kiến thức nào?
- [x] Quy tắc tiền tố bên trái
- [ ] Mức cô lập của transaction
- [ ] Cách PostgreSQL chọn kiểu khóa
- [ ] Giới hạn số cột trong một bảng
> Composite index xếp theo a trước.

## Trả lời "async làm gì" cho đúng là gì?
- [x] Trả thread về pool khi chờ I/O
- [ ] Chạy code trên thread mới cho nhanh
- [ ] Làm câu lệnh I/O tự chạy nhanh hơn
- [ ] Tự chạy song song mọi lời gọi
> Lợi ích là phục vụ được nhiều request.

## Với mỗi chủ đề backend khi ôn, nên nêu được gì?
- [x] Vấn đề nó giải, cách dùng, lỗi hay gặp
- [ ] Định nghĩa trong tài liệu chính thức
- [ ] Lịch sử ra đời và người tạo ra
- [ ] Số phiên bản mới nhất hiện có
> Hiểu để dùng, không thuộc lòng.

## Khung thiết kế 45 phút bắt đầu bằng gì?
- [x] Yêu cầu và giả định
- [ ] Sơ đồ chi tiết các lớp
- [ ] Lựa chọn database và cache
- [ ] Danh sách công nghệ sẽ dùng
> Rồi ước lượng, API, kiến trúc.

## Trong phỏng vấn system design, nên trình bày theo hướng nào?
- [x] Từ tổng thể rồi xuống chi tiết
- [ ] Đi từ chi tiết bảng lên kiến trúc
- [ ] Kể mọi thành phần với độ sâu bằng nhau
- [ ] Chỉ đào sâu phần mình thích nhất
> Người nghe theo được mạch.

## Được hỏi "tải tăng 100 lần thì sao?", nên làm gì?
- [x] Chỉ ra thứ nghẽn trước và cách tiến hóa
- [ ] Thêm ngay server và shard database
- [ ] Khẳng định thiết kế đã chịu được
- [ ] Đổi toàn bộ sang microservices
> Gắn với nút cổ chai cụ thể.

## Lợi ích của ghi âm mock interview là gì?
- [x] Nghe lại thấy lan man, thiếu ý
- [ ] Nhớ được đúng câu trả lời mẫu
- [ ] Người phỏng vấn khỏi phải hỏi
- [ ] Luyện được giọng nói to hơn
> Tự đánh giá khách quan hơn.

## Mẫu tư duy chính của distributed systems là gì?
- [x] Mọi thứ có thể hỏng, trùng, chậm, lệch thứ tự
- [ ] Mọi thứ đúng một lần nếu cấu hình đúng
- [ ] Mạng tin cậy nếu cùng một region
- [ ] Đồng hồ các máy luôn khớp nhau
> Thiết kế để chịu được những điều đó.

## Outbox và idempotent consumer bổ sung nhau thế nào?
- [x] Outbox không mất event, consumer chịu trùng
- [ ] Cả hai đều chống mất event phía gửi
- [ ] Outbox thay được consumer idempotent
- [ ] Consumer chịu trùng thay được outbox
> Ghép lại thành "exactly-once" thực tế.

## Saga dùng khi nào?
- [x] Nghiệp vụ nhiều bước qua nhiều dịch vụ
- [ ] Một thao tác ghi trên một bảng duy nhất
- [ ] Cần khóa phân tán lâu dài
- [ ] Đọc dữ liệu từ nhiều service
> Không có transaction chung.

## Mỗi mẫu distributed khi ôn nên nhớ kèm gì?
- [x] Cái giá phải trả
- [ ] Tên thư viện phổ biến nhất
- [ ] Sơ đồ chuẩn trong sách
- [ ] Công ty nào đang áp dụng
> Không có giải pháp miễn phí.

## Với mỗi dịch vụ AWS khi ôn, nên trả lời ba điều gì?
- [x] Dùng làm gì, bảo mật chính, chi phí chính
- [ ] Tên đầy đủ, năm ra mắt, đối thủ
- [ ] Giá niêm yết, region, hạn mức
- [ ] Cách tạo từng bước trên giao diện console
> Đủ để ra quyết định.

## Retrospective nên dựa trên gì?
- [x] Bằng chứng về đầu ra thật
- [ ] Cảm giác đã học được nhiều hay ít
- [ ] Số bài đã mở trong ứng dụng
- [ ] Lời nhận xét chung của bạn bè
> Code, tài liệu, benchmark.

## Kiến thức "chắc" được hiểu là gì?
- [x] Giải thích được và đã áp dụng
- [ ] Đọc nhiều lần và thấy quen
- [ ] Nhớ được định nghĩa chuẩn
- [ ] Đã xem người khác làm mẫu
> Phân biệt với "biết" và "yếu".

## Mục tiêu 90 ngày nên có đặc điểm gì?
- [x] Ít, có đầu ra kiểm được
- [ ] Thật nhiều và càng tham vọng càng tốt
- [ ] Chung chung để dễ đạt được
- [ ] Theo công nghệ đang được nhắc nhiều
> Ba mục tiêu là đủ tập trung.

## Chọn mục tiêu tiếp theo nên dựa vào đâu?
- [x] Nhu cầu công việc và khoảng trống
- [ ] Danh sách công nghệ đang hot
- [ ] Thứ người khác đang học
- [ ] Chủ đề mình đã giỏi nhất
> Đầu tư vào chỗ tạo khác biệt.

## Đa số bài thiết kế nên chọn giải pháp nào trước?
- [x] Đơn giản nhất đáp ứng yêu cầu
- [ ] Kiến trúc lớn để khỏi làm lại
- [ ] Giải pháp dùng công nghệ mới nhất
- [ ] Phương án nhiều thành phần nhất
> Nêu rõ khi nào sẽ tiến hóa.

## RPO/RTO thuộc phần ôn nào?
- [x] Cloud và production
- [ ] Phần cơ sở dữ liệu quan hệ
- [ ] Phần ngôn ngữ C# và async
- [ ] Phần thuật toán phỏng vấn
> Gắn với backup và khôi phục.

## Một hệ nhỏ, đội hai người, cần giao nhanh. Kiến trúc khởi đầu hợp?
- [x] Monolith chia module rõ ranh giới
- [ ] Microservices theo từng bảng
- [ ] Một khối không chia ranh giới
- [ ] Serverless với hàng chục function
> Tách khi có lý do.

## Transaction dùng Repeatable Read vẫn để hai bên vi phạm quy tắc "ít nhất một người trực". Vì?
- [x] Write skew trên hai dòng khác nhau
- [ ] Phantom read trên cùng một dòng
- [ ] Dirty read dữ liệu chưa commit
- [ ] Deadlock giữa hai lệnh `SELECT`
> Cần Serializable hoặc khóa chung.

## Gọi thanh toán timeout. Bước đúng?
- [x] Tra trạng thái hoặc gửi lại cùng khóa
- [ ] Gửi yêu cầu mới với khóa mới
- [ ] Coi là thất bại và hủy đơn
- [ ] Coi là thành công và giao hàng
> Kết quả chưa rõ.

## Ôn lại bằng cách nào giữ lâu hơn đọc lại?
- [x] Tự gợi nhớ rồi mới đối chiếu
- [ ] Chép lại ghi chú thật đẹp
- [ ] Đọc lại nhiều lần liên tiếp
- [ ] Tô đậm các đoạn quan trọng
> Truy xuất chủ động.

## p95 tăng sau deploy, có trace. Đọc trace nhằm tìm?
- [x] Đoạn nào chiếm thêm thời gian
- [ ] Dòng log đầu tiên của request
- [ ] Số CPU của máy lúc deploy
- [ ] Danh sách file đã thay đổi
> So span trước và sau.

## Khi nào nên nói "tôi không chọn công nghệ này" trong phỏng vấn?
- [x] Khi nêu được lý do gắn với yêu cầu
- [ ] Khi chưa từng dùng công nghệ đó
- [ ] Khi người hỏi tỏ ra không thích
- [ ] Không bao giờ nên nói như vậy
> Từ chối có lý do là điểm cộng.

## Service gọi nhau đồng bộ thành chuỗi năm tầng. Điểm yếu?
- [x] Độ sẵn sàng và độ trễ cộng dồn
- [ ] Dữ liệu bị trùng ở mọi tầng
- [ ] Không thể ghi log theo request
- [ ] Mỗi service phải chung một database
> Chuỗi đồng bộ khuếch đại lỗi.

## Sau 6 tháng, muốn biết còn hổng gì. Cách trung thực?
- [x] Làm đề tổng không tài liệu rồi ghi chỗ kẹt
- [ ] Đọc lại toàn bộ ghi chú đã viết trước đó
- [ ] Đếm số tuần đã hoàn thành
- [ ] Xem lại các video đã học
> Quen mắt khác với làm được.
