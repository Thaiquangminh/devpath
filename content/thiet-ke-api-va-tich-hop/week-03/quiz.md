---
title: Test tuần 3: gRPC và webhook
---

## Đội dùng gRPC giữa giỏ hàng và giá. Trình duyệt cũng cần gọi dịch vụ giá. Hướng đơn giản nhất?
- [x] Một lớp REST ở rìa gọi gRPC bên trong
- [ ] Viết lại dịch vụ giá thành hai bản riêng
- [ ] Chuyển cả hệ thống sang WebSocket
- [ ] Cho trình duyệt nối thẳng vào cổng gRPC
> Lớp rìa dịch giao thức và mã lỗi. gRPC-Web cũng được nhưng vẫn cần một lớp chuyển đổi.

## Lớp REST nhận `RpcException` mã `FailedPrecondition` kèm `error-code: out_of_stock`. Dịch ra sao?
- [x] 409 với mã `out_of_stock`
- [ ] 503 với `Retry-After: 1`
- [ ] 400 với nguyên câu trong `Status.Detail`
- [ ] 500 với mã `internal_error`
> Xung đột với trạng thái hiện tại. 503 khiến bên gọi thử lại vô ích, còn 400 nói sai rằng dữ liệu gửi lên bị hỏng.

## Hạn chót của lời gọi gRPC khác timeout phía client HTTP thông thường ở điểm nào quan trọng nhất?
- [ ] Hạn chót được tính chính xác tới micro giây
- [ ] Hạn chót không bị ảnh hưởng bởi độ trễ mạng
- [ ] Server tự hoàn tác mọi thay đổi khi hết hạn
- [x] Server biết hạn và dừng việc được
> Hạn đi theo lời gọi và truyền tiếp được xuống dưới. Không có hoàn tác tự động nào.

## Message lưu trong Kafka 2 năm dạng Protobuf. Quy tắc nào quan trọng nhất khi sửa `.proto`?
- [ ] Không bao giờ đổi tên trường đang dùng
- [x] Không bao giờ dùng lại số trường đã xóa
- [ ] Không bao giờ dùng `optional` cho số nguyên
- [ ] Không bao giờ thêm trường mới vào giữa tệp
> Dữ liệu cũ còn nằm đó với số cũ. Thứ tự dòng trong tệp không quan trọng, tên thì không có trên dây.

## Chuyển client sang `round_robin` nhưng vẫn chỉ một pod nhận tải. Địa chỉ đang là Service ClusterIP. Vì sao?
- [ ] ClusterIP tự chuyển về `pick_first` sau vài phút chạy
- [x] DNS chỉ trả về một IP ảo nên không có gì để luân phiên
- [ ] Kubernetes chặn client mở nhiều hơn một kết nối HTTP/2
- [ ] `round_robin` chỉ hoạt động với đúng hai máy chủ trở xuống
> Cần headless service để DNS trả về IP của từng pod. Hoặc dùng proxy tầng 7.

## Phương thức `GetPrice` chỉ đọc, `CreateOrder` không có khóa. Bật `RetryPolicy` cho phương thức nào?
- [x] Chỉ `GetPrice`
- [ ] Chỉ `CreateOrder`, vì nó quan trọng hơn
- [ ] Không phương thức nào, gRPC tự lo
- [ ] Cả hai, với mã `Unavailable`
> `Unavailable` cũng có thể tới sau khi server đã làm xong. Việc ghi cần khóa idempotency trước khi cho thử lại.

## Truyền luồng từ server để trả 50 sản phẩm. Nhược điểm so với một hỏi một đáp?
- [ ] Mỗi sản phẩm phải mở thêm một kết nối mới
- [ ] Client phải nhận đủ 50 cái mới đọc được cái đầu
- [x] Khó thử lại, gỡ lỗi và chia tải hơn
- [ ] Protobuf không mã hóa được danh sách sản phẩm
> Luồng đáng giá khi dữ liệu lớn hoặc đến dần theo thời gian. Client đọc được từng cái ngay khi tới.

## Bảng `deliveries` có 40 triệu dòng đã gửi, 200 dòng chờ. Giữ câu lấy tin nhanh bằng cách nào?
- [ ] Tăng số tiến trình gửi lên gấp bốn
- [ ] Chỉ mục đầy đủ trên cột `status`
- [ ] Đọc cả bảng vào bộ nhớ lúc khởi động
- [x] Chỉ mục một phần chỉ gồm dòng đang chờ
> Chỉ mục nhỏ đúng bằng số tin chờ. Chỉ mục trên `status` phải chứa cả 40 triệu dòng.

## Khách phàn nàn không nhận được tin. Dữ liệu nào giúp trả lời trong một phút?
- [ ] Biểu đồ CPU của máy chạy bộ gửi tin
- [ ] Mã nguồn của bộ gửi ở phiên bản hiện tại
- [ ] Danh sách loại sự kiện trong tài liệu
- [x] Lịch sử gửi kèm mã trả về
> Nếu khách tự xem được trên trang quản trị thì họ không cần hỏi.

## Bên nhận yêu cầu: "Hãy gửi đúng một lần". Trả lời đúng?
- [ ] Được, nếu hai bên cùng dùng HTTP/2
- [ ] Được, vì chữ ký chặn được tin gửi trùng
- [ ] Được, nếu chúng tôi không gửi lại khi hết giờ
- [x] Không thể bảo đảm, hãy lọc trùng theo mã tin
> Không gửi lại thì thành "nhiều nhất một lần", tức là mất tin. Ít nhất một lần cộng lọc trùng mới cho kết quả như một lần.

## Xoay bí mật webhook không gián đoạn. Thứ tự đúng?
- [ ] Cả hai cùng đổi vào đúng nửa đêm
- [ ] Bên gửi đổi, bên nhận đổi, chạy lại tin lỗi
- [ ] Bên nhận bỏ khóa cũ, bên gửi đổi, thêm khóa mới
- [x] Bên nhận chấp nhận cả hai, bên gửi đổi, bỏ khóa cũ
> Người đọc phải hiểu khóa mới trước khi có ai dùng nó. Đổi cùng lúc luôn có tin đang trên đường.

## Kẻ xấu chép một tin thật và gửi lại sau 2 phút, cửa sổ thời gian là 5 phút. Lớp nào chặn?
- [x] Mã tin đã có trong hộp thư đến
- [ ] Kiểm tra timestamp của tin
- [ ] Chữ ký HMAC của tin đó
- [ ] Giới hạn kích thước thân tin
> Chữ ký đúng và còn trong cửa sổ. Vì mã nằm trong phần được ký nên kẻ xấu không đổi được nó.

## Trang quản trị webhook hiện nguyên phản hồi của địa chỉ khách đăng ký. Kết hợp với SSRF thì sao?
- [ ] Khách thấy phản hồi bị chậm đi gấp đôi
- [ ] Trình duyệt của khách bị khóa vì nội dung lạ
- [x] Kẻ tấn công đọc được dữ liệu nội bộ
- [ ] Kẻ tấn công đổi được bí mật ký của khách khác
> Chỉ gọi mù thì đã nguy hiểm, hiện phản hồi biến nó thành đường đọc dữ liệu. Chỉ hiện mã trạng thái là đủ cho đa số ca.

## Số lệch do đối soát tìm ra bình thường bằng 0, hôm nay là 40. Việc đầu tiên?
- [ ] Xóa 40 bản ghi lệch rồi chạy lại từ đầu
- [x] Xem webhook có đang bị mất không
- [ ] Tăng chu kỳ đối soát lên một ngày một lần
- [ ] Tắt đối soát để tránh sửa nhầm dữ liệu
> Đối soát đã vá dữ liệu; con số nói rằng đường chính đang hỏng. Kiểm tỉ lệ 401, 5xx và trạng thái đăng ký.

## Bộ gửi đi theo chuyển hướng 302 của nơi nhận. Rủi ro lớn nhất?
- [ ] Lịch gửi lại bị tính sai số lần thử
- [x] Nó có thể dẫn vào mạng nội bộ
- [ ] Chữ ký bị mất khi chuyển sang HTTP/2
- [ ] Tin được gửi hai lần tới cùng một nơi
> Việc kiểm địa chỉ lúc đăng ký bị vượt qua. Tắt theo chuyển hướng và coi 3xx là lỗi.

## Mã xử lý webhook có lỗi suốt 2 ngày, 3.000 tin bị tính sai. Điều gì giúp sửa nhanh nhất?
- [ ] Log lỗi có dấu vết ngăn xếp đầy đủ
- [x] Hộp thư đến còn giữ bản gốc để chạy lại
- [ ] Lịch gửi lại của đối tác kéo dài 35 giờ
- [ ] Bản sao lưu database của tuần trước
> Tin đã được trả 200 nên đối tác không gửi lại. Chạy lại từ bản gốc, với việc xử lý idempotent.
