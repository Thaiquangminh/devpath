---
title: Test tuần 2: Tiến trình, CPU và bộ nhớ
---

## Mã thoát 137 nghĩa là gì?
- [x] Tiến trình bị SIGKILL, thường do hết bộ nhớ hoặc bị ép dừng
- [ ] Không tìm thấy lệnh
- [ ] Chương trình tự báo lỗi 137
- [ ] Dừng êm sau SIGTERM
> 137 = 128 + 9.

## Xử lý zombie bằng cách nào?
- [x] Sửa hoặc dừng tiến trình cha
- [ ] kill -9 zombie
- [ ] Tăng RAM
- [ ] Xóa file trong /proc
> Zombie đã chết, chỉ còn chờ cha gọi wait.

## Vì sao container dùng sh làm PID 1 thường tắt mất đủ 10 giây?
- [x] PID 1 không có hành vi mặc định với SIGTERM nên tín hiệu bị bỏ qua
- [ ] Docker luôn chờ 10 giây
- [ ] sh đang nén log
- [ ] Mạng chậm
> Dùng dạng mảng cho CMD, exec, hoặc --init.

## Load cao nhưng CPU rảnh thường do đâu?
- [x] Nhiều task đang chờ đĩa hoặc NFS
- [ ] Đồng hồ sai
- [ ] Quá nhiều zombie
- [ ] Swap đã tắt
> Linux tính cả task ngủ không ngắt được vào load.

## p99 cao trong khi CPU trung bình của pod thấp, nên kiểm tra gì trước?
- [x] Số lần bị throttle trong cpu.stat
- [ ] Kích thước image
- [ ] Số inode
- [ ] Phiên bản kernel
> Hết hạn mức trong chu kỳ thì mọi luồng bị đóng băng.

## Cột nào của free cho biết còn dùng được bao nhiêu bộ nhớ?
- [x] available
- [ ] free
- [ ] shared
- [ ] used
> Page cache trả lại được khi cần.

## Ứng dụng biến mất không có log lỗi, nên tìm ở đâu?
- [x] Log của kernel, tìm Killed process
- [ ] Lịch sử shell
- [ ] /etc/passwd
- [ ] Thư mục /tmp
> OOM killer dùng SIGKILL nên ứng dụng không kịp ghi gì.

## Cách phổ biến nhất để tránh deadlock khi cần hai khóa?
- [x] Luôn lấy khóa theo một thứ tự cố định
- [ ] Dùng khóa lớn hơn
- [ ] Tăng số luồng
- [ ] Bỏ qua lỗi và chạy lại
> Thứ tự thống nhất phá vòng chờ.
