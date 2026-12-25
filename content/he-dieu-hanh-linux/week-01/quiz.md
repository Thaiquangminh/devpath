---
title: Test tuần 1: Kernel, file và dòng lệnh
---

## Chương trình chạy bằng root thì chạy ở chế độ nào của CPU?
- [x] User mode, vẫn phải gọi kernel qua system call
- [ ] Kernel mode
- [ ] Không thuộc chế độ nào
- [ ] Cả hai cùng lúc
> root chỉ khiến kernel gần như luôn đồng ý yêu cầu.

## Vì sao đọc từng byte một rất chậm?
- [x] Mỗi lần gọi phải chuyển vào kernel và quay ra
- [ ] Đĩa chỉ đọc được 1 byte mỗi lần
- [ ] Kernel giới hạn tốc độ
- [ ] Bộ nhớ bị phân mảnh
> Gom vào bộ đệm để gọi ít lần hơn.

## Xóa một file log lớn mà đĩa không trống ra vì sao?
- [x] Còn tiến trình đang mở file đó
- [ ] Lệnh rm bị lỗi
- [ ] File nằm trong thùng rác
- [ ] Phải khởi động lại máy
> Dữ liệu chỉ mất khi không còn tên và không ai mở.

## Để đọc một file, cần quyền gì trên các thư mục cha?
- [x] Quyền x trên mọi thư mục cha
- [ ] Quyền w trên thư mục gốc
- [ ] Quyền r trên file là đủ
- [ ] Quyền sở hữu thư mục
> Thiếu x ở một cấp là bị từ chối. Kiểm tra bằng namei -l.

## Còn dung lượng mà vẫn báo No space left on device thì nên xem gì?
- [x] df -i để xem inode
- [ ] free -m để xem bộ nhớ
- [ ] uptime để xem tải
- [ ] ulimit -n
> Quá nhiều file nhỏ làm hết inode trước khi hết chỗ.

## Muốn đường ống báo lỗi khi lệnh đứng trước hỏng thì dùng gì?
- [x] set -o pipefail
- [ ] set -x
- [ ] 2>&1
- [ ] xargs -0
> Mặc định mã thoát là của lệnh cuối cùng.

## Cách chống hai bản của một script chạy chồng nhau?
- [x] flock trên một file khóa
- [ ] Kiểm tra file pid do script tự tạo
- [ ] Dùng sleep ngẫu nhiên
- [ ] Đặt tên script khác nhau
> Kernel tự nhả khóa kể cả khi tiến trình bị kill -9.

## Vì sao ghi ra file tạm rồi mới đổi tên?
- [x] Đổi tên trong cùng hệ thống file là nguyên tử
- [ ] File tạm được nén sẵn
- [ ] Đổi tên nhanh hơn ghi
- [ ] Để tránh bị sao lưu
> Người đọc chỉ thấy bản cũ trọn vẹn hoặc bản mới trọn vẹn.
