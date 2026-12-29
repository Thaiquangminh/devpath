---
title: Test tuần 3: Từ mô hình tới ứng dụng chạy được
---

## Repository nên có những gì?
- [x] Lấy và lưu trọn một aggregate
- [ ] Mỗi bảng có đủ thêm, sửa, xóa, tìm
- [ ] Cập nhật được từng cột cho nhanh
- [ ] Phương thức riêng cho từng màn hình
> Cập nhật từng cột là đường vòng qua quy tắc của domain. Mỗi bảng một repository là cách quen thuộc nhưng bỏ mất ranh giới aggregate.

## Xung đột phiên bản khi lưu thì nên làm gì?
- [x] Nạp lại và chạy lại cả use case, hoặc báo người dùng
- [ ] Lấy phiên bản mới nhất gắn vào dữ liệu đang có rồi lưu
- [ ] Bỏ qua, vì người lưu trước đã làm đúng việc đó
- [ ] Thử lại đúng câu `UPDATE` thêm vài lần có giãn cách
> Quy tắc phải được kiểm tra trên trạng thái mới. Gắn phiên bản mới vào dữ liệu cũ là ghi đè; câu `UPDATE` cũ thì không bao giờ khớp.

## Quy tắc "chưa kiểm tra nhà thì không duyệt" nằm ở đâu?
- [x] Trong aggregate
- [ ] Trong controller
- [ ] Trong validator
- [ ] Trong giao diện
> Use case có thể được gọi từ nơi khác ngoài API. Validator hợp để kiểm hình thức, còn đây là quy tắc trên trạng thái hồ sơ.

## Vì sao trả mã lỗi ổn định kèm câu chữ?
- [x] Giao diện xử lý theo mã, câu chữ đổi thoải mái
- [ ] Mã giúp server xử lý nhanh hơn câu chữ dài
- [ ] Người dùng đọc mã để báo cho bộ phận hỗ trợ
- [ ] Mã thay được cho mã trạng thái HTTP
> So sánh câu chữ sẽ vỡ khi sửa nội dung. Mã lỗi bổ sung cho mã HTTP chứ không thay thế.

## Hai module gọi trực tiếp lẫn nhau cho thấy điều gì?
- [x] Có vòng phụ thuộc, nên đổi một chiều sang sự kiện hoặc gộp lại
- [ ] Hai module phối hợp tốt, chỉ cần thêm interface ở giữa
- [ ] Thiếu cache, nên giữ kết quả lại để bớt gọi qua lại
- [ ] Hai module nên tách thành service để cắt vòng
> Vòng phụ thuộc nghĩa là ranh giới chưa đúng. Tách thành service biến vòng trong tiến trình thành vòng qua mạng.

## Bản sao dữ liệu giữa các module cần có gì?
- [x] Cách dựng lại từ đầu
- [ ] Khóa ngoại tới bảng gốc
- [ ] Quyền ghi cho cả hai bên
- [ ] Đủ mọi cột như bảng gốc
> Mất một sự kiện mà không dựng lại được thì sai mãi mãi. Khóa ngoại sang schema khác lại buộc hai module vào nhau.

## Màn hình danh sách nên lấy dữ liệu thế nào?
- [x] Truy vấn SQL trả DTO, không qua aggregate
- [ ] Nạp từng aggregate rồi ánh xạ sang DTO
- [ ] Gọi repository rồi lọc trong bộ nhớ
- [ ] Truy vấn SQL trả về entity để dùng lại
> Đọc không đổi gì nên không cần domain. Trả entity từ đường đọc khiến người ta sửa rồi lưu nhầm.

## Hiện nút theo quy tắc nghiệp vụ bằng cách nào để không lệch?
- [x] Server trả danh sách hành động được phép, tính từ domain
- [ ] Giao diện tự tính theo trạng thái và vai trò của người dùng
- [ ] Server trả trạng thái, giao diện có bảng tra hành động
- [ ] Hiện hết các nút, bấm vào không được thì báo lỗi
> Quy tắc chỉ nên nằm một chỗ. Bảng tra ở giao diện vẫn là một bản chép của quy tắc.

## Hai lệnh duyệt đọc cùng `version = 4`. Sau lệnh đầu lưu xong, lệnh sau cập nhật mấy dòng?
- [x] 0 dòng
- [ ] 1 dòng, ghi đè lệnh đầu
- [ ] 1 dòng, thành `version = 6`
- [ ] Báo lỗi trùng khóa chính
> Phiên bản đã thành 5 nên điều kiện không khớp. Không có lỗi nào được ném ra, nên mã phải tự kiểm số dòng.

## Ghi trạng thái xong rồi mới ghi outbox ở transaction thứ hai, tiến trình chết giữa chừng. Kết quả?
- [x] Đã duyệt mà không ai được báo
- [ ] Hồ sơ trở về trạng thái chưa duyệt
- [ ] Sự kiện được phát hai lần khi chạy lại
- [ ] Outbox tự bổ sung khi khởi động lại
> Vì vậy phải ghi cùng một transaction. Transaction đầu đã commit nên không tự hoàn tác.

## Use case gọi cổng thanh toán khi transaction đang mở rồi commit lỗi. Vấn đề?
- [x] Tiền đã trừ mà dữ liệu không ghi
- [ ] Cổng thanh toán tự hoàn tiền khi commit lỗi
- [ ] Transaction bị khóa tới khi khách trả lại
- [ ] Dữ liệu được ghi mà tiền thì chưa trừ
> Lời gọi ngoài không hoàn tác theo database. Cổng thanh toán không biết gì về transaction của bạn.

## Request thiếu `catId` nên trả mã nào?
- [x] 400
- [ ] 404
- [ ] 409
- [ ] 500
> Sai hình thức được chặn ở biên. 404 là có id mà không tìm thấy; 409 là xung đột trạng thái.

## Consumer nhận lại một lệnh từ hàng đợi. Chống làm hai lần bằng gì?
- [x] Lưu mã thông điệp cùng transaction
- [ ] Lưu mã thông điệp trước khi xử lý
- [ ] Xác nhận với hàng đợi trước khi xử lý
- [ ] So nội dung với thông điệp gần nhất
> Khóa và thay đổi cùng thành công hoặc cùng không. Xác nhận trước thì không trùng nhưng sập giữa chừng là mất việc.

## Adoptions cần tên mèo để hiện 10.000 dòng có lọc và sắp xếp. Cách hợp?
- [x] Giữ bản sao trong schema của mình
- [ ] Gọi `ICareApi` theo lô 10.000 id
- [ ] `JOIN` sang bảng mèo của Care
- [ ] Lưu đệm tên mèo trong bộ nhớ
> Cần lọc và sắp xếp nhiều thì giữ bản sao. Gọi theo lô hợp khi hiện một trang; lọc và sắp theo tên thì phải có sẵn dữ liệu.

## Người vừa duyệt tải lại trang vẫn thấy “Đang chờ” do bảng đọc trễ. Xử lý nhẹ nhất?
- [x] Cập nhật giao diện theo phản hồi ghi
- [ ] Cập nhật bảng đọc trong transaction ghi
- [ ] Cho màn hình này đọc từ aggregate
- [ ] Tự tải lại trang sau năm giây
> Người vừa sửa thấy ngay kết quả của mình. Cập nhật chung transaction cũng đúng nhưng làm mọi lượt ghi nặng thêm.

## Sự kiện cần thêm trường “ngày hẹn đón”. Cách đổi an toàn?
- [x] Thêm trường tùy chọn
- [ ] Đổi tên một trường cũ đang ít dùng
- [ ] Thêm trường bắt buộc ngay từ đầu
- [ ] Đổi kiểu trường ngày đang có sẵn
> Người nghe cũ bỏ qua trường lạ. Trường bắt buộc làm hỏng việc đọc các sự kiện cũ còn trong hàng đợi.

## Repository có 14 phương thức `GetBy...` cho các màn hình. Góp ý?
- [x] Chuyển truy vấn đọc ra khỏi repository
- [ ] Tách làm hai repository cho dễ đọc
- [ ] Gộp thành một `GetBy` nhận nhiều tham số
- [ ] Trả `IQueryable` để khỏi thêm phương thức
> Repository của aggregate nên nhỏ. `IQueryable` làm repository ngắn lại nhưng đẩy truy vấn ra khắp nơi.

## Care hỏng, việc duyệt cần biết mèo có khỏe không. Ai quyết định chặn hay cho qua?
- [x] Người nghiệp vụ, rồi mã làm theo
- [ ] Lập trình viên của module Adoptions
- [ ] Đội Care, vì dữ liệu là của họ
- [ ] Người trực sự cố lúc đó tự chọn
> Đó là đánh đổi nghiệp vụ, không phải kỹ thuật. Cho qua hay chặn đều chạy được về kỹ thuật, khác nhau ở rủi ro cho con mèo.

## Phân trang theo `(created_at, id)` cần thêm `id` để làm gì?
- [x] Phân biệt các dòng cùng thời điểm
- [ ] Để dùng được khóa chính làm index
- [ ] Để đếm được tổng số trang nhanh hơn
- [ ] Để sắp đúng theo thứ tự đã tạo
> Mốc phải là duy nhất, nếu không sẽ sót hoặc lặp. `created_at` đã lo thứ tự thời gian; `id` chỉ dùng khi bằng nhau.

## Endpoint ghi của module hỗ trợ chỉ có service và SQL, không aggregate. Chấp nhận được không?
- [x] Được, nếu nó ít quy tắc
- [ ] Không, vì ghi thì phải qua aggregate
- [ ] Không, vì các module phải cùng cấu trúc
- [ ] Được, nếu bảng có dưới mười cột
> Mỗi module chọn cách phù hợp. Số cột không nói lên số quy tắc cần bảo vệ.
