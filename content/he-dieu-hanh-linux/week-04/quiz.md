---
title: Test tuần 4: Vận hành máy chủ Linux
---

## Khác nhau giữa systemctl start và enable?
- [x] start chạy ngay, enable để chạy khi khởi động máy
- [ ] start chạy khi boot, enable để chạy ngay lập tức
- [ ] start nạp lại unit, enable kích hoạt tự khởi động lại
- [ ] start dùng cho service, enable dùng cho timer
> Dùng enable --now để làm cả hai.

## After=postgresql.service có tác dụng gì?
- [x] Chỉ quy định thứ tự khởi động
- [ ] Kéo postgresql khởi động cùng dịch vụ này
- [ ] Chờ tới khi postgresql nhận kết nối
- [ ] Dừng dịch vụ khi postgresql dừng
> Kéo theo là việc của Wants và Requires. Ứng dụng vẫn phải tự thử lại.

## Script chạy tay được nhưng cron thì không, nghi ngờ gì đầu tiên?
- [x] Môi trường của cron gần như trống, PATH khác
- [ ] Cron không có quyền thực thi file đó
- [ ] Cron chạy script chậm quá thời hạn
- [ ] Cron dùng múi giờ khác nên lỗi
> Dùng đường dẫn đầy đủ và tự đặt biến cần thiết.

## Đổi tên file log mà ứng dụng vẫn ghi vào file cũ vì sao?
- [x] Nó giữ file descriptor trỏ tới inode
- [ ] logrotate khóa file mới không cho ghi
- [ ] Ứng dụng ghi theo đường dẫn đã lưu trong cache
- [ ] File mới thiếu quyền nên ứng dụng ghi tạm chỗ cũ
> Phải báo ứng dụng mở lại, hoặc dùng copytruncate.

## Lệnh nào làm mất các nhóm cũ của người dùng?
- [x] usermod -G nhóm user
- [ ] usermod -aG nhóm user
- [ ] gpasswd -a user nhóm
- [ ] usermod -l tên_mới user
> Thiếu -a là thay thế toàn bộ danh sách.

## Đã thêm khóa SSH mà vẫn bị từ chối, nguyên nhân hay gặp?
- [x] Quyền của thư mục nhà hoặc .ssh quá lỏng
- [ ] Khóa công khai phải đặt ở máy mình
- [ ] Khóa riêng chưa chép lên máy chủ
- [ ] `known_hosts` trên máy chủ thiếu dòng
> Lý do thật nằm trong log của sshd ở phía máy chủ.

## Namespace và cgroup khác nhau thế nào?
- [x] Namespace giới hạn thứ nhìn thấy, cgroup giới hạn thứ dùng được
- [ ] Namespace giới hạn thứ dùng được, cgroup giới hạn thứ nhìn thấy
- [ ] Namespace dành cho mạng, cgroup dành cho file
- [ ] Namespace do Docker tạo, cgroup do kernel tạo
> Ghép với một hệ thống file riêng là thành container.

## Xóa file bí mật ở lớp sau của Dockerfile có an toàn không?
- [x] Không, nó vẫn nằm ở lớp trước
- [ ] Có, lớp sau che mất file đó
- [ ] Có, nếu dùng `rm -f`
- [ ] Có, miễn là image đã được nén
> overlayfs chỉ che file ở lớp dưới.

## Dịch vụ cần tự chạy lại khi sập nhưng không chạy lại khi thoát bình thường. Đặt?
- [x] `Restart=on-failure`
- [ ] `Restart=always`
- [ ] `Restart=no`
- [ ] `RemainAfterExit=yes`

> `always` chạy lại cả khi mã 0. `always` chạy lại cả khi thoát bình thường.

## Cấu hình bí mật cho dịch vụ systemd nên đặt thế nào?
- [x] `EnvironmentFile` quyền `600` của root
- [ ] `Environment=` ghi thẳng trong unit ai cũng đọc được
- [ ] Tham số trên dòng `ExecStart`
- [ ] File `.env` trong thư mục mã nguồn

> Tham số dòng lệnh ai cũng xem được.

## Máy tự khởi động lại đêm qua. Xem log nào?
- [x] `journalctl -b -1`
- [ ] `journalctl -b 0`
- [ ] `journalctl -f`
- [ ] `dmesg` sau khi vừa bật máy

> Log của lần khởi động trước. `-b 0` và `dmesg` chỉ có lần khởi động hiện tại.

## Đổi `sshd_config` trên máy ở xa. Bước nào tránh tự khóa mình?
- [x] Giữ phiên cũ và thử bằng phiên mới
- [ ] Khởi động lại máy để nạp cấu hình mới
- [ ] Đóng phiên cũ rồi đăng nhập lại
- [ ] Tắt sshd trước khi sửa

> Kèm `sshd -t` trước khi reload.

## `apt-get update` xong mà phần mềm vẫn bản cũ. Vì sao?
- [x] Lệnh đó chỉ làm mới danh sách gói
- [ ] Lệnh đó chỉ nâng cấp gói bảo mật
- [ ] Phần mềm phải khởi động lại mới đổi bản
- [ ] Gói đã bị khóa nên `update` bỏ qua

> Cần `upgrade` hoặc `install`.

## Máy chủ thứ hai dựng tay khác máy đầu. Cách tránh?
- [x] Ghi việc thiết lập thành mã chạy lại được
- [ ] Chép lịch sử lệnh của máy đầu sang
- [ ] Ghi tài liệu từng bước và làm theo
- [ ] Cùng một người dựng cả hai máy

> cloud-init, Ansible, image dựng sẵn.

## Muốn biết một file cấu hình thuộc gói nào trên Ubuntu?
- [x] `dpkg -S`
- [ ] `apt-cache show`
- [ ] `which`
- [ ] `dpkg -L`

> `rpm -qf` là lệnh tương ứng bên RHEL. `dpkg -L` liệt kê file của một gói, chiều ngược lại.

## Đồng hồ hai máy lệch 5 phút. Hậu quả dễ gặp?
- [x] Log không ghép được, token và TOTP lỗi
- [ ] Chỉ cron chạy trễ 5 phút
- [ ] Database từ chối ghi mọi giao dịch
- [ ] DNS ngừng phân giải tên

> Giữ đồng bộ bằng chrony.

## Giới hạn `pids.max` cho container chủ yếu chống gì?
- [x] Sinh tiến trình vô hạn làm sập máy
- [ ] Một tiến trình ăn hết bộ nhớ
- [ ] Container mở quá nhiều file
- [ ] Tiến trình giành hết thời gian CPU

> Chặn "fork bomb".

## Vì sao cho người dùng vào nhóm `docker` cần cân nhắc như cấp root?
- [x] Họ mount được cả ổ máy chủ vào container
- [ ] Họ xem được log của mọi container
- [ ] Docker cấp cho họ UID 0 khi đăng nhập
- [ ] Họ tải được image từ registry công khai

> Root trong container với ổ gốc gắn vào là root máy chủ.

## `memory.events` của cgroup giúp biết điều gì?
- [x] Đã bị OOM bao nhiêu lần
- [ ] Đang dùng bao nhiêu byte lúc này
- [ ] Page cache đã chiếm bao nhiêu
- [ ] Giới hạn bộ nhớ là bao nhiêu

> Bằng chứng khi container bị giết vì bộ nhớ.

## Nginx xoay log xong, muốn nó mở file mới mà không dừng phục vụ. Cơ chế thường dùng?
- [x] Gửi tín hiệu yêu cầu mở lại file
- [ ] Khởi động lại nginx ngay sau khi xoay log
- [ ] Gửi `SIGKILL` cho worker
- [ ] Đợi nginx tự phát hiện file đổi tên

> Gọi trong `postrotate`.

## Sửa file `.service` rồi `restart` nhưng thay đổi không có tác dụng. Thiếu gì?
- [x] `systemctl daemon-reload`
- [ ] `systemctl restart --force`
- [ ] `systemctl enable`
- [ ] `journalctl --rotate`

> systemd giữ bản unit đã nạp.

## Dịch vụ `enable` rồi nhưng chưa chạy. Vì sao?
- [x] `enable` chỉ đặt chạy lúc khởi động
- [ ] `enable` cần thêm `daemon-reload` mới chạy
- [ ] `enable` chạy trễ sau 90 giây
- [ ] Dịch vụ bị `mask` sau khi enable

> Dùng `enable --now` để làm cả hai.

## Job cron cần mật khẩu database. Cách đặt ít lộ hơn?
- [x] File quyền `600` mà job đọc
- [ ] Viết thẳng vào dòng crontab
- [ ] Truyền qua tham số lệnh
- [ ] Đặt trong `/etc/profile`

> Dòng lệnh hiện trong `ps` và log.

## Đĩa log của journald phình. Giới hạn ở đâu?
- [x] `SystemMaxUse=` trong journald.conf
- [ ] Dòng `rotate` trong logrotate.conf
- [ ] `LimitFSIZE=` trong từng unit
- [ ] `MAILTO=` trong crontab

> journald tự quản kho log của nó.

## `ssh` vào máy được bằng khóa. Bước nào nên làm trước khi tắt đăng nhập mật khẩu?
- [x] Thử một phiên mới chỉ dùng khóa
- [ ] Đổi cổng SSH sang số khác
- [ ] Xóa `known_hosts` trên máy mình
- [ ] Khởi động lại máy chủ một lần

> Giữ phiên cũ để còn đường sửa.

## Container cần thêm quyền mount. Vì sao tránh `--privileged`?
- [x] Nó mở gần như mọi quyền lên kernel máy chủ
- [ ] Nó làm mọi thứ trong container chạy chậm đi
- [ ] Nó tắt cgroup giới hạn mạng
- [ ] Nó ép container dùng máy ảo riêng

> Cấp đúng capability cần thiết thay vì tất cả.

## Timer và cron: điểm nào timer hơn khi máy tắt lúc đến giờ?
- [x] `Persistent=true` chạy bù khi bật lại
- [ ] Timer vẫn chạy được khi máy đang tắt
- [ ] Cron xóa job bị lỡ khỏi crontab
- [ ] Timer không phụ thuộc đồng hồ

> Cron thường bỏ lần bị lỡ.

## `memory.high` đặt thấp hơn `memory.max`. Lợi ích?
- [x] Bị hãm lại trước khi chạm mức bị giết
- [ ] Được dùng quá `max` trong thời gian ngắn
- [ ] Tắt hẳn OOM killer cho nhóm
- [ ] Tăng gấp đôi page cache

> `high` là vùng đệm gây chậm thay vì giết.

## Sau khi sửa `sshd_config`, lệnh kiểm trước khi nạp lại?
- [x] `sshd -t`
- [ ] `ssh -V`
- [ ] `systemctl is-active ssh`
- [ ] `ssh-keygen -l`

> Kiểm cú pháp để không chết dịch vụ.

## Container dừng, dữ liệu database mất sạch khi tạo lại. Thiếu gì?
- [x] Volume cho thư mục dữ liệu
- [ ] Cờ `--restart=always` khi chạy
- [ ] Giới hạn bộ nhớ
- [ ] Healthcheck

> Lớp ghi mất theo container.

## Unit đặt `User=app` nhưng cần đọc file khóa `600` của root. Cách gọn?
- [x] `LoadCredential=` hoặc cấp quyền cho nhóm
- [ ] Đổi thành `User=root`
- [ ] `chmod 777` file khóa
- [ ] Chép nội dung khóa vào thẳng mã nguồn

> Giữ dịch vụ chạy không đặc quyền.

## Job phải chạy sau khi máy boot 5 phút. Dùng?
- [x] Timer với `OnBootSec=5min`
- [ ] Cron `5 * * * *`
- [ ] `sleep 300` trong `ExecStart` của boot
- [ ] `at` chạy tay

> Timer diễn đạt đúng ý.

## `journalctl` chỉ có log từ lần boot hiện tại. Muốn giữ?
- [x] Đặt journal lưu bền `Storage=persistent`
- [ ] Chạy `journalctl --vacuum-time`
- [ ] Tăng `rotate` của logrotate
- [ ] Đổi múi giờ máy

> Mặc định một số máy giữ trong RAM.

## Thêm user vào nhóm xong phiên hiện tại chưa có quyền. Vì sao?
- [x] Nhóm được nạp lúc đăng nhập
- [ ] `usermod` chạy chậm vài phút
- [ ] Cần khởi động lại máy
- [ ] Quyền nhóm chỉ áp cho file mới

> Đăng nhập lại.

## Image `FROM ubuntu` chạy trên máy Debian. Phần nào là Ubuntu?
- [x] Thư viện và công cụ user space
- [ ] Kernel đang chạy
- [ ] Driver phần cứng
- [ ] Bộ lập lịch CPU và quản lý nhớ

> Kernel là của máy chủ.

## Hai dịch vụ đều cần cổng 80 trên cùng máy. Cách chuẩn?
- [x] Reverse proxy chia theo tên miền
- [ ] Chạy cả hai bằng root
- [ ] Đặt `SO_REUSEADDR` là xong
- [ ] Dùng hai user khác nhau

> Một tiến trình nghe 80, chuyển vào cổng nội bộ.
