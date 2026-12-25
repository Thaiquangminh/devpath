---
title: Test tuần 4: Giữ cho kiến trúc sống lâu
---

## Kiểm thử kiến trúc giúp gì?
- [x] Tự động phát hiện phụ thuộc vượt ranh giới
- [ ] Đo tốc độ API
- [ ] Thay kiểm thử domain
- [ ] Sinh tài liệu
> Ranh giới không được canh giữ sẽ mòn dần.

## Kiểm thử domain tốt có đặc điểm nào?
- [x] Kiểm tra hành vi nghiệp vụ, không cần database
- [ ] Kiểm tra từng trường riêng tư
- [ ] Phải chạy trong container
- [ ] Giả lập mọi lớp
> Đổi cấu trúc bên trong không nên làm kiểm thử đỏ.

## Nên cải tạo file nào trước?
- [x] File vừa phức tạp vừa hay bị sửa
- [ ] File cũ nhất
- [ ] File dài nhất dù không ai sửa
- [ ] File do người khác viết
> Lợi ích đến từ nơi đội đụng vào thường xuyên.

## Kiểm thử đặc tả ghi lại điều gì?
- [x] Hệ thống hiện đang làm gì, kể cả chỗ có vẻ sai
- [ ] Hệ thống nên làm gì trong tương lai
- [ ] Hiệu năng
- [ ] Cấu trúc thư mục
> Nó là lưới an toàn trước khi thay đổi.

## Bước nào của strangler fig hay bị bỏ quên?
- [x] Xóa phần cũ
- [ ] Viết phần mới
- [ ] Đặt mặt tiền
- [ ] Chuyển lưu lượng
> Quên bước này là phải nuôi hai hệ thống.

## Lý do nào đủ để tách một module thành service?
- [x] Nhịp phát hành hoặc nhu cầu tài nguyên khác hẳn, có số liệu
- [ ] Mã của module đang rối
- [ ] Microservices hiện đại hơn
- [ ] Muốn dùng công nghệ mới
> Mã rối tách ra vẫn là mã rối, thêm độ trễ mạng.

## Monolith phân tán là gì?
- [x] Nhiều service nhưng phải phát hành cùng nhau và cùng chết
- [ ] Monolith chạy nhiều bản
- [ ] Modular monolith có nhiều schema
- [ ] Một service dùng nhiều ngôn ngữ
> Trả giá của cả hai mô hình mà không được lợi ích nào.

## Khi tách service nên làm gì trước?
- [x] Tách phần chạy, tạm giữ database cũ
- [ ] Tách cả mã lẫn dữ liệu cùng lúc
- [ ] Viết lại từ đầu
- [ ] Đổi ngôn ngữ lập trình
> Mỗi lần một thay đổi để còn quay lui được.
