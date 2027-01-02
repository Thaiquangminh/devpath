---
title: Test tuần 3: Design pattern có chọn lọc
---

## Hai `HttpClient` cấu hình khác nhau, nơi dùng chọn bằng hằng số trong mã. Cách đăng ký hợp nhất?
- [ ] Một lớp tra cứu nhận mã từ request của client
- [ ] Một `switch` tạo `HttpClient` mới mỗi lần gọi
- [ ] Một trường `static` cho mỗi cấu hình
- [x] Đăng ký theo tên hoặc theo khóa trong DI
> Khóa là hằng số nên không có chuyện mã lạ từ người dùng. Tạo mới mỗi lần thì mất kết nối dùng lại.

## Luật phí thẻ đổi từ tháng này, đơn cũ vẫn hoàn theo luật cũ. Cách mô hình hóa?
- [x] Thêm một cách tính có mã mới, lưu mã cùng đơn
- [ ] Sửa công thức tại chỗ rồi tính lại mọi đơn cũ
- [ ] Thêm `if (DateTime.Now > ngày đổi)` vào công thức
- [ ] Giữ công thức cũ, trừ phần chênh lệch bằng tay
> Đơn phải nhớ nó đã được tính bằng luật nào. So với `Now` thì đơn cũ hoàn sau ngày đổi sẽ sai.

## Danh sách đăng ký in ra lúc khởi động thiếu mã `momo`. Nguyên nhân nên kiểm tra đầu tiên?
- [ ] Lớp mới có constructor nhận quá nhiều tham số
- [ ] Khách hàng chưa chọn momo lần nào
- [x] Lớp mới chưa được đăng ký vào container
- [ ] Database chưa có đơn nào trả bằng momo
> Danh sách lấy từ các cài đặt đã đăng ký. Đó là lý do in nó ra sớm: thấy trước khi khách thấy.

## Gắn đo thời gian **bên trong** lớp cache (sát nguồn). Con số đo được cho biết điều gì?
- [ ] Người dùng chờ bao lâu cho mỗi lần đọc
- [ ] Tỉ lệ trúng cache trong giờ cao điểm
- [x] Nguồn mất bao lâu ở những lần trượt cache
- [ ] Thời gian chờ khóa của các request đồng thời
> Lần trúng cache không đi tới lớp đo. Muốn biết cảm nhận của người dùng thì đo ở lớp ngoài cùng.

## Thử lại bọc quanh `ChargeAsync` của cổng thanh toán. Điều kiện bắt buộc để an toàn?
- [ ] Thời gian chờ giữa hai lần ít nhất một giây
- [ ] Lớp thử lại nằm ngoài lớp ghi log
- [x] Mỗi lần gọi mang cùng một idempotency key
- [ ] Số lần thử tối đa không vượt quá ba
> Lần trước có thể đã thu tiền mà mất phản hồi. Chờ lâu hơn hay thử ít hơn chỉ giảm xác suất, không loại trừ.

## Interface 22 phương thức cần được bọc cache cho đúng một phương thức. Bước nên làm trước?
- [ ] Viết lớp bọc với 21 phương thức chuyển tiếp
- [ ] Dùng proxy tự động để bọc cả 22 phương thức
- [ ] Chuyển cache vào bên trong lớp cài đặt gốc
- [x] Tách phương thức đó ra một interface hẹp rồi bọc
> Chi phí bọc tỉ lệ với độ to của interface. Interface hẹp cũng cho thấy nơi nào thật sự dùng phương thức đó.

## Trong pipeline, một bước muốn sửa đường dẫn trước khi các bước sau thấy. Nó làm thế nào?
- [ ] Trả về request mới thay cho kết quả
- [x] Gọi `next` với một request đã đổi
- [ ] Ném ngoại lệ chứa đường dẫn mới
- [ ] Ghi đường dẫn mới vào biến `static`
> Mỗi bước quyết định thứ gì được đưa tiếp. Biến `static` sẽ lẫn giữa các request.

## Dấu hiệu nào cho thấy adapter của nhà cung cấp SMS bị rò ra ngoài?
- [ ] Lớp adapter có một nhánh ném lỗi cho mã lạ
- [ ] Adapter nhận client của họ qua constructor
- [x] Cột `msisdn` xuất hiện trong bảng khách hàng
- [ ] Interface `ISmsSender` nằm ở dự án nghiệp vụ
> Từ vựng của họ đã vào dữ liệu của mình. Ba điều còn lại là cách làm đúng.

## Bảng chuyển trạng thái có 5 dòng. Nghiệp vụ thêm "đơn đã trả được tạm giữ rồi giao tiếp". Cần thêm mấy dòng?
- [ ] 1
- [ ] 3
- [ ] 5
- [x] 2
> Một dòng từ đã trả sang tạm giữ, một dòng từ tạm giữ trở lại. Nếu muốn hủy lúc tạm giữ thì mới thêm dòng thứ ba.

## Giao diện hiện nút "Hủy" bằng điều kiện riêng viết trong JavaScript. Cách để nút và luật không lệch nhau?
- [ ] Chép bảng chuyển trạng thái sang JavaScript
- [ ] Luôn hiện nút và báo lỗi sau khi người dùng bấm
- [ ] Ẩn nút sau khi đơn đã đặt được một giờ
- [x] API trả kèm danh sách hành động được phép
> Một nguồn luật duy nhất ở server. Chép sang nơi khác là hai bản sẽ lệch khi luật đổi.

## Lệnh trong hàng đợi chứa cả đối tượng `Customer`. Lệnh chạy sau 30 phút và lưu lại đối tượng đó. Lỗi có thể gặp?
- [ ] Hàng đợi từ chối vì đối tượng quá phức tạp
- [x] Ghi đè thay đổi khách vừa sửa trong 30 phút đó
- [ ] Khách hàng bị tạo thêm một dòng trùng lặp
- [ ] Lệnh chạy chậm vì phải dịch lại đối tượng
> Bản chụp cũ thành dữ liệu mới nhất. Mang theo mã khách rồi đọc lại khi chạy.

## "Đặt hàng xong thì chuyện gì xảy ra?" phải tìm khắp mã nguồn mới trả lời được. Dấu hiệu của gì?
- [ ] Thiếu một visitor cho các loại sự kiện
- [ ] Đặt tên sự kiện ở thì quá khứ
- [ ] Lưu lịch sử trạng thái quá chi tiết
- [x] Dùng sự kiện quá mức cho một quy trình
> Quy trình chính nên đọc được ở một chỗ. Sự kiện dành cho phản ứng phụ của module khác.

## `record QueryBuilder` bất biến. Gọi `query.Where("paid");` rồi `query.Build()`. Kết quả?
- [ ] Có điều kiện `paid`
- [ ] Ném ngoại lệ ở `Build()`
- [ ] Có điều kiện `paid` hai lần
- [x] Không có điều kiện `paid`
> Bản bất biến trả đối tượng mới, ở đây bị bỏ đi. Cần gán lại `query = query.Where("paid")`.

## Loại thông báo mới được thêm hằng tháng, chỉ có hai phép xử lý: gửi và xem trước. Thiết kế hợp nhất?
- [ ] Hai hàm `switch` liệt kê mọi loại thông báo
- [ ] Visitor với một phương thức cho mỗi loại
- [x] Mỗi loại một lớp tự cài hai phương thức
- [ ] Một lớp duy nhất có thuộc tính `Type` kiểu chuỗi
> Chiều tăng là loại, nên thêm loại phải rẻ. `switch` và visitor đều bắt sửa mọi phép xử lý mỗi tháng.

## Ba bộ nhập tệp lặp lại 4 dòng giống nhau ở phần ghép nối. Đồng nghiệp muốn dựng khung trừu tượng. Câu hỏi nên đặt ra?
- [ ] Khung này nên đặt tên là `Base` hay `Abstract`
- [ ] Khung này có dùng được `async` hay không
- [x] Khung này sẽ cần bao nhiêu công tắc riêng cho từng bộ
- [ ] Khung này nên viết bằng interface hay lớp `static`
> 4 dòng lặp là giá rất rẻ. Khung có nhiều ngoại lệ thì đắt hơn phần lặp mà nó xóa.

## Mã mới cần gọi API đối tác: dịch kiểu, thử lại, cache. Cách chia lớp hợp lý?
- [x] Một adapter, bọc ngoài bằng lớp thử lại và lớp cache
- [ ] Một lớp duy nhất làm cả ba để dễ tìm khi có lỗi
- [ ] Ba lớp kế thừa nhau theo thứ tự cache, thử lại, dịch
- [ ] Một facade gọi thẳng đối tác, cache nằm ở controller
> Mỗi lớp kiểm thử riêng được và thay riêng được. Kế thừa khóa cứng thứ tự và buộc các lớp biết nhau.
