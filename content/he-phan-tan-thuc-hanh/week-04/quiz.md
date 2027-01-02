---
title: Test tuần 4: Vận hành và dự án cuối
---

## Cảnh báo tốt nhất cho hàng đợi tồn đọng dựa trên gì?
- [x] Tuổi của thông điệp cũ nhất
- [ ] Số thông điệp đang chờ
- [ ] Số thông điệp đến mỗi giây
- [ ] Thời gian xử lý trung bình
> Tuổi cho biết người dùng đang chờ bao lâu, không phụ thuộc tốc độ xử lý. 10.000 tin có thể là 2 giây hoặc 2 giờ.

## Dùng outbox thì ngữ cảnh trace nên lưu ở đâu?
- [x] Trong một cột của bảng outbox
- [ ] Trong header lúc bộ gửi gọi broker
- [ ] Trong `Activity.Current` của bộ gửi
- [ ] Trong log của request gốc
> Lúc bộ gửi chạy thì request gốc đã kết thúc, `Activity.Current` là của bộ gửi. Header là chỗ đặt **sau khi** đọc lại từ bảng.

## Thay đổi nào an toàn cho sự kiện đang dùng?
- [x] Thêm trường tùy chọn có giá trị mặc định
- [ ] Đổi kiểu số nguyên sang số thập phân
- [ ] Bỏ một trường không thấy ai dùng
- [ ] Biến một trường tùy chọn thành bắt buộc
> Bên nhận cũ bỏ qua trường lạ, bên nhận mới có mặc định cho sự kiện cũ. "Không thấy ai dùng" là đoán, phải đo.

## Muốn nâng bên gửi trước bên nhận thì cần loại tương thích nào?
- [x] Xuôi: mã cũ đọc được dữ liệu mới
- [ ] Ngược: mã mới đọc được dữ liệu cũ
- [ ] Ngược: mã cũ đọc được dữ liệu mới
- [ ] Xuôi: mã mới đọc được dữ liệu cũ
> Bên nhận còn mã cũ phải hiểu sự kiện mới. Tương thích ngược dành cho khi nâng **bên nhận** trước.

## Token bucket sức chứa 20, nạp 5 mỗi giây cho phép điều gì?
- [x] Bùng tối đa 20 rồi trung bình 5 mỗi giây
- [ ] Trung bình 20 mỗi giây, bùng thêm 5
- [ ] Tối đa 5 mỗi giây, thừa thì xếp hàng 20
- [ ] Tối đa 25 trong mọi khoảng một giây
> Sức chứa là mức bùng, tốc độ nạp là mức dài hạn. Giữ đều 5 mỗi giây và xếp hàng phần thừa là leaky bucket.

## Nhược điểm của cửa sổ cố định là gì?
- [x] Cho lọt gần gấp đôi quanh ranh giới hai cửa sổ
- [ ] Phải lưu thời điểm của từng request trong cửa sổ
- [ ] Request bị từ chối vẫn làm dài thêm cửa sổ
- [ ] Hai máy không thể dùng chung một bộ đếm
> Dồn cuối cửa sổ này và đầu cửa sổ sau. Lưu thời điểm từng request là nhược điểm của nhật ký trượt.

## Vì sao phụ thuộc bị treo thường khó xử lý hơn bị chết hẳn?
- [x] Kết nối vẫn mở nên phải chờ tới hết giờ
- [ ] Breaker không đếm được lỗi do treo
- [ ] Không thử lại được khi phụ thuộc treo
- [ ] Health check không phát hiện được nó
> Chết hẳn thì bị từ chối ngay, lỗi nhanh. Treo thì giữ luồng và kết nối tới hết timeout; hết giờ rồi thì breaker vẫn đếm là lỗi.

## Đối soát định kỳ bắt được lỗi nào mà giám sát hàng đợi không thấy?
- [x] Sự kiện chưa từng được tạo ra
- [ ] Sự kiện nằm trong hàng đợi lỗi
- [ ] Sự kiện bị xử lý quá chậm
- [ ] Sự kiện kẹt trong outbox
> So dữ liệu hai bên mới thấy phần bị thiếu. Ba trường hợp kia đều có chỉ số riêng để cảnh báo.

## Muốn biết người dùng chờ thật bao lâu từ lúc đặt tới lúc xong. Đo?
- [x] Thời gian từ lúc tạo tới lúc hoàn tất
- [ ] Tổng thời gian xử lý ở mọi consumer
- [ ] Thời gian API trả lời lúc đặt
- [ ] Tuổi thông điệp cũ nhất trong hàng

> Gồm cả lúc nằm chờ giữa các bước. Cộng thời gian xử lý thì thiếu phần chờ; tuổi tin cũ nhất chỉ nói về một hàng đợi.

## Một lô 100 thông điệp từ 100 trace. Dùng?
- [x] Span link
- [ ] Một span cha có 100 con
- [ ] Baggage
- [ ] Trace của tin đầu lô

> Một span, nhiều nguồn. Baggage mang dữ liệu đi theo **một** trace, không nối các trace với nhau.

## Đổi `price` từ số sang chuỗi. Đánh giá?
- [x] Phá vỡ, cần phiên bản mới
- [ ] An toàn nếu nâng bên nhận trước
- [ ] An toàn vì JSON không có kiểu
- [ ] Chỉ cần báo trước các đội

> Đổi kiểu thì mã cũ không đọc được sự kiện mới. Nâng bên nhận trước thì nó lại phải đọc được **cả hai** kiểu; JSON có phân biệt số và chuỗi.

## Sự kiện "béo" chứa cả địa chỉ, số điện thoại. Rủi ro?
- [x] Lộ dữ liệu cá nhân ra nhiều nơi
- [ ] Dữ liệu trong sự kiện có thể đã cũ
- [ ] Bên nhận phải gọi lại để lấy thêm
- [ ] Bên nhận không phát hiện được tin trùng

> Đưa đủ dùng thôi. Dữ liệu cũ đi cũng là nhược điểm, nhưng với địa chỉ và số điện thoại thì lộ ra nhiều nơi mới đáng ngại nhất.

## Cần đầu ra đều đặn tới đối tác chỉ chịu 5 lời gọi mỗi giây. Thuật toán?
- [x] Leaky bucket
- [ ] Token bucket sức chứa 20
- [ ] Cửa sổ trượt
- [ ] Giới hạn 5 việc đồng thời

> Đầu ra đều. Token bucket cho bùng cả loạt; 5 việc **đồng thời** mà mỗi việc 100 ms là 50 lời gọi mỗi giây.

## 100/phút, cửa sổ cố định. Khách gửi 100 ở giây 59 và 100 ở giây 61. Kết quả?
- [x] Cả 200 đều lọt
- [ ] 100 lọt, 100 bị chặn
- [ ] 100 lọt, 100 phải chờ
- [ ] 102 lọt

> Hai cửa sổ khác nhau nên bộ đếm đã về 0. Cửa sổ trượt mới chặn được loạt thứ hai.

## Redis giới hạn tốc độ hỏng, API đọc danh mục công khai nên?
- [x] Cho qua kèm giới hạn cục bộ
- [ ] Chặn, giống endpoint đăng nhập
- [ ] Cho qua, không cần giới hạn nào
- [ ] Trả 503 cho tới khi Redis lên

> Khác với đăng nhập hay SMS: chặn nhầm ở đây hại nhiều hơn cho qua. Vẫn cần một giới hạn trong từng máy để khỏi bị dội.

## Kịch bản nào thường khó hơn cho ứng dụng?
- [x] Phụ thuộc treo, không trả lời
- [ ] Phụ thuộc trả 500 ngay
- [ ] Phụ thuộc bị tắt hẳn
- [ ] Phụ thuộc trả 429 liên tục

> Phải chờ hết giờ, giữ tài nguyên. Ba loại kia đều có câu trả lời nhanh nên xử lý được ngay.

## Giới hạn đồng thời thích ứng giống cơ chế nào?
- [x] Kiểm soát tắc nghẽn của TCP
- [ ] Backoff kèm jitter khi thử lại
- [ ] Nạp token đều trong token bucket
- [ ] Ba trạng thái của circuit breaker

> Chậm thì giảm, ổn thì tăng dần. Token bucket có tốc độ cố định; breaker chỉ đóng hoặc mở chứ không dò mức.

## Production, lần đầu làm thí nghiệm hỏng. Phạm vi nên?
- [x] Phần nhỏ, có người theo dõi
- [ ] Toàn bộ, trong thời gian rất ngắn
- [ ] Phần nhỏ, ban đêm cho ít người dùng
- [ ] Một vùng trọn vẹn, có báo trước

> Giới hạn thiệt hại. Ban đêm ít người dùng nhưng cũng ít người trực, có gì sai thì phát hiện muộn.

## Sau thí nghiệm gửi trùng thông điệp, bằng chứng đạt là?
- [x] Số liệu như khi chỉ gửi một lần
- [ ] Consumer ghi log đã bỏ qua tin trùng
- [ ] Hàng đợi trống và không có tin lỗi
- [ ] Bảng inbox có đúng một dòng

> Kiểm dữ liệu, không chỉ máy. Inbox có một dòng mà ghi khác transaction thì tiền vẫn có thể trừ hai lần.

## Đối soát chạy mỗi đêm thấy 3 đơn thiếu vận đơn. Ý nghĩa?
- [x] Có đường mất việc mà giám sát bỏ sót
- [ ] Bình thường, vì tỉ lệ rất nhỏ
- [ ] Vận đơn đang trễ, đêm sau sẽ đủ
- [ ] Consumer tạo vận đơn đang chậm

> Lưới an toàn cuối. Phải tìm nguyên nhân: chậm thì tuổi hàng đợi đã báo, còn đây là việc không ai biết đã mất.

## Trace đẹp, log đủ, nhưng không ai biết đơn nào kẹt. Thiếu loại kiểm tra nào?
- [x] Đối soát trạng thái theo nghiệp vụ
- [ ] Tăng tỉ lệ lấy mẫu trace của mọi service
- [ ] Ghi thêm log ở mức Debug
- [ ] Thêm biểu đồ CPU cho worker
> Trace cho thấy việc đã chạy; đối soát tìm việc đã không chạy.

## Đổi kiểu trường rồi rollback bên gửi. Vì sao bên nhận vẫn có thể lỗi?
- [x] Tin kiểu mới còn nằm trong hàng đợi
- [ ] Rollback làm broker mất mọi tin cũ
- [ ] Bên nhận tự đổi kiểu vĩnh viễn
- [ ] Consumer group bị xóa khi rollback
> Thông điệp sống lâu hơn bản code đã gửi nó.

## Muốn giới hạn chính xác toàn cụm 100/giây. Cái giá?
- [x] Mỗi request phải hỏi một kho chung
- [ ] Cả cụm chỉ được chạy một máy ứng dụng
- [ ] Không còn trả được mã 429
- [ ] Bộ đếm phải đặt ở trình duyệt
> Chính xác đổi lấy độ trễ và thêm điểm phụ thuộc.

## Phụ thuộc chậm làm luồng cạn. Cơ chế nào giới hạn thiệt hại trực tiếp nhất?
- [x] Trần số lời gọi đồng thời tới nó
- [ ] Thử lại nhiều lần hơn mỗi khi thấy chậm
- [ ] Tăng timeout cho đủ chờ nó
- [ ] Ghi log mỗi lời gọi chậm
> Bulkhead giữ phần còn lại của hệ sống.

## Vì sao kỳ vọng phải viết trước khi chạy thí nghiệm?
- [x] Để không diễn giải theo kết quả đã thấy
- [ ] Để công cụ biết lỗi nào cần gây ra
- [ ] Để khỏi phải đưa hệ thống về trạng thái cũ
- [ ] Để thí nghiệm chạy được tự động
> Viết sau thì hành vi nào cũng "đúng như dự đoán".

## Consumer chậm, producer nhanh. Ai nên được báo giảm tốc?
- [x] Bên gửi, qua áp lực ngược hoặc giới hạn
- [ ] Broker, bằng cách tự xóa bớt các tin cũ nhất
- [ ] Database, bằng cách tắt ghi log
- [ ] Người dùng cuối, bằng trang bảo trì
> Không giảm đầu vào hay tăng năng lực thì tồn đọng cứ lớn.

## Sự kiện chứa thông tin cá nhân nằm trong topic lưu 30 ngày. Cần tính gì?
- [x] Yêu cầu xóa dữ liệu và ai được đọc
- [ ] Kafka tự ẩn trường cá nhân khi đọc
- [ ] Dữ liệu trong topic không tính là lưu trữ
- [ ] Chỉ database mới cần chính sách xóa
> Topic cũng là nơi lưu dữ liệu.

## Khách lớn và khách nhỏ chung hàng đợi. Chỉ số nào cho thấy đang bất công?
- [x] Thời gian chờ tính riêng theo khách
- [ ] Tổng số việc hệ thống xử lý mỗi giây
- [ ] Kích thước đĩa của broker
- [ ] Số lần khởi động lại worker
> Trung bình chung che mất việc khách nhỏ chờ rất lâu.
