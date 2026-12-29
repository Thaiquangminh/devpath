---
title: Test tuần 2: Mô hình chiến thuật
---

## Đặc điểm nào đúng với value object?
- [x] Bất biến và so sánh theo giá trị
- [ ] Có id riêng để theo dõi theo thời gian
- [ ] Luôn là class có setter cho từng thuộc tính
- [ ] Phải có bảng riêng và khóa chính riêng
> Đổi giá trị nghĩa là tạo đối tượng mới.

## Điều gì quyết định ranh giới của aggregate?
- [x] Các bất biến phải đúng ngay sau mỗi transaction
- [ ] Số bảng nối với nhau bằng khóa ngoại trong database
- [ ] Những dữ liệu cùng hiện trên một màn hình giao diện
- [ ] Số lập trình viên cùng làm trên phần mã đó
> Điều gì được phép lệch vài giây thì không cần nằm chung.

## Aggregate tham chiếu aggregate khác bằng gì?
- [x] Id
- [ ] Đối tượng đầy đủ
- [ ] Tên bảng
- [ ] Repository
> Giữ đối tượng khiến ranh giới phình to.

## Đơn hàng nên giữ gì về giá sản phẩm?
- [x] Bản chụp giá lúc mua
- [ ] Chỉ id rồi luôn đọc giá hiện tại
- [ ] Không giữ gì
- [ ] Liên kết tới bảng khuyến mãi
> Đổi giá sau này không được làm đổi đơn cũ.

## Quy tắc cần dữ liệu của hai aggregate nên đặt ở đâu?
- [x] Domain service dạng hàm thuần
- [ ] Ngay trong action của controller
- [ ] Trong repository, lúc nạp dữ liệu
- [ ] Trigger của database trên cả hai bảng
> Nạp dữ liệu trước rồi truyền vào.

## Bảo đảm mỗi mèo chỉ có một hồ sơ được duyệt, cách đơn giản và chắc nhất?
- [x] Unique index có điều kiện trong database
- [ ] Kiểm tra bằng SELECT trong code rồi mới ghi hồ sơ
- [ ] Khóa toàn bộ bảng hồ sơ mỗi lần duyệt
- [ ] Nhắc nhân viên cẩn thận
> SELECT trước không an toàn khi hai người duyệt cùng lúc.

## Vì sao không phát thẳng domain event ra module khác?
- [x] Mô hình bên trong sẽ thành hợp đồng công khai khó đổi
- [ ] Domain event chạy trong bộ nhớ nên quá chậm cho module khác
- [ ] C# không cho phép một dự án dùng kiểu của dự án khác
- [ ] Vì domain event luôn chứa dữ liệu nhạy cảm của người dùng
> Hãy dịch sang integration event.

## Email xác nhận sau khi duyệt nên gửi theo cách nào?
- [x] Ghi outbox trong transaction rồi gửi sau
- [ ] Gửi trong transaction trước khi commit
- [ ] Gửi trong constructor của aggregate
- [ ] Gửi từ trigger
> Máy chủ mail hỏng không được làm hỏng việc duyệt.
