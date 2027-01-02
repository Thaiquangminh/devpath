---
title: Test tuần 2: Nguyên tắc thiết kế trên mã thật
---

## `Create("An", "HN", true, false)`. Cách giảm mức độ phụ thuộc theo vị trí ít tốn công nhất?
- [ ] Đổi hai `bool` thành hai `int`
- [ ] Gộp hàm vào lớp `Helper` chung
- [x] Dùng đối số có tên ở nơi gọi
- [ ] Thêm chú thích ở đầu hàm `Create`
> `isVip: true, sendEmail: false` đổi chỗ vẫn đúng và người đọc hiểu ngay. Về lâu dài, tách thành enum hoặc hai phương thức.

## Lớp bọc log nằm **trong** lớp thử lại: `new Retrying(new Logged(new Sms()), 3)`. SMS hỏng hai lần rồi thành công. Có mấy dòng log?
- [x] 3
- [ ] 1
- [ ] 2
- [ ] 6
> Mỗi lần thử đều đi qua `Logged`. Nếu log bọc ngoài cùng thì chỉ có một dòng.

## Hai đội cùng dùng thư viện chung `Company.Common` chứa DTO của nhau. Dấu hiệu nào cho thấy nó đang gây hại?
- [x] Hai service thường phải phát hành cùng lúc
- [ ] Thư viện có nhiều hơn mười lớp công khai và vài lớp tĩnh
- [ ] Thư viện được đóng gói bằng NuGet nội bộ
- [ ] Hai service dùng chung một phiên bản .NET
> Phải phối hợp phát hành là chi phí thật của phụ thuộc. Số lớp hay cách đóng gói không nói lên điều đó.

## Lõi thuần, vỏ mỏng: phần nào nên nằm ở vỏ?
- [ ] Tính số ngày quá hạn từ hai ngày cho trước
- [ ] Chọn mức giảm giá theo tổng tiền
- [x] Đọc đồng hồ, gọi mạng, ghi database
- [ ] Kiểm tra hai tài khoản chuyển và nhận có khác nhau không
> Vỏ chứa những thứ khó kiểm thử và gần như không có logic. Ba việc còn lại là hàm thuần.

## Tách mã xong, `OrderManager` chỉ gọi lần lượt bốn lớp, mỗi lớp được sửa cùng nhau ở mọi yêu cầu. Nên làm gì?
- [ ] Thêm interface cho cả bốn lớp để dễ giả lập khi kiểm thử
- [ ] Đổi tên `OrderManager` thành `OrderFacade`
- [ ] Chia tiếp mỗi lớp thành hai lớp nhỏ hơn
- [x] Gộp lại theo tính năng rồi tìm đường cắt khác
> Đường cắt hiện tại không tách được lý do thay đổi nào. Gộp lại không phải là lùi bước.

## Yêu cầu: kinh doanh tự đổi tỉ lệ giảm giá mỗi tuần. Thiết kế nào đáp ứng trực tiếp nhất?
- [ ] Mỗi tỉ lệ là một lớp cài đặt `IDiscountRule`
- [ ] Tỉ lệ là hằng số trong lớp `Pricing`
- [x] Luật đọc tỉ lệ và ngày hiệu lực từ bảng dữ liệu
- [ ] Tỉ lệ nằm trong attribute của lớp sản phẩm
> Ba cách sau đều cần lập trình viên và một lần phát hành. Khác nhau ở con số thì là dữ liệu.

## Bản giả `FakeStorage` trả chuỗi rỗng khi thiếu tệp, bản thật trả `null`. Kiểm thử xanh, production lỗi. Công cụ nào ngăn được?
- [ ] Thư viện giả lập thay cho lớp viết tay
- [ ] Tăng độ phủ kiểm thử của nơi dùng
- [ ] Chạy lại kiểm thử nhiều lần trong CI
- [x] Bộ kiểm thử hợp đồng chạy cho cả hai bản
> Giả lập bằng thư viện cũng trả đúng thứ bạn dặn, sai cũng như nhau. Chỉ hợp đồng chung mới so hai bản với nhau.

## Cài đặt mới của `IStorage` ở đám mây có thể đọc ra bản cũ trong vài giây sau khi ghi. Hợp đồng hứa "ghi xong đọc thấy ngay". Bước đúng?
- [ ] Giữ hợp đồng, chỉ thêm chú thích trong mã của cài đặt mới
- [ ] Bỏ kiểm thử đó đi cho riêng cài đặt mới
- [ ] Cho cài đặt mới ngủ năm giây sau mỗi lần ghi
- [x] Sửa hợp đồng và kiểm tra mọi nơi dựa vào lời hứa đó
> Im lặng làm khác đi là gài lỗi cho nơi dùng. Ngủ cố định thì vừa chậm vừa không bảo đảm.

## Nơi nào là vị trí đúng của `IChargeCustomers` theo nguyên tắc đảo ngược phụ thuộc?
- [ ] Trong dự án chứa mã gọi Stripe
- [x] Trong dự án chứa nghiệp vụ đơn hàng
- [ ] Trong dự án `Common` cùng mọi interface khác
- [ ] Trong dự án web cạnh `Program.cs`
> Bên dùng sở hữu hợp đồng, bên cài đặt tham chiếu tới. Gom hết vào `Common` làm nó thành nơi ai cũng phải sửa.

## Dịch vụ cần đúng `GetById` từ `IUserService` 25 phương thức. Lợi ích cụ thể khi nhận interface hẹp một phương thức?
- [ ] Lời gọi nhanh hơn vì bảng ảo nhỏ hơn
- [x] Bản giả trong kiểm thử chỉ vài dòng
- [ ] Không cần đăng ký dịch vụ trong DI
- [ ] `GetById` tự động được cache lại
> Cùng với đó, chữ ký nói rõ dịch vụ này chỉ đọc người dùng. Tốc độ gọi không thay đổi.

## Ở lớp con, phương thức ghi đè ném `NotSupportedException` cho tham số mà lớp cha chấp nhận. Vi phạm điều gì?
- [ ] Trả kết quả chính xác hơn lớp cha
- [x] Siết chặt điều kiện đầu vào đã hứa
- [ ] Đặt interface sai phía của ranh giới
- [ ] Gom hai lý do thay đổi vào một lớp
> Nơi dùng viết theo lời hứa của lớp cha sẽ hỏng. Lớp con được nới rộng, không được siết chặt.

## Hàm `GetPrice(string sku)` trả `decimal`, sản phẩm không tồn tại thì trả `-1`. Vấn đề?
- [ ] `decimal` không biểu diễn được số âm
- [ ] Giá trị −1 làm truy vấn chạy lại từ đầu
- [x] Nơi gọi quên kiểm tra sẽ cộng −1 vào tổng
- [ ] Nơi gọi buộc phải bắt ngoại lệ cho −1
> Giá trị đặc biệt trông như giá trị thật. Dùng `decimal?`, `TryGet` hoặc kết quả có kiểu.

## Bộ lọc `catch ... when (Log(e))` với `Log` luôn trả `false`. Tác dụng?
- [ ] Nuốt lỗi sau khi đã ghi log xong
- [x] Ghi log mà không bắt lỗi, ngăn xếp còn nguyên
- [ ] Ném lại lỗi với stack trace mới
- [ ] Không bao giờ chạy vì điều kiện là sai
> Bộ lọc chạy trước khi tháo ngăn xếp, rồi lỗi đi tiếp. Hợp để chụp thông tin tại chỗ.

## Chiến lược thử lại nên áp dụng cho lỗi nào?
- [ ] Dữ liệu gửi lên thiếu trường bắt buộc
- [x] Kết nối bị ngắt giữa chừng khi đọc dữ liệu
- [ ] Mã giảm giá đã hết hạn sử dụng
- [ ] Chỉ số vượt ngoài độ dài của mảng
> Thử lại chỉ có ích khi lần sau có thể khác lần trước. Ba lỗi kia lần nào cũng như nhau.

## Ứng dụng thiếu chuỗi kết nối vẫn khởi động, tới request đầu tiên mới lỗi. Sửa theo nguyên tắc thất bại sớm?
- [x] Kiểm tra cấu hình lúc khởi động và dừng nếu thiếu
- [ ] Bắt lỗi ở request đầu tiên rồi dùng giá trị mặc định
- [ ] Thử kết nối lại mỗi giây cho tới khi có người điền cấu hình
- [ ] Ghi cảnh báo vào log rồi vẫn nhận request
> Triển khai cuốn chiếu sẽ dừng ngay ở bản lỗi, bản cũ vẫn phục vụ. Nhận request rồi mới hỏng thì khách là người phát hiện.

## Review thấy một refactoring tách lớp kèm theo sửa công thức làm tròn tiền trong cùng pull request. Góp ý nào đúng trọng tâm?
- [x] Tách đổi công thức sang pull request riêng
- [ ] Đổi tên các lớp mới cho ngắn gọn hơn
- [ ] Gộp hết thành một commit cho dễ đọc
- [ ] Thêm interface cho từng lớp vừa tách
> Trộn đổi cấu trúc với đổi hành vi thì không ai kiểm được hành vi có giữ nguyên không. Lỗi tiền cũng khó quay lui riêng.
