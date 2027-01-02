---
title: Test tuần 2: Tiến hóa và gọi lại an toàn
---

## PR đổi trường `address` trong response từ luôn có thành có thể `null`. Người duyệt nên nói gì?
- [ ] An toàn: kiểu dữ liệu của trường vẫn giữ nguyên
- [ ] Phá vỡ: trường có `null` không khai được trong OpenAPI
- [ ] An toàn: nới lỏng điều kiện thì không bao giờ phá vỡ
- [x] Phá vỡ: bên gọi chưa từng phải xử lý `null` ở đó
> Response hứa ít hơn trước là phá vỡ. Nới lỏng chỉ an toàn ở phía request.

## Đội cần ngừng trả số căn cước trong response vì lý do bảo mật, và còn bên gọi đang đọc nó. Cách xử lý phù hợp?
- [ ] Giữ nguyên mãi vì hợp đồng không được phép thay đổi
- [ ] Đổi tên trường để bên gọi không tìm thấy nó nữa
- [x] Chấp nhận phá vỡ, báo trước ngắn và che giá trị trước
- [ ] Chỉ bỏ trong tài liệu còn response vẫn giữ như cũ
> Tương thích là giá trị mặc định, không phải tuyệt đối. Có lý do chính đáng thì rút ngắn kế hoạch, nhưng vẫn phải báo và có bước đệm.

## Hai bản server cùng chạy khi triển khai. Bản mới ghi trạng thái `on_hold` vào database chung, bản cũ đọc lỗi. Cách tránh?
- [ ] Triển khai tất cả các máy trong cùng một giây
- [x] Phát hành khả năng đọc trước, bật việc ghi sau
- [ ] Xóa các đơn `on_hold` trước khi triển khai
- [ ] Cho bản cũ bỏ qua mọi đơn mà nó không đọc được
> Hai bước: mọi máy hiểu được giá trị mới, rồi mới có máy tạo ra nó. Cách này cũng giúp quay lui an toàn.

## `/v1` và `/v2` khác nhau 3 endpoint trong 40. Cách tổ chức `/v2` hợp lý nhất?
- [ ] Chép cả 40 rồi sửa 3 để hai bản độc lập
- [ ] Chuyển hướng 37 endpoint kia về `/v1`
- [ ] Chỉ có 3 endpoint khác, còn lại dùng `/v1`
- [x] Đủ 40, trong đó 37 dùng chung hàm xử lý
> Bên gọi chỉ cần nhớ một phiên bản và `/v1` tắt được. Chép cả 40 thì mỗi lỗi phải sửa hai nơi.

## Response của `/v1` có `Sunset` tháng Sáu nhưng ba bên lớn nhất chưa bắt đầu chuyển vào tháng Năm. Việc hợp lý nhất?
- [ ] Âm thầm đổi `/v1` trả dữ liệu của `/v2`
- [ ] Tắt đúng hạn vì header đã báo đủ thời gian
- [ ] Bỏ luôn kế hoạch tắt để giữ quan hệ
- [x] Nói chuyện trực tiếp, hoãn một lần có ngày mới rõ ràng
> Header ít người đọc nên không coi là đã báo. Hoãn không có ngày mới thì lần sau không ai tin.

## Bên gọi gửi lại `POST` cùng khóa, server trả 409 cho lần phát lại dù thanh toán đã xong. Hậu quả?
- [ ] Khóa bị hủy nên lần gửi sau sẽ tạo thanh toán mới
- [ ] Không sao, vì 409 được coi là thành công
- [x] Bên gọi tưởng thất bại và thu tiền lại
- [ ] Server trừ tiền thêm một lần cho mỗi mã 409
> Bản phát lại phải cho **cùng** kết quả với bản gốc. 409 chỉ dành cho lúc bản đầu còn đang chạy.

## Bảng khóa idempotency chia phân vùng theo ngày. Một yêu cầu gửi lúc 23:59:58, gửi lại lúc 0:00:03. Nguy cơ?
- [ ] PostgreSQL chặn vì hai phân vùng khóa lẫn nhau
- [ ] Dòng đầu bị xóa ngay lúc nửa đêm
- [x] Hai dòng ở hai phân vùng nên không thấy trùng
- [ ] Khóa tự chuyển sang phân vùng ngày mới
> Ràng buộc duy nhất phải gồm cột chia phân vùng. Giữ thêm ràng buộc trên bảng nghiệp vụ làm lưới cuối.

## "Mỗi đơn chỉ thanh toán thành công một lần". Chỉ có khóa idempotency thì đã bảo đảm chưa?
- [ ] Rồi, vì mỗi khóa chỉ gây tác dụng một lần duy nhất
- [ ] Rồi, miễn là khóa được giữ lâu hơn 24 giờ
- [x] Chưa, hai khóa cho cùng đơn đều được nhận
- [ ] Chưa, trừ khi băm cả header vào dấu vân tay
> Khóa chống gửi lại, không biểu diễn quy tắc nghiệp vụ. Cần ràng buộc riêng, ví dụ chỉ mục duy nhất một phần theo đơn đã thanh toán.

## Dùng `lock_timeout` 2 giây khi chờ bản trùng, hết giờ thì trả 409. Cái này bảo vệ điều gì?
- [ ] Khóa khỏi bị dọn trong lúc đang được dùng
- [x] Kết nối database khỏi bị giữ lâu
- [ ] Dữ liệu khỏi bị hai bản trùng ghi đè lên nhau
- [ ] Bên gọi khỏi phải sinh khóa mới khi gửi lại
> Ràng buộc duy nhất đã lo phần đúng sai. Giới hạn chờ lo phần tài nguyên khi có loạt gửi trùng.

## Người làm việc nền có hạn giữ 1 phút nhưng việc chạy 5 phút. Cách đúng?
- [x] Gia hạn định kỳ trong lúc còn đang chạy
- [ ] Cho hai người cùng làm, lấy kết quả xong trước
- [ ] Bỏ hạn giữ để việc không bị lấy lại
- [ ] Đặt hạn giữ 24 giờ cho chắc chắn
> Hạn ngắn có gia hạn thì phát hiện chết nhanh mà không cướp việc đang chạy. 24 giờ nghĩa là việc kẹt cả ngày khi máy chết.

## 1.000 việc đang chạy, mỗi bên hỏi trạng thái mỗi giây. Đổi `Retry-After` từ 1 thành 10 giảm bao nhiêu lời gọi mỗi giây?
- [ ] 10
- [x] 900
- [ ] 100
- [ ] 990
> Từ 1.000 còn 100. Chỉ đúng nếu bên gọi tôn trọng header, nên vẫn cần giới hạn tốc độ.

## Tệp xuất có dữ liệu khách hàng, đặt ở `/files/123.csv`. Sửa gì trước tiên?
- [ ] Thêm `Retry-After` vào response của tệp
- [x] Kiểm quyền hoặc dùng liên kết có chữ ký hết hạn sớm
- [ ] Đổi tên tệp thành ngày giờ tạo để dễ tìm
- [ ] Nén tệp lại để giảm thời gian tải về máy
> Số tăng dần thì đổi 123 thành 124 là đọc được của người khác. Tên theo ngày giờ cũng đoán được.

## Endpoint lô 100 dòng được tính là **một** yêu cầu trong hạn mức. Hệ quả?
- [ ] Lô bị tách ra thành 100 yêu cầu riêng biệt
- [ ] Bên gọi bị chặn sớm hơn 100 lần so với gọi lẻ
- [x] Bên gọi dùng lô để vượt hạn mức thực tế
- [ ] Hạn mức của các bên khác bị trừ thay cho họ
> Chi phí thật tỉ lệ với số dòng nên hạn mức cũng phải tính theo dòng.

## Giới hạn tốc độ vô tình áp lên `/health`. Lúc tải cao chuyện gì xảy ra?
- [ ] Hạn mức của khách được tăng lên tạm thời
- [ ] Máy khỏe được nhận thêm nhiều yêu cầu hơn
- [ ] Không sao vì 429 được coi là máy còn sống
- [x] Bộ cân bằng tải loại máy khỏe vì nhận 429
> Máy bị loại dồn tải sang máy còn lại, và chúng lần lượt bị loại. Loại trừ đường dẫn kiểm tra sức khỏe khỏi bộ giới hạn.

## Thứ tự nào đúng cho một `POST` có khóa idempotency?
- [ ] Làm việc, giữ khóa, lưu kết quả, kiểm dữ liệu
- [ ] Kiểm dữ liệu, làm việc, giữ khóa, lưu kết quả
- [x] Kiểm dữ liệu, giữ khóa, làm việc, lưu kết quả
- [ ] Giữ khóa, kiểm dữ liệu, lưu kết quả, làm việc
> Kiểm trước để yêu cầu sai không đốt khóa. Làm việc trước khi giữ khóa thì hai bản trùng đều đã gây tác dụng.

## Bạn vừa bỏ trường trong `/v1` vì số liệu cho thấy **endpoint** đó còn 50 lượt mỗi ngày mà "chắc không ai đọc trường này". Điểm yếu của lập luận?
- [x] Số lượt gọi không cho biết bên gọi đọc trường nào
- [ ] 50 lượt mỗi ngày là quá nhiều để được phép thay đổi
- [ ] Trường trong response không bao giờ được phép bỏ
- [ ] Chỉ được bỏ trường khi endpoint còn 0 lượt gọi
> Việc đọc diễn ra ở phía họ. Phải hỏi, hoặc tắt thử trường đó trong khung giờ báo trước.
