---
title: Test tuần 3: File descriptor, đĩa và I/O
---

## Sửa limits.conf mà dịch vụ systemd vẫn giới hạn cũ, vì sao?
- [x] Dịch vụ systemd dùng LimitNOFILE trong unit
- [ ] Phải tắt SELinux
- [ ] Cần cài lại kernel
- [ ] limits.conf chỉ áp cho root
> limits.conf do PAM áp dụng khi đăng nhập.

## Dấu hiệu chắc nhất của rò rỉ file descriptor?
- [x] Số mục trong /proc/pid/fd tăng đều theo thời gian
- [ ] CPU cao
- [ ] Bộ nhớ trống giảm
- [ ] Load average cao
> Nâng giới hạn chỉ lùi ngày hỏng.

## Lệnh write thành công nghĩa là dữ liệu đã ở đâu?
- [x] Trong page cache của kernel
- [ ] Trên đĩa chắc chắn
- [ ] Trong bộ đệm của ứng dụng
- [ ] Trong journal
> Phải fsync mới chắc sau khi mất điện.

## Vì sao nhiều kết nối cùng commit lại đạt thông lượng cao hơn?
- [x] Một lần fsync được gộp cho nhiều giao dịch
- [ ] Đĩa quay nhanh hơn
- [ ] Mỗi kết nối có ổ riêng
- [ ] Kernel bỏ qua fsync
> Đó là group commit.

## Ưu điểm chính của epoll so với select?
- [x] Chi phí theo số kết nối đang hoạt động, không theo tổng số
- [ ] Dùng được cho file trên đĩa
- [ ] Không cần system call
- [ ] Tự động chạy nhiều luồng
> Danh sách được đăng ký một lần và kernel giữ lại.

## Điều cấm kỵ trong một vòng lặp sự kiện đơn luồng?
- [x] Chạy việc chặn hoặc tính toán lâu
- [ ] Mở hơn 100 kết nối
- [ ] Gửi dữ liệu nhỏ
- [ ] Dùng JSON
> Mọi khách cùng phải chờ việc đó.

## Đĩa đầy do một log đang được ghi, nên làm gì?
- [x] truncate file về 0
- [ ] rm file đó
- [ ] Đổi tên file
- [ ] Đổi quyền file
> rm không trả chỗ khi tiến trình còn mở file.

## Vì sao fstab nên dùng UUID và nofail?
- [x] Tên thiết bị có thể đổi, và thiếu ổ phụ không làm máy kẹt lúc khởi động
- [ ] Để mount nhanh hơn
- [ ] Để mã hóa ổ
- [ ] Vì ext4 bắt buộc
> Kiểm tra bằng findmnt --verify trước khi khởi động lại.
