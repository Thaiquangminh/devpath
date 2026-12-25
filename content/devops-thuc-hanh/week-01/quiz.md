---
title: Test tuần 1: Đóng gói ứng dụng
---

## Theo tinh thần DevOps, phát hành nhỏ và thường xuyên giúp gì?
- [x] Mỗi lần có ít thay đổi nên dễ tìm lỗi và quay lại
- [ ] Không cần test nữa
- [ ] Giảm số người trong đội
- [ ] Bỏ được môi trường staging
> Đợt phát hành lớn dồn nhiều rủi ro vào một lúc.

## Vì sao chép file .csproj và restore trước khi chép code?
- [x] Để dùng lại cache khi chỉ đổi code
- [ ] Để image an toàn hơn
- [ ] Vì Docker bắt buộc
- [ ] Để giảm bộ nhớ khi chạy
> Layer thư viện chỉ làm lại khi file khai báo đổi.

## Build nhiều giai đoạn đem lại gì?
- [x] Image cuối không mang theo SDK
- [ ] Ứng dụng chạy nhanh gấp đôi
- [ ] Tự vá lỗ hổng
- [ ] Không cần .dockerignore
> Image nhỏ hơn và ít phần mềm thừa hơn.

## COPY một file bí mật rồi RUN rm file đó. Bí mật còn không?
- [x] Còn, trong layer trước
- [ ] Không, đã xóa hẳn
- [ ] Chỉ còn khi chạy bằng root
- [ ] Chỉ còn trên máy build
> Mỗi lệnh là một layer, layer cũ không mất đi.

## Container thoát với mã 137. Nghĩa thường gặp?
- [x] Bị SIGKILL, do hết bộ nhớ hoặc quá giờ tắt
- [ ] Thoát bình thường
- [ ] Sai cổng mạng
- [ ] Không tìm thấy lệnh
> 137 = 128 + 9, số 9 là SIGKILL.

## Trong container api, kết nối tới database ở container db bằng host nào?
- [x] db
- [ ] localhost
- [ ] 127.0.0.1
- [ ] host.local
> Trong mạng của Compose, tên dịch vụ là tên máy.

## depends_on không kèm điều kiện chờ tới khi nào?
- [x] Container kia bắt đầu chạy
- [ ] Database sẵn sàng nhận kết nối
- [ ] Healthcheck đạt
- [ ] Mọi bảng được tạo xong
> Muốn chờ sẵn sàng thì dùng service_healthy.

## Lệnh nào xóa cả dữ liệu trong volume?
- [x] docker compose down -v
- [ ] docker compose down
- [ ] docker compose stop
- [ ] docker compose restart
> Cờ -v xóa volume đã khai báo.

## Lỡ đẩy mật khẩu lên git. Việc đầu tiên?
- [x] Đổi mật khẩu đó
- [ ] Xóa file rồi commit
- [ ] Đổi repo sang riêng tư
- [ ] Viết lại lịch sử git
> Coi như đã lộ từ lúc push; dọn lịch sử làm sau.

## Tắt êm nghĩa là gì?
- [x] Ngừng nhận việc mới và làm xong việc dở khi nhận SIGTERM
- [ ] Tắt vào ban đêm
- [ ] Bỏ qua SIGTERM
- [ ] Khởi động lại ngay lập tức
> Nhờ đó cập nhật không cắt ngang request.
