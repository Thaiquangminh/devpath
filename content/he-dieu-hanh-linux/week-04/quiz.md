---
title: Test tuần 4: Vận hành máy chủ Linux
---

## Khác nhau giữa systemctl start và enable?
- [x] start chạy ngay, enable để chạy khi khởi động máy
- [ ] Không khác nhau
- [ ] enable chạy nhanh hơn
- [ ] start chỉ dành cho root
> Dùng enable --now để làm cả hai.

## After=postgresql.service có tác dụng gì?
- [x] Chỉ quy định thứ tự khởi động
- [ ] Đảm bảo PostgreSQL đang nhận kết nối
- [ ] Tự cài PostgreSQL
- [ ] Khởi động lại khi PostgreSQL sập
> Kéo theo là việc của Wants và Requires. Ứng dụng vẫn phải tự thử lại.

## Script chạy tay được nhưng cron thì không, nghi ngờ gì đầu tiên?
- [x] Môi trường của cron gần như trống, PATH khác
- [ ] Đĩa đầy
- [ ] cron chỉ chạy script Python
- [ ] Thiếu RAM
> Dùng đường dẫn đầy đủ và tự đặt biến cần thiết.

## Đổi tên file log mà ứng dụng vẫn ghi vào file cũ vì sao?
- [x] Nó giữ file descriptor trỏ tới inode
- [ ] Hệ thống file bị lỗi
- [ ] Cần chạy sync
- [ ] Tên file nằm trong inode
> Phải báo ứng dụng mở lại, hoặc dùng copytruncate.

## Lệnh nào làm mất các nhóm cũ của người dùng?
- [x] usermod -G nhóm user
- [ ] usermod -aG nhóm user
- [ ] groupadd nhóm
- [ ] id user
> Thiếu -a là thay thế toàn bộ danh sách.

## Đã thêm khóa SSH mà vẫn bị từ chối, nguyên nhân hay gặp?
- [x] Quyền của thư mục nhà hoặc .ssh quá lỏng
- [ ] Khóa quá ngắn
- [ ] Máy chủ hết RAM
- [ ] Phải khởi động lại máy
> Lý do thật nằm trong log của sshd ở phía máy chủ.

## Namespace và cgroup khác nhau thế nào?
- [x] Namespace giới hạn thứ nhìn thấy, cgroup giới hạn thứ dùng được
- [ ] Namespace cho CPU, cgroup cho mạng
- [ ] Cả hai là một
- [ ] cgroup chỉ có trong Kubernetes
> Ghép với một hệ thống file riêng là thành container.

## Xóa file bí mật ở lớp sau của Dockerfile có an toàn không?
- [x] Không, nó vẫn nằm ở lớp trước
- [ ] Có, file bị xóa hẳn
- [ ] Có nếu dùng Alpine
- [ ] Có sau khi docker push
> overlayfs chỉ che file ở lớp dưới.
