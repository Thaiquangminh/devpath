---
title: Test tuần 8: System design căn bản
---

## Bước đầu của bài system design là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Chọn Kafka
- [ ] Vẽ 20 service
- [ ] Chọn ngôn ngữ
> Sai yêu cầu thì thiết kế vô nghĩa.

## Yêu cầu nào là phi chức năng?
- [x] p95 dưới 200ms
- [ ] Người dùng đăng ảnh
- [ ] Người dùng tìm mèo
- [ ] Admin duyệt đơn
> Phi chức năng mô tả chất lượng hệ thống.

## 8,64 triệu request một ngày xấp xỉ bao nhiêu RPS trung bình?
- [x] 100
- [ ] 10
- [ ] 1.000
- [ ] 10.000
> Một ngày có 86.400 giây.

## Modular monolith là gì?
- [x] Một đơn vị triển khai, bên trong chia module rõ ranh giới
- [ ] Nhiều service nhỏ
- [ ] Monolith không có tầng
- [ ] Chỉ frontend
> Giữ vận hành đơn giản mà vẫn tách trách nhiệm.

## Scale up khác scale out?
- [x] Scale up tăng cấu hình máy, scale out thêm máy
- [ ] Ngược lại
- [ ] Cả hai là thêm máy
- [ ] Scale out chỉ cho DB
> Scale up có trần phần cứng.

## Scale out tầng API cần điều kiện gì?
- [x] API không giữ trạng thái cục bộ
- [ ] Chỉ một instance
- [ ] Lưu session trong RAM
- [ ] Tắt health check
> Request nào vào instance nào cũng được.

## Phân trang cursor hơn offset ở điểm nào?
- [x] Không phải bỏ qua nhiều dòng và ổn định khi có dữ liệu mới
- [ ] Nhảy tới trang bất kỳ dễ hơn
- [ ] Không cần index
- [ ] Không cần ORDER BY
> Offset lớn vẫn phải đọc các dòng bị bỏ.

## Vì sao ước lượng tải?
- [x] Để chọn thiết kế đúng tầm và thấy nút thắt
- [ ] Để có số đẹp
- [ ] Để bỏ test
- [ ] Để chọn màu UI
> Chỉ cần đúng bậc độ lớn.

## Bước đầu tiên khi nhận một đề system design là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Chọn ngay database sẽ dùng cho hệ thống
- [ ] Vẽ sơ đồ microservices thật chi tiết
- [ ] Viết schema đầy đủ cho mọi bảng
> Thiết kế sai thường do trả lời sai câu hỏi.

## Vì sao cần ghi rõ giả định khi thiết kế?
- [x] Để người khác phản biện được
- [ ] Để khỏi phải hỏi lại về yêu cầu nữa
- [ ] Để giả định trở thành yêu cầu bắt buộc
- [ ] Để bỏ qua bước ước lượng tải phía sau
> Giả định sai được phát hiện sớm.

## Câu nào là non-functional requirement?
- [x] p95 gửi tin dưới 300 ms
- [ ] Người dùng gửi được tin nhắn cho nhau
- [ ] Quản trị viên xóa được bài đăng vi phạm
- [ ] Người dùng tải được ảnh đại diện lên
> NFR nói hệ thống làm tốt đến mức nào.

## "Hệ thống phải nhanh" chưa đạt yêu cầu vì sao?
- [x] Không có con số và cách đo
- [ ] Vì tốc độ không phải việc của backend
- [ ] Vì đó là functional requirement thuần túy
- [ ] Vì yêu cầu chỉ được viết bằng tiếng Anh
> Cần ví dụ "p95 < 300 ms".

## Availability 99,9% cho phép downtime khoảng bao lâu mỗi năm?
- [x] Khoảng 8,8 giờ
- [ ] Khoảng 52 phút đồng hồ
- [ ] Khoảng 3,6 ngày làm việc
- [ ] Khoảng 5 phút đồng hồ
> 0,1% của một năm xấp xỉ 8,8 giờ.

## Có 864.000 request mỗi ngày thì QPS trung bình khoảng bao nhiêu?
- [x] 10
- [ ] 100
- [ ] 1.000
- [ ] 10.000
> Chia cho 86.400 giây.

## Vì sao ước lượng cần tính tải đỉnh?
- [x] Hệ thống phải chịu được lúc đông nhất
- [ ] Vì tải đỉnh luôn nhỏ hơn tải trung bình
- [ ] Vì chỉ tải đỉnh mới được ghi vào log
- [ ] Vì dung lượng lưu trữ tính theo giây đỉnh
> Thường nhân trung bình 2-5 lần.

## Băng thông ra ước lượng bằng công thức nào?
- [x] QPS nhân kích thước phản hồi
- [ ] Số bảng nhân số index của mỗi bảng
- [ ] Số người dùng chia thời gian lưu trữ
- [ ] QPS chia cho số instance đang chạy
> Lượng dữ liệu gửi đi mỗi giây.

## Ước lượng back-of-the-envelope cần đạt điều gì?
- [x] Đúng bậc độ lớn, giả định rõ
- [ ] Chính xác tới từng byte dữ liệu
- [ ] Khớp tuyệt đối với hóa đơn cloud
- [ ] Dựa trên benchmark của toàn hệ thống
> Dùng để ra quyết định, không để kế toán.

## Với mỗi truy vấn chính trong thiết kế data model, nên hỏi gì?
- [x] Index nào phục vụ và dữ liệu lớn thì sao
- [ ] Bảng nào có tên ngắn nhất để đặt trước
- [ ] Truy vấn đó có viết được không cần WHERE
- [ ] Cột nào có thể đổi sang kiểu chuỗi
> Kiểm tra API và mô hình dữ liệu khớp nhau.

## Cái giá điển hình khi chuyển sang microservices là gì?
- [x] Lỗi mạng và dữ liệu phân tán phải xử lý
- [ ] Không thể triển khai riêng từng phần nữa
- [ ] Không còn dùng được database quan hệ nữa
- [ ] Code không thể chia cho nhiều đội làm
> Thêm vận hành, quan sát, giao dịch phân tán.

## Lý do nào đủ tốt để tách một module thành service?
- [x] Nó cần scale khác hẳn phần còn lại
- [ ] Microservices đang là xu hướng phổ biến
- [ ] File code của module đã dài hơn 200 dòng
- [ ] Đội muốn thử một framework mới nổi
> Chỉ tách khi có lý do cụ thể.

## Scale up khác scale out thế nào?
- [x] Scale up nâng máy, scale out thêm máy
- [ ] Scale up thêm máy, scale out nâng cấu hình
- [ ] Scale up cho database, scale out cho giao diện
- [ ] Scale up tăng người dùng, scale out tăng đội
> Vertical và horizontal.

## Điều kiện quan trọng để API scale out là gì?
- [x] Instance không giữ state người dùng
- [ ] Mỗi instance có một database riêng biệt
- [ ] Mọi request phải vào đúng một instance
- [ ] Server phải lưu phiên đăng nhập trong RAM
> Stateless thì instance nào cũng phục vụ được.

## Hạn chế của scale up là gì?
- [x] Có trần và vẫn là điểm lỗi đơn
- [ ] Bắt buộc viết lại toàn bộ mã nguồn
- [ ] Cần thêm load balancer mới chạy được
- [ ] Làm mọi dữ liệu thành eventual consistency
> Máy to đến mấy cũng có giới hạn.

## Read replica giúp được việc gì?
- [x] Chia bớt tải đọc cho database
- [ ] Tăng tốc độ ghi của primary lên gấp đôi
- [ ] Thay thế hoàn toàn cho việc backup
- [ ] Đảm bảo dữ liệu đọc luôn mới tuyệt đối
> Replica có thể trễ so với primary.

## Trước khi quyết định scale, nên làm gì?
- [x] Xác định nút cổ chai bằng số đo
- [ ] Thêm ngay thật nhiều instance ứng dụng
- [ ] Chia database thành nhiều shard sẵn
- [ ] Đổi toàn bộ ngôn ngữ lập trình đang dùng
> Scale sai chỗ chỉ tốn tiền.

## Sharding thường là lựa chọn ở giai đoạn nào?
- [x] Sau khi các cách đơn giản không còn đủ
- [ ] Ngay từ ngày đầu của mọi dự án nhỏ
- [ ] Trước khi thử thêm index cho truy vấn
- [ ] Khi chỉ có vài nghìn dòng trong bảng
> Sharding phức tạp và khó đảo ngược.

## Trong bài thiết kế 45-60 phút, gặp chỗ chưa biết thì nên làm gì?
- [x] Ghi thành câu hỏi còn thiếu
- [ ] Bịa một con số rồi coi như đã chắc
- [ ] Bỏ qua phần đó và không nhắc lại nữa
- [ ] Dừng toàn bộ bài cho tới khi tra được
> Trung thực và nêu giả định.
