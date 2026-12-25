---
title: Test tuần 5: Chẩn đoán máy chủ
---

## Trong phương pháp USE, chữ S nghĩa là gì?
- [x] Mức bão hòa: có việc phải xếp hàng không
- [ ] Tốc độ của thiết bị
- [ ] Bảo mật
- [ ] Kích thước bộ nhớ
> Bão hòa cho biết người dùng có đang phải chờ không.

## Vì sao dmesg nằm trong những lệnh đầu tiên?
- [x] Rẻ và nhiều khi nói thẳng nguyên nhân như OOM hoặc lỗi đĩa
- [ ] Nó tự sửa lỗi
- [ ] Nó hiện log của ứng dụng
- [ ] Nó đo tốc độ mạng
> Mất một giây mà loại trừ được nhiều thứ.

## Tăng mức sử dụng từ 90% lên 95% thì độ trễ thay đổi thế nào?
- [x] Khoảng gấp đôi
- [ ] Tăng 5%
- [ ] Không đổi
- [ ] Giảm
> Độ trễ tỉ lệ với 1 chia cho phần còn rảnh.

## Vì sao eBPF nhẹ hơn strace?
- [x] Đếm và gộp ngay trong kernel, không dừng tiến trình ở từng lần gọi
- [ ] Chỉ chạy lúc máy rảnh
- [ ] Không đọc được system call
- [ ] Chạy trên GPU
> strace dừng tiến trình hai lần cho mỗi system call.

## strace đứng yên ở recvfrom nghĩa là gì?
- [x] Tiến trình đang chờ bên kia gửi dữ liệu
- [ ] CPU quá tải
- [ ] Đĩa đầy
- [ ] Tiến trình đã chết
> Xem fd đó nối tới đâu và có đặt timeout không.

## Trên flame graph CPU, chiều rộng của một ô là gì?
- [x] Tỉ lệ mẫu có hàm đó, tức là thời gian CPU
- [ ] Thời điểm hàm được gọi
- [ ] Số dòng mã
- [ ] Dung lượng bộ nhớ
> Trục ngang không phải trục thời gian.

## Trước khi khởi động lại một tiến trình đang hỏng nên làm gì?
- [x] Lấy nhanh bằng chứng: trạng thái, stack, fd, log
- [ ] Xóa log cũ
- [ ] Nâng cấp kernel
- [ ] Tắt cảnh báo
> Khởi động lại cứu dịch vụ nhưng xóa hiện trường.

## Cách kiểm tra sao lưu đáng tin nhất?
- [x] Định kỳ khôi phục thử vào chỗ khác
- [ ] Xem kích thước file
- [ ] Xem ngày tạo file
- [ ] Chạy lại script sao lưu
> Bản sao lưu chưa khôi phục thử thì chưa chắc dùng được.
