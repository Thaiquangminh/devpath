---
title: Test tuần 1: Kernel, file và dòng lệnh
---

## Chương trình chạy bằng root thì chạy ở chế độ nào của CPU?
- [x] User mode, vẫn phải gọi kernel qua system call
- [ ] Kernel mode, vì root được tin cậy
- [ ] Kernel mode mỗi khi chương trình cần đụng tới phần cứng
- [ ] User mode, nhưng được đọc thẳng đĩa
> root chỉ khiến kernel gần như luôn đồng ý yêu cầu.

## Vì sao đọc từng byte một rất chậm?
- [x] Mỗi lần gọi phải chuyển vào kernel và quay ra
- [ ] Đĩa chỉ đọc được từng byte một
- [ ] Page cache bị tắt khi đọc nhỏ
- [ ] Mỗi byte tốn riêng một lần tìm và đọc trên đĩa
> Gom vào bộ đệm để gọi ít lần hơn.

## Xóa một file log lớn mà đĩa không trống ra vì sao?
- [x] Còn tiến trình đang mở file đó
- [ ] Đĩa chưa chạy `fsync` sau khi xóa
- [ ] File còn nằm trong page cache
- [ ] File log được nén ngầm
> Dữ liệu chỉ mất khi không còn tên và không ai mở.

## Để đọc một file, cần quyền gì trên các thư mục cha?
- [x] Quyền x trên mọi thư mục cha
- [ ] Quyền r trên mọi thư mục cha
- [ ] Quyền r và w trên thư mục chứa
- [ ] Chỉ cần quyền trên chính file
> Thiếu x ở một cấp là bị từ chối. Kiểm tra bằng namei -l.

## Còn dung lượng mà vẫn báo No space left on device thì nên xem gì?
- [x] df -i để xem inode
- [ ] du -sh để tìm thư mục lớn
- [ ] free -h để xem bộ nhớ
- [ ] lsblk để xem phân vùng
> Quá nhiều file nhỏ làm hết inode trước khi hết chỗ.

## Muốn đường ống báo lỗi khi lệnh đứng trước hỏng thì dùng gì?
- [x] set -o pipefail
- [ ] set -e
- [ ] set -u
- [ ] trap ERR
> Mặc định mã thoát là của lệnh cuối cùng.

## Cách chống hai bản của một script chạy chồng nhau?
- [x] flock trên một file khóa
- [ ] Kiểm `ps | grep` tên script
- [ ] Ghi file `.pid` rồi kiểm có tồn tại
- [ ] Đặt `sleep` ở đầu script
> Kernel tự nhả khóa kể cả khi tiến trình bị kill -9.

## Vì sao ghi ra file tạm rồi mới đổi tên?
- [x] Đổi tên trong cùng hệ thống file là nguyên tử
- [ ] Ghi vào file tạm nhanh hơn ghi thẳng
- [ ] Đổi tên tự gọi `fsync` cho dữ liệu
- [ ] File tạm không tốn inode
> Người đọc chỉ thấy bản cũ trọn vẹn hoặc bản mới trọn vẹn.

## Chương trình đọc file trên đĩa chậm. Trong lúc chờ, kernel làm gì với tiến trình?
- [x] Cho ngủ và để CPU chạy việc khác
- [ ] Để nó quay vòng hỏi đĩa tới khi xong
- [ ] Ghi nó ra swap
- [ ] Kết thúc rồi khởi động lại khi có dữ liệu

> Đó là system call chặn.

## `EPERM` khác `EACCES` thường ở chỗ nào?
- [x] Thao tác bị cấm, cần root hay capability
- [ ] Không tìm thấy file cần mở
- [ ] Bị từ chối do bit quyền của file
- [ ] Hết số file được mở

> `EACCES` là thiếu quyền trên file hay thư mục.

## Máy chạy kernel 6, container dùng userland Ubuntu 18.04 vẫn chạy. Vì sao?
- [x] Giao diện system call rất ổn định
- [ ] Container mang theo kernel Ubuntu 18.04
- [ ] Docker giả lập kernel cũ cho container
- [ ] Kernel 6 tự chuyển sang chế độ 18.04

> Chương trình cũ vẫn chạy trên kernel mới.

## Hai tên là hard link của một file, xóa một tên. Điều gì đúng?
- [x] Dữ liệu vẫn đọc được qua tên còn lại
- [ ] Dữ liệu bị xóa, tên kia thành link gãy
- [ ] Tên còn lại trở thành bản sao mới
- [ ] Không đọc được tới khi gắn lại

> Dữ liệu chỉ mất khi số link về 0 và không ai còn mở.

## Người dùng không có quyền ghi vào file nhưng có `wx` trên thư mục chứa nó. Làm được gì?
- [x] Xóa hoặc đổi tên file đó
- [ ] Đọc và sửa nội dung file đó
- [ ] Đổi quyền của file đó
- [ ] Không làm được gì với file đó

> Tên nằm trong thư mục (trừ khi có bit sticky).

## `umask 077` rồi tạo file chứa khóa. Quyền thường là?
- [x] `600`
- [ ] `644`
- [ ] `700`
- [ ] `077`

> `666` bỏ các bit `077` còn `600`.

## Quyền file đúng hết mà dịch vụ vẫn bị từ chối. Xem tiếp ở đâu?
- [x] SELinux hoặc AppArmor
- [ ] `umask` của shell
- [ ] `/etc/sudoers`
- [ ] `ulimit -n`

> Lớp chính sách bổ sung có thể chặn dù `rwx` cho phép.

## Script cần so kết quả hai lệnh mà không tạo file tạm. Viết thế nào?
- [x] `diff <(lệnh1) <(lệnh2)`
- [ ] `diff lệnh1 lệnh2`
- [ ] `lệnh1 | diff lệnh2`
- [ ] `diff $(lệnh1) $(lệnh2)`

> `<( )` coi kết quả lệnh như một file. `$(...)` đưa nội dung thành tham số, không thành file.

## Đường ống xử lý file 100 GB chỉ tốn vài MB RAM. Nhờ đâu?
- [x] Bộ đệm có hạn, bên nhanh phải chờ
- [ ] Đường ống ghi dữ liệu tạm ra đĩa
- [ ] Shell nén dữ liệu giữa các lệnh
- [ ] Mỗi lệnh chỉ đọc đầu file

> Áp lực ngược có sẵn.

## `rm -rf "$DIR/"*` khi `DIR` chưa đặt. Hàng rào nào chắc?
- [x] `"${DIR:?}"` và `set -u`
- [ ] `set -e`
- [ ] `rm -i` trong script
- [ ] `"$DIR"` bọc nháy kép

> Script dừng thay vì xóa từ gốc.

## Muốn truyền mật khẩu cho công cụ trong script. Cách ít lộ hơn?
- [x] Qua stdin hoặc file quyền `600`
- [ ] Biến trong tham số `--password=`
- [ ] Ghi thẳng vào script rồi `chmod 755`
- [ ] In ra log để kiểm lại

> Tham số dòng lệnh ai cũng xem được qua `ps`.

## Script sao lưu 400 dòng, gọi API phân trang và xử lý JSON lồng nhau. Nên?
- [x] Viết lại bằng C# hoặc Python
- [ ] Tách thành nhiều file Bash nhỏ
- [ ] Thêm `set -euo pipefail` là đủ
- [ ] Dùng `awk` phân tích JSON

> Bash giỏi nối chương trình, không giỏi cấu trúc dữ liệu.
