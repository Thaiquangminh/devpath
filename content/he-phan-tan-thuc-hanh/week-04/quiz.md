---
title: Test tuần 4: Vận hành và dự án cuối
---

## Cảnh báo tốt nhất cho hàng đợi tồn đọng dựa trên gì?
- [x] Tuổi của thông điệp cũ nhất
- [ ] Số thông điệp tuyệt đối
- [ ] CPU của broker
- [ ] Số topic
> Tuổi cho biết người dùng đang chờ bao lâu, không phụ thuộc tốc độ xử lý.

## Dùng outbox thì ngữ cảnh trace nên lưu ở đâu?
- [x] Trong một cột của bảng outbox
- [ ] Trong biến static
- [ ] Không cần lưu
- [ ] Trong cookie
> Lúc bộ gửi chạy thì request gốc đã kết thúc.

## Thay đổi nào an toàn cho sự kiện đang dùng?
- [x] Thêm trường tùy chọn có giá trị mặc định
- [ ] Đổi tên trường
- [ ] Đổi đơn vị của số tiền
- [ ] Thêm trường bắt buộc
> Bên nhận cũ bỏ qua trường lạ, bên nhận mới có mặc định cho sự kiện cũ.

## Muốn nâng bên gửi trước bên nhận thì cần loại tương thích nào?
- [x] Xuôi: mã cũ đọc được dữ liệu mới
- [ ] Ngược: mã mới đọc được dữ liệu cũ
- [ ] Không cần tương thích
- [ ] Tương thích nhị phân
> Bên nhận còn mã cũ phải hiểu sự kiện mới.

## Token bucket sức chứa 20, nạp 5 mỗi giây cho phép điều gì?
- [x] Bùng tối đa 20 rồi trung bình 5 mỗi giây
- [ ] Luôn 20 mỗi giây
- [ ] Tối đa 5 trong mọi trường hợp
- [ ] 100 mỗi giây
> Sức chứa là mức bùng, tốc độ nạp là mức dài hạn.

## Nhược điểm của cửa sổ cố định là gì?
- [x] Cho lọt gần gấp đôi quanh ranh giới hai cửa sổ
- [ ] Không đếm được
- [ ] Cần Kafka
- [ ] Luôn chặn nhầm request đầu tiên
> Dồn cuối cửa sổ này và đầu cửa sổ sau.

## Vì sao phụ thuộc bị treo thường khó xử lý hơn bị chết hẳn?
- [x] Kết nối vẫn mở nên phải chờ tới hết giờ
- [ ] Vì nó mất dữ liệu
- [ ] Vì không khởi động lại được
- [ ] Vì không có log
> Chết hẳn thì bị từ chối ngay, lỗi nhanh.

## Đối soát định kỳ bắt được lỗi nào mà giám sát hàng đợi không thấy?
- [x] Sự kiện chưa từng được tạo ra
- [ ] Hàng đợi quá dài
- [ ] Consumer bị sập
- [ ] Broker hết đĩa
> So dữ liệu hai bên mới thấy phần bị thiếu.
