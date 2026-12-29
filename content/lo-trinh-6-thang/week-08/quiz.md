---
title: Test tuần 8: System design căn bản
---

## Bước đầu của bài system design là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Chọn database và message broker
- [ ] Vẽ kiến trúc tổng thể của hệ thống
- [ ] Ước lượng số máy chủ cần thuê
> Sai yêu cầu thì thiết kế vô nghĩa.

## Yêu cầu nào là phi chức năng?
- [x] p95 dưới 200ms
- [ ] Người dùng tải được ảnh đã đăng
- [ ] Người dùng tìm mèo theo độ tuổi
- [ ] Admin duyệt đơn và gửi thông báo
> Phi chức năng mô tả chất lượng hệ thống.

## 8,64 triệu request một ngày xấp xỉ bao nhiêu RPS trung bình?
- [x] 100
- [ ] 10
- [ ] 1.000
- [ ] 360
> Một ngày có 86.400 giây.

## Modular monolith là gì?
- [x] Một đơn vị triển khai, bên trong chia module rõ ranh giới
- [ ] Nhiều service triển khai riêng dùng chung database
- [ ] Một codebase chung, module đọc bảng của nhau tùy ý
- [ ] Nhiều tiến trình cùng một máy, giao tiếp qua HTTP
> Giữ vận hành đơn giản mà vẫn tách trách nhiệm.

## Scale up khác scale out?
- [x] Scale up tăng cấu hình máy, scale out thêm máy
- [ ] Scale up thêm instance, scale out nâng cấu hình máy
- [ ] Scale up là thêm replica đọc, scale out là thêm index
- [ ] Scale up cho tầng API, scale out cho tầng database
> Scale up có trần phần cứng.

## Scale out tầng API cần điều kiện gì?
- [x] API không giữ trạng thái cục bộ
- [ ] Mỗi người dùng luôn vào cùng một instance
- [ ] Phiên đăng nhập được giữ trong RAM mỗi instance
- [ ] Mỗi instance có một database chứa dữ liệu riêng
> Request nào vào instance nào cũng được.

## Phân trang cursor hơn offset ở điểm nào?
- [x] Không phải bỏ qua nhiều dòng và ổn định khi có dữ liệu mới
- [ ] Nhảy thẳng tới trang bất kỳ dễ hơn hẳn
- [ ] Không cần index cho cột dùng để sắp xếp
- [ ] Cho biết chính xác tổng số trang còn lại
> Offset lớn vẫn phải đọc các dòng bị bỏ.

## Vì sao ước lượng tải?
- [x] Để chọn thiết kế đúng tầm và thấy nút thắt
- [ ] Để cam kết chính xác chi phí hạ tầng cả năm
- [ ] Để khỏi phải đo tải khi hệ thống đã chạy thật
- [ ] Để thiết kế sẵn cho quy mô gấp nghìn lần
> Chỉ cần đúng bậc độ lớn.

## Bước đầu tiên khi nhận một đề system design là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Chọn ngay database sẽ dùng cho hệ thống
- [ ] Vẽ sơ đồ microservices thật chi tiết
- [ ] Viết schema đầy đủ cho mọi bảng
> Thiết kế sai thường do trả lời sai câu hỏi.

## Vì sao cần ghi rõ giả định khi thiết kế?
- [x] Để người khác phản biện được
- [ ] Để giả định được coi là yêu cầu đã chốt
- [ ] Để sau này không phải xem lại thiết kế nữa
- [ ] Để thay cho việc hỏi người ra đề cho rõ
> Giả định sai được phát hiện sớm.

## Câu nào là non-functional requirement?
- [x] p95 gửi tin dưới 300 ms
- [ ] Người dùng gửi được tin nhắn cho trạm
- [ ] Quản trị viên xóa được tin nhắn vi phạm
- [ ] Người dùng xem được lịch sử trò chuyện
> NFR nói hệ thống làm tốt đến mức nào.

## "Hệ thống phải nhanh" chưa đạt yêu cầu vì sao?
- [x] Không có con số và cách đo
- [ ] Không nói hệ thống dùng công nghệ nào
- [ ] Không nêu tính năng nào cần phải có
- [ ] Tốc độ thuộc về functional requirement
> Cần ví dụ "p95 < 300 ms".

## Availability 99,9% cho phép downtime khoảng bao lâu mỗi năm?
- [x] Khoảng 8,8 giờ
- [ ] Khoảng 52 phút
- [ ] Khoảng 3,6 ngày
- [ ] Khoảng 43 phút
> 0,1% của một năm xấp xỉ 8,8 giờ.

## Có 864.000 request mỗi ngày thì QPS trung bình khoảng bao nhiêu?
- [x] 10
- [ ] 36
- [ ] 100
- [ ] 1
> Chia cho 86.400 giây.

## Vì sao ước lượng cần tính tải đỉnh?
- [x] Hệ thống phải chịu được lúc đông nhất
- [ ] Vì tải trung bình quyết định dung lượng lưu trữ cả năm
- [ ] Vì tải đỉnh bằng đúng ba lần trung bình ở mọi hệ
- [ ] Vì autoscale chỉ tính số liệu của lúc đỉnh
> Thường nhân trung bình 2-5 lần.

## Băng thông ra ước lượng bằng công thức nào?
- [x] QPS nhân kích thước phản hồi
- [ ] QPS nhân kích thước mỗi request gửi lên
- [ ] Số người dùng nhân dung lượng lưu trữ
- [ ] QPS nhân thời gian xử lý trung bình
> Lượng dữ liệu gửi đi mỗi giây.

## Ước lượng back-of-the-envelope cần đạt điều gì?
- [x] Đúng bậc độ lớn, giả định rõ
- [ ] Đúng tới hai chữ số, không cần ghi giả định
- [ ] Khớp với hóa đơn cloud trong sai số vài phần trăm
- [ ] Dựa trên kết quả load test toàn bộ hệ thống
> Dùng để ra quyết định, không để kế toán.

## Với mỗi truy vấn chính trong thiết kế data model, nên hỏi gì?
- [x] Index nào phục vụ và dữ liệu lớn thì sao
- [ ] Bảng nào nên được tạo ra trước tiên
- [ ] Truy vấn đó có cần transaction riêng không
- [ ] Cột nào nên để kiểu JSON cho linh hoạt
> Kiểm tra API và mô hình dữ liệu khớp nhau.

## Cái giá điển hình khi chuyển sang microservices là gì?
- [x] Lỗi mạng và dữ liệu phân tán phải xử lý
- [ ] Mất khả năng triển khai từng phần độc lập
- [ ] Không còn dùng được database quan hệ
- [ ] Các đội không còn làm việc song song được
> Thêm vận hành, quan sát, giao dịch phân tán.

## Lý do nào đủ tốt để tách một module thành service?
- [x] Nó cần scale khác hẳn phần còn lại
- [ ] Nó được nhiều module khác gọi rất thường xuyên
- [ ] Code của module đã quá lớn so với phần còn lại
- [ ] Module dùng chung nhiều bảng với module khác
> Chỉ tách khi có lý do cụ thể.

## Scale up khác scale out thế nào?
- [x] Scale up nâng máy, scale out thêm máy
- [ ] Scale up thêm máy, scale out nâng cấu hình
- [ ] Scale up thêm replica, scale out thêm index
- [ ] Scale up cho database, scale out cho cache
> Vertical và horizontal.

## Điều kiện quan trọng để API scale out là gì?
- [x] Instance không giữ state người dùng
- [ ] Load balancer bật sticky session
- [ ] Mỗi instance giữ cache riêng cho user
- [ ] Mọi instance đều chạy job định kỳ
> Stateless thì instance nào cũng phục vụ được.

## Hạn chế của scale up là gì?
- [x] Có trần và vẫn là điểm lỗi đơn
- [ ] Phải sửa code thành stateless mới làm được
- [ ] Phải thêm load balancer mới dùng được
- [ ] Dữ liệu trở thành eventual consistency
> Máy to đến mấy cũng có giới hạn.

## Read replica giúp được việc gì?
- [x] Chia bớt tải đọc cho database
- [ ] Chia bớt tải ghi của primary
- [ ] Thay cho backup khi xóa nhầm
- [ ] Cho dữ liệu đọc luôn mới nhất
> Replica có thể trễ so với primary.

## Trước khi quyết định scale, nên làm gì?
- [x] Xác định nút cổ chai bằng số đo
- [ ] Thêm instance API rồi đo lại
- [ ] Thêm Redis vào trước mọi truy vấn
- [ ] Lên kế hoạch chia shard từ sớm
> Scale sai chỗ chỉ tốn tiền.

## Sharding thường là lựa chọn ở giai đoạn nào?
- [x] Sau khi các cách đơn giản không còn đủ
- [ ] Ngay khi thiết kế để khỏi phải chuyển sau này
- [ ] Trước khi thử read replica và cache
- [ ] Khi bảng lớn nhất vượt vài trăm nghìn dòng
> Sharding phức tạp và khó đảo ngược.

## Trong bài thiết kế 45-60 phút, gặp chỗ chưa biết thì nên làm gì?
- [x] Ghi thành câu hỏi còn thiếu
- [ ] Tự đoán một con số rồi dùng như sự thật
- [ ] Bỏ phần đó ra khỏi phạm vi mà không nói
- [ ] Chuyển sang đào sâu phần khác cho hết giờ
> Trung thực và nêu giả định.

## Trong buổi thiết kế 45 phút, lỗi phổ biến nhất nên tránh là gì?
- [ ] Chừa vài phút cuối để nêu đánh đổi và việc để lại sau
- [x] Vẽ nhiều hộp mà chưa giải thích một request chạy ra sao
- [ ] Nói rõ giả định bên cạnh các con số ước lượng đã tính
- [ ] Dành vài phút đầu để hỏi phạm vi thay vì vẽ ngay lập tức
> Đi trọn một request từ đầu tới cuối cho thấy thiết kế hoạt động được.

## Thêm một lời gọi đồng bộ 150 ms vào API có ngân sách p95 300 ms đã chia hết. Nên làm gì?
- [ ] Tăng timeout của client để người dùng chịu chờ lâu hơn
- [ ] Cứ thêm vì p95 cho phép 5% request vượt ngân sách
- [ ] Bỏ bước kiểm tra quyền để lấy chỗ cho lời gọi mới
- [x] Đưa việc đó ra nền để nằm ngoài đường chính
> Ngân sách độ trễ giúp quyết định việc gì được nằm trong request.

## Ứng dụng nhỏ, database chạm trần CPU. Bước nên thử đầu tiên?
- [x] Tìm truy vấn tốn nhất rồi tối ưu và đánh index
- [ ] Tăng gấp mười số instance API đang phục vụ request
- [ ] Chia database thành nhiều shard theo mã người dùng
- [ ] Tách API thành microservices theo từng bảng dữ liệu
> Rẻ nhất và hiệu quả nhất trước, sharding là phương án cuối.

## Vì sao dùng `last_seq - last_read_seq` để tính chưa đọc đòi hỏi `seq` liền nhau?
- [ ] Phép trừ không chạy được trên cột kiểu số nguyên lớn
- [x] Một lỗ hổng sẽ làm số chưa đọc lớn hơn thực tế
- [ ] Khoá chính không cho phép hai số cách nhau quá một
- [ ] Client sẽ từ chối hiển thị tin có số thứ tự bị nhảy
> Vì vậy dùng bộ đếm trên hội thoại, không dùng `SEQUENCE`.

## Ước lượng cho thấy 12 lượt ghi mỗi giây. Kết luận nào hợp lý?
- [ ] Con số quá nhỏ nên phần ước lượng là vô ích
- [x] Một PostgreSQL thừa sức, chú ý phần khác
- [ ] Phải sharding ngay vì dữ liệu sẽ tăng hàng ngày
- [ ] Cần message broker để hấp thụ lượng ghi này
> Ước lượng có giá trị khi nó loại bỏ được những thứ không cần.

## Muốn hệ thống vẫn nhận đơn khi cổng thanh toán hỏng, cách nào phù hợp?
- [ ] Tăng timeout của request đặt đơn lên vài phút
- [ ] Đánh dấu đơn là đã trả tiền rồi đối soát cuối tháng
- [ ] Retry đồng bộ cho tới khi cổng thanh toán trả lời
- [x] Nhận đơn trước, thanh toán sau qua hàng đợi
> Đưa phụ thuộc kém sẵn sàng ra khỏi đường chính.

## Tách một module thành service riêng có lý do chính đáng khi nào?
- [ ] Đội muốn thử một framework mới đang được nhiều người nhắc
- [ ] Module đó gọi các module khác nhiều lần trong mỗi request
- [x] Nó cần scale hoặc triển khai khác hẳn phần còn lại
- [ ] Số file trong module đã vượt quá một trăm file mã nguồn
> Gọi nhau nhiều là lý do để giữ chung, không phải để tách.

## Yêu cầu ẩn nào hay bị bỏ sót khi thiết kế chat?
- [ ] Gửi được một tin nhắn từ người nhận nuôi tới trạm mèo
- [ ] Hiển thị được tin nhắn chữ trong khung hội thoại đang mở
- [x] Chặn người quấy rối và xử lý dữ liệu khi xoá tài khoản
- [ ] Xem lại được các tin đã trao đổi trước đó trong hội thoại
> Người ra đề hiếm khi tự nói ra lạm dụng, xoá dữ liệu và vận hành.

## Chat cần đẩy tin từ server xuống ngay. Lựa chọn hợp?
- [x] WebSocket
- [ ] Gửi email
- [ ] Hỏi lại mỗi phút
- [ ] HTTP cache
> Kết nối hai chiều.

## 3 thành phần song song, chỉ cần một sống, mỗi cái 90%, độc lập. Chung?
- [x] 99,9%
- [ ] 72,9%
- [ ] 270%
- [ ] 90%
> 1 − 0,1³.

## 100 ghi/giây trên một PostgreSQL bình thường. Đánh giá?
- [ ] Cần chuyển sang NoSQL
- [ ] Cần ít nhất năm primary
- [x] Nhẹ, chưa cần chia dữ liệu
- [ ] Quá tải, cần sharding ngay
> Ước lượng giúp khỏi lo thừa.

## Tin chưa đọc đếm bằng `COUNT(*)` mỗi lần mở danh sách. Khi dữ liệu lớn?
- [ ] Không dùng được cùng phân trang
- [x] Chậm dần, nên tính từ số thứ tự
- [ ] Sai số vì `COUNT` chỉ xấp xỉ
- [ ] Khóa bảng tin nhắn khi đếm
> `last_seq − last_read_seq`.

## Gọi đồng bộ A → B → C → D. Rủi ro chính?
- [ ] A phải biết mã nguồn của D
- [ ] D không trả được JSON cho A
- [ ] Mỗi tầng cần một database chung
- [x] Trễ cộng dồn và lỗi lan ngược
> Chuỗi càng dài càng mong manh.

## Modular monolith triển khai thế nào?
- [ ] Module được tải về lúc đang chạy
- [ ] Mỗi module một container và database
- [ ] Một module chạy trên mỗi máy chủ
- [x] Một đơn vị, bên trong chia module rõ
> Ranh giới trong mã, không qua mạng.

## Ghi ADR cho một quyết định cốt để?
- [ ] Liệt kê mọi tệp đã sửa
- [x] Người sau biết vì sao đã chọn
- [ ] Thay cho việc viết test
- [ ] Ngăn mọi thay đổi về sau
> Gồm bối cảnh, lựa chọn, hệ quả.

## Độ trễ liên lục địa 150 ms, mục tiêu p95 100 ms cho đọc. Hướng?
- [ ] Dùng HTTP/2 là tự khỏi độ trễ đường truyền
- [ ] Tăng số CPU của máy chủ đang đặt ở xa
- [x] Đưa bản đọc hoặc cache về gần người dùng
- [ ] Tối ưu câu SQL xuống còn dưới một mili giây
> Vật lý không tối ưu được bằng mã.
