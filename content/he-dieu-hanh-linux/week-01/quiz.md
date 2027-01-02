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

## Chương trình xử lý gọi `write` cho từng dòng log, `sy` cao. Đổi nào giảm nhiều nhất?
- [x] Đệm lại và ghi theo khối
- [ ] Ghi log sang thư mục `/tmp`
- [ ] Mở file với quyền rộng hơn
- [ ] Rút ngắn tên file log

> Số system call là thứ đắt, không phải vị trí file.

## Binary Go hoặc C biên dịch trên Ubuntu chép sang Alpine báo `not found`. Cách xác nhận?
- [x] Dùng `file` xem trình nạp nó cần
- [ ] Dùng `chmod +x` rồi chạy lại
- [ ] Dùng `ls -i` xem số inode của file đó
- [ ] Dùng `df` xem đĩa còn chỗ không

> Thứ "không tìm thấy" thường là trình nạp của glibc mà Alpine không có.

## Tiến trình nhận `EACCES` khi mở file. `strace` giúp thêm được gì so với thông báo của ứng dụng?
- [x] Đường dẫn thật mà nó cố mở
- [ ] Nội dung file nó muốn đọc
- [ ] Mật khẩu của chủ sở hữu file
- [ ] Dòng mã nguồn đã gọi lệnh mở

> Ứng dụng thường nuốt đường dẫn; `openat` trong strace cho thấy chính xác.

## `ln -s /data/app/v2 current` khi `current` đã trỏ tới thư mục `v1`. Điều gì dễ xảy ra?
- [x] Tạo link mới nằm bên trong `v1`
- [ ] Thay `current` sang `v2` ngay
- [ ] Báo lỗi vì không link được thư mục
- [ ] Xóa `v1` rồi trỏ sang `v2`

> `ln` đi theo link tới thư mục. Cần `-sfn`, hoặc tạo link tạm rồi `mv -T`.

## Backup dùng `cp` vào thư mục mà mỗi file là hard link của bản gốc. Sửa bản gốc tại chỗ thì sao?
- [x] Bản "sao lưu" đổi theo
- [ ] Bản sao lưu giữ nội dung cũ
- [ ] Kernel tự tách hai bản ra
- [ ] Lệnh sửa bị từ chối

> Hard link là cùng một inode, không phải bản sao.

## `grep X f | wc -l || echo lỗi` không in `lỗi` dù `f` không tồn tại. Vì sao?
- [x] Mã thoát của ống là của `wc`
- [ ] `grep` không báo lỗi khi thiếu file
- [ ] `||` chỉ dùng được trong `if`
- [ ] `wc` đọc thẳng file `f`

> Không có `pipefail` thì chỉ lệnh cuối quyết định.

## Cron chạy `cd /data/x; rm -rf ./*`. Thư mục `/data/x` bị đổi tên. Cách chặn?
- [x] Dùng `cd /data/x || exit 1`
- [ ] Thêm `-v` để in file bị xóa
- [ ] Chạy cron bằng user khác giờ khác
- [ ] Đổi `./*` thành `*`

> `cd` lỗi thì lệnh sau chạy ở thư mục hiện hành. Phải dừng ngay.

## Vì sao script sao lưu nên ghi vào `f.tmp` rồi `mv f.tmp f`?
- [x] Người đọc không bao giờ thấy file dở
- [ ] `mv` nén dữ liệu nhỏ hơn
- [ ] File tạm không tốn inode
- [ ] `mv` tự kiểm tra nội dung trước khi thay

> Đổi tên trong cùng hệ thống file là nguyên tử.

## `echo "$PWD"` trong script cron in `/home/u` dù script nằm ở `/opt/app`. Hệ quả?
- [x] Đường dẫn tương đối trong script sẽ trỏ sai
- [ ] Cron chạy script bằng một shell không hỗ trợ
- [ ] Script không có quyền đọc thư mục của nó
- [ ] Biến `PWD` bị cron đặt ngẫu nhiên mỗi lần

> Cron chạy từ thư mục nhà; hãy `cd` hoặc dùng đường dẫn tuyệt đối.

## Lệnh `find /var/log -mtime +7 -delete`. Trước khi chạy thật nên?
- [x] Chạy với `-print` để xem danh sách
- [ ] Thêm `-f` để bỏ qua câu hỏi xác nhận
- [ ] Chạy bằng root cho khỏi thiếu quyền
- [ ] Đổi `-mtime` thành `-mmin` cho chính xác

> Xem trước rẻ hơn nhiều so với khôi phục.

## `sudo echo 1 > /proc/sys/x` báo `Permission denied`. Vì sao?
- [x] Chuyển hướng do shell thường thực hiện
- [ ] `sudo` không cho chạy lệnh `echo`
- [ ] `/proc` không ghi được kể cả root
- [ ] `echo` cần thêm tùy chọn `-e`

> Shell mở file trước khi `sudo` chạy. Dùng `| sudo tee`.

## Lệnh trả mã thoát 126. Ý nghĩa thường gặp?
- [x] Tìm thấy nhưng không thực thi được
- [ ] Không tìm thấy lệnh trong `PATH`
- [ ] Bị dừng bởi `Ctrl+C`
- [ ] Bị OOM killer giết

> 127 mới là không tìm thấy.

## Vì sao `ls | grep x` trong script nên thay bằng mẫu glob?
- [x] Tên file lạ làm việc phân tích `ls` sai
- [ ] `ls` không chạy được bên trong script
- [ ] Glob nhanh hơn vì dùng nhiều lõi CPU
- [ ] `grep` không đọc được từ đường ống

> `ls` là để người đọc.

## `head -c 1G /dev/zero | gzip | wc -c` không tốn 1 GB đĩa. Vì sao?
- [x] Dữ liệu chảy qua ống trong bộ nhớ nhỏ
- [ ] `gzip` tự xóa file tạm sau khi nén
- [ ] `/dev/zero` chỉ cho ra đúng một byte
- [ ] `wc` đọc trước rồi mới cho `head` chạy

> Không có file trung gian nào.

## Symlink `current -> v1`. `cat current/VERSION` sau khi xóa thư mục `v1`?
- [x] Báo không tồn tại
- [ ] Vẫn đọc được bản cũ
- [ ] Trả về nội dung rỗng
- [ ] Tự trỏ sang `v2`

> Symlink chỉ lưu đường dẫn, không giữ dữ liệu.

## Cần cho nhóm `ops` đọc một file mà không đổi chủ hay nhóm của nó. Dùng?
- [x] ACL bằng `setfacl`
- [ ] Bit sticky
- [ ] Hard link mới
- [ ] `umask` mới

> ACL thêm quyền cho đối tượng ngoài bộ ba chủ, nhóm, khác.
