---
title: Test tuần 4: Bên thứ ba và xác thực
---

## Trước khi ký với cổng thanh toán, hai câu trả lời nào quyết định việc có tự động thử lại được không?
- [ ] Có SDK cho .NET, có trang tài liệu tiếng Việt
- [x] Có chặn trùng theo mã của mình, có tra được trạng thái
- [ ] Có webhook, có môi trường thử miễn phí
- [ ] Có hạn mức cao, có độ trễ thấp hơn 200 ms
> Thiếu cả hai thì mọi lần hết giờ đều phải đưa cho người xử lý. Webhook có ích nhưng cũng có thể thất lạc.

## Giao diện `IPaymentGateway` có tham số `merchantTerminalCode`. Nhận xét?
- [ ] Cần thêm tham số cho mọi nhà cung cấp khác
- [ ] Hợp lý, vì giao diện nên giống API của đối tác
- [x] Chi tiết của nhà cung cấp đã lọt vào
- [ ] Nên đổi kiểu của tham số sang số nguyên
> Giao diện viết từ nhu cầu của mình. Mã thiết bị là cấu hình của lớp cài đặt.

## Công việc đối soát gặp đơn `Unknown` đã 25 giờ, tra vẫn không có kết quả. Bước tiếp?
- [ ] Gửi lại yêu cầu trừ tiền với mã mới
- [ ] Tự đổi thành thành công và giao hàng
- [ ] Tự đổi thành thất bại và hủy đơn
- [x] Chuyển cho người kiểm tra
> Hết thời gian không tạo ra thông tin. Mã mới ở đây có thể trừ tiền lần hai.

## Đối tác đổi định dạng ngày mà không báo. Điều gì giúp bạn biết **trước** khách hàng?
- [ ] Kiểm thử đơn vị với dữ liệu viết tay từ tài liệu
- [ ] Tăng thời gian chờ cho lời gọi tới đối tác
- [ ] Bản giả của đối tác chạy trong CI của mỗi PR
- [x] Gọi thật vào môi trường thử của họ mỗi ngày
> Bản giả chỉ lặp lại điều bạn đã tin. Phải chạm vào hệ thống thật của họ, theo lịch riêng.

## Đường dự phòng sang nhà cung cấp thứ hai chưa từng chạy trong 14 tháng. Rủi ro?
- [ ] Nó làm nhà cung cấp thứ nhất chậm đi
- [x] Nó hỏng vào đúng lúc cần đến
- [ ] Nó tự kích hoạt khi hết hợp đồng
- [ ] Nó bị tính phí như đang dùng mỗi ngày
> Khóa hết hạn, hợp đồng đổi, mã lệch dần. Cho vài phần trăm lưu lượng đi qua thường xuyên.

## `HttpClient` mặc định dùng cho đối tác, người dùng đang chờ. Cần đổi gì đầu tiên?
- [ ] Phiên bản HTTP, vì mặc định là 1.1
- [ ] Kích thước bộ đệm, vì mặc định quá nhỏ
- [x] Timeout, vì mặc định là 100 giây
- [ ] Tên tác nhân, vì mặc định để trống
> Khi họ chậm, mỗi người dùng giữ tài nguyên của bạn gần hai phút.

## Token có `iss` đúng, chữ ký đúng, còn hạn, `aud` là dịch vụ khác. API nên trả?
- [ ] 200 kèm cảnh báo trong log
- [x] 401
- [ ] 409
- [ ] 403
> Token không dành cho mình thì coi như chưa xác thực. 403 dành cho lúc đã biết là ai nhưng thiếu quyền.

## Nơi phát token sập 8 phút. Token sống 1 giờ, làm mới ở mốc 80%. Hệ thống ra sao?
- [x] Hầu như không ai nhận ra
- [ ] Mọi lời gọi hỏng suốt 8 phút
- [ ] Token đang dùng bị thu hồi hết
- [ ] Một nửa số dịch vụ hỏng hẳn
> Còn 12 phút dự phòng sau mốc 80%, với điều kiện vẫn dùng token cũ khi làm mới thất bại. API kiểm tại chỗ nên không cần nơi phát. Dịch vụ vừa khởi động là ngoại lệ.

## Khóa API của đối tác có tiền tố `miu_live_`. Lợi ích bảo mật?
- [ ] Server phân quyền được theo tiền tố
- [x] Công cụ quét nhận ra khóa bị lộ trong mã nguồn
- [ ] Không cần băm khóa trước khi lưu
- [ ] Khóa khó đoán hơn nhờ có thêm ký tự
> Tiền tố cố định không thêm độ ngẫu nhiên. Nó còn giúp phân biệt khóa thật với khóa thử.

## Dịch vụ B tin header `X-User-Id` từ dịch vụ A. Kẻ tấn công chiếm dịch vụ C trong cùng mạng. Điều gì chặn được việc giả người dùng?
- [ ] C không biết tên của header mà A đang dùng
- [ ] B kiểm `X-User-Id` có đúng định dạng UUID không
- [x] B xác thực bên gọi và chỉ nhận header này từ A
- [ ] A mã hóa giá trị header bằng Base64 trước khi gửi
> Mạng nội bộ không phải ranh giới. Định dạng đúng và tên bí mật đều không chứng minh được nguồn gốc.

## Gốc tin cậy của dịch vụ nội bộ gồm cả các CA công cộng. Với chứng chỉ **máy khách**, hậu quả?
- [ ] Bắt tay chậm vì phải tải danh sách CA mỗi lần
- [ ] Chứng chỉ của CA riêng bị từ chối vì trùng tên
- [ ] Chứng chỉ máy khách phải gia hạn mỗi 90 ngày
- [x] Người lạ có chứng chỉ công cộng cũng qua
> Khi đó chỉ còn lớp kiểm tên chặn họ. Chỉ nên tin đúng CA nội bộ.

## Giám sát chứng chỉ bằng cách nào đáng tin nhất?
- [ ] Kiểm tệp chứng chỉ trên đĩa mỗi đêm
- [ ] Cảnh báo khi việc gia hạn báo lỗi
- [x] Nối thử rồi đọc hạn cả chuỗi
- [ ] Ghi ngày hết hạn vào lịch của đội
> Cách này thấy đúng thứ bên gọi thấy. Tệp mới trên đĩa chưa chắc đã được nạp, và việc gia hạn có thể không chạy mà cũng không báo lỗi.

## Bốn bước xoay bí mật bắt đầu bằng "bên kiểm chấp nhận cả cũ và mới". Hệ thống nào **không** làm được bước này?
- [ ] API đọc danh sách khóa công khai từ `/jwks`
- [x] Dịch vụ chỉ đọc đúng một khóa
- [ ] Máy chủ tin hai CA trong thời gian chuyển
- [ ] Bên nhận webhook thử lần lượt hai bí mật
> Cấu hình một giá trị nghĩa là lúc đổi luôn có bên lệch. Hãy thiết kế thành danh sách ngay từ đầu.

## Dịch vụ báo cáo bị chiếm. Thiết kế nào giới hạn thiệt hại tốt nhất?
- [x] Token riêng, chỉ đọc đơn đã bỏ dữ liệu cá nhân
- [ ] Mạng nội bộ có tường lửa chặn mọi kết nối từ Internet
- [ ] mTLS khắp nơi, dịch vụ nào có chứng chỉ thì gọi được
- [ ] Khóa nội bộ dùng chung nhưng được đổi mỗi tháng một lần
> Hỏi "với tới đâu" cho từng dịch vụ. Tường lửa biên và mTLS không phân quyền đều vô dụng khi kẻ xấu đã ở trong.

## Kiểm hợp đồng cho thấy đội kho cần `warehouseCode` mà API chưa từng trả. Bước tiếp hợp lý?
- [ ] Tắt bộ kiểm cho tới khi đội kho phát hành
- [x] Hai đội bàn xem bên nào cần sửa
- [ ] Trả `warehouseCode: null` để qua bước kiểm
- [ ] Xóa trường khỏi tệp hợp đồng cho CI xanh lại
> Màu đỏ là lời mời nói chuyện trước khi phát hành. Sửa cho xanh mà không hỏi là che đúng lỗi nó vừa tìm ra.

## Thiết kế có mục "Ngân hàng hết giờ: thử lại". Câu hỏi phản biện sắc nhất?
- [ ] "Có nên tăng số lần thử lại từ ba lên năm không?"
- [ ] "Thử lại bằng thư viện Polly hay tự viết vòng lặp?"
- [x] "Thử lại với mã tham chiếu nào, và trước đó có tra không?"
- [ ] "Ngân hàng này có hỗ trợ HTTP/2 hay không?"
> Câu trả lời quyết định khách có bị trừ tiền hai lần không. Số lần và thư viện là chuyện sau.
