---
title: Test tuần 4: Giữ cho kiến trúc sống lâu
---

## Kiểm thử kiến trúc giúp gì?
- [x] Tự động phát hiện phụ thuộc vượt ranh giới
- [ ] Tự động đo thời gian phản hồi của từng API
- [ ] Thay thế hoàn toàn kiểm thử quy tắc của domain
- [ ] Tự sinh tài liệu mô tả API cho từng module
> Ranh giới không được canh giữ sẽ mòn dần.

## Kiểm thử domain tốt có đặc điểm nào?
- [x] Kiểm tra hành vi nghiệp vụ, không cần database
- [ ] Kiểm tra giá trị từng trường riêng tư bằng reflection
- [ ] Chạy với database thật trong container cho sát thực tế
- [ ] Giả lập mọi lớp, kể cả entity và value object
> Đổi cấu trúc bên trong không nên làm kiểm thử đỏ.

## Nên cải tạo file nào trước?
- [x] File vừa phức tạp vừa hay bị sửa
- [ ] File cũ nhất
- [ ] File dài nhất dù không ai sửa
- [ ] File do người khác viết
> Lợi ích đến từ nơi đội đụng vào thường xuyên.

## Kiểm thử đặc tả ghi lại điều gì?
- [x] Hệ thống hiện đang làm gì, kể cả chỗ có vẻ sai
- [ ] Hệ thống nên làm gì theo tài liệu yêu cầu của phiên bản mới
- [ ] Thời gian chạy của từng chức năng để so sánh sau khi sửa
- [ ] Cách các lớp và thư mục đang được sắp xếp trong dự án
> Nó là lưới an toàn trước khi thay đổi.

## Bước nào của strangler fig hay bị bỏ quên?
- [x] Xóa phần cũ
- [ ] Viết phần mới
- [ ] Đặt mặt tiền
- [ ] Chuyển lưu lượng
> Quên bước này là phải nuôi hai hệ thống.

## Lý do nào đủ để tách một module thành service?
- [x] Nhịp phát hành hoặc nhu cầu tài nguyên khác hẳn, có số liệu
- [ ] Mã của module đang rối, tách ra thành service thì tự khắc gọn lại
- [ ] Microservices là kiến trúc hiện đại mà phần lớn công ty lớn đang dùng
- [ ] Đội muốn có cơ hội thử một framework mới trong dự án thật
> Mã rối tách ra vẫn là mã rối, thêm độ trễ mạng.

## Monolith phân tán là gì?
- [x] Nhiều service nhưng phải phát hành cùng nhau và cùng chết
- [ ] Một monolith chạy nhiều bản giống nhau sau một bộ cân bằng tải
- [ ] Một modular monolith mà mỗi module dùng một schema riêng trong database
- [ ] Một service duy nhất được viết bằng nhiều ngôn ngữ lập trình
> Trả giá của cả hai mô hình mà không được lợi ích nào.

## Khi tách service nên làm gì trước?
- [x] Tách phần chạy, tạm giữ database cũ
- [ ] Tách cả mã lẫn dữ liệu sang service mới cùng một lúc
- [ ] Viết lại từ đầu
- [ ] Đổi ngôn ngữ lập trình
> Mỗi lần một thay đổi để còn quay lui được.
