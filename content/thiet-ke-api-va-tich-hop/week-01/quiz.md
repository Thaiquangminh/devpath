---
title: Test tuần 1: Hợp đồng REST
---

## Đối tác hỏi: "Gọi `POST /orders` bị hết giờ, em gọi lại được không?". API chưa có khóa idempotency. Trả lời trung thực nhất?
- [ ] Được, vì POST hết giờ nghĩa là chưa tạo đơn nào
- [ ] Được, vì server tự nhận ra hai đơn giống nhau
- [ ] Không bao giờ được gọi lại một POST đã hết giờ
- [x] Có thể tạo hai đơn; hãy tra đơn trước khi gọi lại
> Hết giờ là không biết, không phải là thất bại. Tra rồi gọi lại cũng còn khe hở nên về lâu dài vẫn cần khóa idempotency.

## Response chi tiết đơn có `"total": 19.99`. Hai vấn đề của cách biểu diễn này là gì?
- [x] Số thực làm tròn được và thiếu loại tiền
- [ ] Dấu chấm không hợp lệ và thiếu dấu phẩy
- [ ] Quá ngắn và không sắp xếp được
- [ ] JSON không có số lẻ và thiếu đơn vị
> Dùng số nguyên theo đơn vị nhỏ nhất kèm `currency`. JSON cho phép số lẻ, nhưng bên đọc thường đưa vào kiểu `double`.

## API có 30 endpoint, mỗi nơi tự viết `BadRequest(new { error = … })`. Bước sửa hiệu quả nhất?
- [ ] Viết tài liệu mô tả cả 30 dạng lỗi
- [ ] Thêm `traceId` vào từng chỗ trả lỗi
- [x] Chuyển lỗi thành HTTP ở một nơi duy nhất
- [ ] Đổi hết sang 500 để bên gọi xử lý chung
> Một bộ xử lý chung cho ra một định dạng và không ai quên được. Tài liệu cho 30 dạng chỉ hợp thức hóa vấn đề.

## Hệ thống trả 503 kèm `Retry-After: 5`. Bên gọi có 1.000 máy, tất cả chờ đúng 5 giây. Nên thêm gì?
- [x] Một khoảng chờ ngẫu nhiên cộng thêm
- [ ] Một header `Retry-After` dài gấp đôi
- [ ] Một lần gọi kiểm tra trước khi thử lại
- [ ] Một khóa chung để chỉ một máy được thử
> Cả nghìn máy quay lại cùng lúc là một đỉnh mới. Gọi kiểm tra trước cũng tạo thêm đúng nghìn lời gọi.

## Chọn mã trạng thái cho "mã giảm giá đã hết lượt dùng" để bên gọi phản ứng đúng?
- [ ] 503 vì có thể sau này có thêm lượt
- [ ] 404 vì không còn mã giảm giá nữa
- [ ] 200 kèm `"applied": false`
- [x] 409 kèm mã `coupon_exhausted`
> Yêu cầu đúng dạng nhưng xung đột với trạng thái hiện tại. 503 sẽ khiến thư viện thử lại vô ích.

## Trang quản trị nội bộ có 800 nhân viên, người dùng cần nhảy tới trang 7. Cách phân trang hợp lý?
- [ ] Tải cả danh sách rồi cuộn
- [ ] Con trỏ có chữ ký HMAC
- [x] Số trang với `OFFSET`
- [ ] Chỉ cho tìm, không phân trang
> Bảng nhỏ nên `OFFSET` không đáng kể, và con trỏ không nhảy trang được. Chọn công cụ theo quy mô, không theo mốt.

## Endpoint trả 20 đơn, rồi C# lọc bỏ đơn mà người dùng không có quyền xem. Lỗi nào xuất hiện?
- [ ] Người dùng thấy được đơn của người khác ở trang sau
- [ ] Con trỏ luôn bị từ chối vì chữ ký không khớp
- [x] Trang thiếu dòng, có khi rỗng dù vẫn còn dữ liệu
- [ ] Truy vấn chậm dần theo độ sâu của trang được đọc
> Quyền không bị lộ nhưng giao diện tưởng đã hết. Đưa điều kiện quyền vào SQL.

## Con trỏ gồm giá trị sắp xếp, khóa chính và bộ lọc lúc phát. Giữ bộ lọc trong đó để làm gì?
- [ ] Khỏi phải gửi bộ lọc vào câu SQL
- [ ] Giúp PostgreSQL chọn đúng chỉ mục
- [ ] Để con trỏ tự hết hạn theo bộ lọc
- [x] Phát hiện bên gọi đổi bộ lọc giữa chừng
> Đổi lọc giữa chừng cho ra danh sách chắp vá. Báo 400 thì người viết phát hiện ngay khi thử.

## Hai phiên bản API chạy sau bộ cân bằng tải, mỗi máy tự sinh khóa ký con trỏ lúc khởi động. Triệu chứng?
- [ ] Trang sau luôn trả lại dữ liệu trang đầu
- [ ] Mọi trang đều chậm gấp đôi bình thường
- [ ] Người dùng bị đăng xuất sau mỗi trang
- [x] Chuyển trang lúc được lúc báo 400
> Con trỏ do máy này ký, máy kia không nhận. Khóa phải lấy từ cấu hình chung.

## Hàm `UPDATE … WHERE id = $1 AND version = $2` không khớp dòng nào. Vì sao còn phải đọc lại?
- [ ] Để tăng phiên bản cho lần sau
- [ ] Để lấy khóa dòng rồi ghi lại
- [ ] Để xóa bản cache đang giữ
- [x] Để phân biệt 404 với 412
> Không có dòng có thể do đã xóa, cũng có thể do phiên bản lệch. Hai trường hợp đòi hỏi phản ứng khác nhau.

## Công việc đêm ghi giá lúc 0:00, nhân viên mở màn hình từ 23:55 và lưu lúc 0:10 bằng PUT, giá quay về cũ. Biện pháp nào chặn được **mọi** trường hợp kiểu này?
- [ ] Chạy công việc đêm trong một giao dịch
- [x] Bắt buộc `If-Match` khi lưu
- [ ] Tăng mức cô lập lên `SERIALIZABLE`
- [ ] Dời công việc đêm sang 3 giờ sáng
> Dời giờ chỉ giảm xác suất. Mức cô lập không giúp vì lần đọc của nhân viên nằm ngoài giao dịch ghi.

## Tải 2 triệu lượt mỗi ngày vào trang danh mục, muốn giảm cả **số lượt tới server**. Dùng gì?
- [ ] `If-Match` khi đọc
- [x] `max-age` tại CDN
- [ ] Nén gzip response
- [ ] `ETag` với `no-cache`
> `no-cache` vẫn hỏi server ở mọi lượt, chỉ bớt băng thông. `If-Match` là điều kiện cho việc ghi.

## PR thêm trường bắt buộc vào request, tệp OpenAPI trong repo thay đổi theo. Người duyệt nên chú ý gì nhất?
- [ ] Số dòng của tệp OpenAPI tăng lên
- [ ] Phiên bản OpenAPI là 3.1 chứ không phải 3.0
- [ ] Thứ tự các trường trong lược đồ bị đổi
- [x] Trường mới nằm trong `required` của request
> Bên gọi cũ không gửi trường đó nên sẽ nhận 400. Thêm trường tùy chọn thì không sao.

## API cho lọc theo 5 trường tùy ý, đội định đánh chỉ mục cho mọi tổ hợp. Đề xuất tốt hơn?
- [x] Công bố vài bộ lọc được hỗ trợ và đánh chỉ mục cho chúng
- [ ] Đánh một chỉ mục gồm cả 5 cột theo thứ tự bảng chữ cái
- [ ] Bỏ hết chỉ mục để việc ghi nhanh hơn rồi quét toàn bảng
- [ ] Để bên gọi tự truyền tên chỉ mục muốn dùng trong tham số
> 32 tổ hợp làm việc ghi chậm và tốn đĩa. Một chỉ mục 5 cột chỉ giúp khi các cột đứng đầu được lọc.

## Ảnh và tên sản phẩm hầu như luôn cần khi xem đơn hàng. Thiết kế nào hợp lý?
- [ ] Cho bên gọi viết câu SQL chọn cột
- [x] Trả kèm chúng trong từng dòng đơn
- [ ] Trả kèm toàn bộ thông tin sản phẩm
- [ ] Chỉ trả mã, bên gọi lấy từng sản phẩm
> Tránh N lời gọi mà không bắt ai tải thừa. Trả mọi thông tin thì một trường nội bộ thêm sau này cũng lộ ra ngoài.

## Log ghi lỗi ở repository, service, controller và middleware. Nên đổi thế nào?
- [x] Chỉ ghi ở nơi xử lý cuối cùng, kèm mã theo dõi
- [ ] Giữ cả bốn để không bao giờ mất dấu vết
- [ ] Bỏ hết, vì bên gọi đã nhận được `traceId`
- [ ] Chỉ ghi ở repository vì gần nguyên nhân nhất
> Ngoại lệ mang đủ dấu vết ngăn xếp tới nơi cuối. Bốn dòng cho một lỗi làm số liệu sai và khó đọc; không có log thì `traceId` vô dụng.
