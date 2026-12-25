---
title: Test tuần 2: Mô hình chiến thuật
---

## Đặc điểm nào đúng với value object?
- [x] Bất biến và so sánh theo giá trị
- [ ] Có id riêng
- [ ] Luôn là class có setter
- [ ] Phải có bảng riêng
> Đổi giá trị nghĩa là tạo đối tượng mới.

## Điều gì quyết định ranh giới của aggregate?
- [x] Các bất biến phải đúng ngay sau mỗi transaction
- [ ] Số bảng trong database
- [ ] Màn hình hiển thị
- [ ] Số lượng lập trình viên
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
- [ ] Controller
- [ ] Repository
- [ ] Trigger database
> Nạp dữ liệu trước rồi truyền vào.

## Bảo đảm mỗi mèo chỉ có một hồ sơ được duyệt, cách đơn giản và chắc nhất?
- [x] Unique index có điều kiện trong database
- [ ] Kiểm tra bằng SELECT trước khi ghi
- [ ] Khóa toàn bộ bảng
- [ ] Nhắc nhân viên cẩn thận
> SELECT trước không an toàn khi hai người duyệt cùng lúc.

## Vì sao không phát thẳng domain event ra module khác?
- [x] Mô hình bên trong sẽ thành hợp đồng công khai khó đổi
- [ ] Domain event quá chậm
- [ ] C# không cho phép
- [ ] Vì chúng luôn chứa mật khẩu
> Hãy dịch sang integration event.

## Email xác nhận sau khi duyệt nên gửi theo cách nào?
- [x] Ghi outbox trong transaction rồi gửi sau
- [ ] Gửi trong transaction trước khi commit
- [ ] Gửi trong constructor của aggregate
- [ ] Gửi từ trigger
> Máy chủ mail hỏng không được làm hỏng việc duyệt.
