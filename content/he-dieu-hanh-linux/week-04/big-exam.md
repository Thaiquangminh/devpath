---
title: Bài test lớn: từ kernel tới dịch vụ
---

<!-- exercise -->
Thời gian 75 phút. Phần B làm trong lab.

**A. Giải thích (mỗi câu 2 điểm)**
1. Người dùng `web` không đọc được `/srv/app/conf/a.json` dù file có quyền `644`. Nêu cách tìm nguyên nhân bằng một lệnh.
2. Phân biệt mã thoát 137 và 143. Mỗi mã gợi ý điều gì khi phát hành phiên bản mới?
3. `free` còn 120 MB, `available` 6 GB, `si/so` bằng 0. Có đáng lo không?
4. Vì sao database fsync nhật ký tuần tự thay vì fsync từng trang dữ liệu?
5. Sửa `limits.conf` mà dịch vụ vẫn báo `Too many open files`. Hai việc cần kiểm tra?

**B. Thực hành (mỗi câu 5 điểm)**
6. Viết unit cho một script Python hoặc ứng dụng của bạn: user riêng, tự khởi động lại, tối đa 200 MB, chỉ ghi được vào `/var/lib/<tên>`. Chứng minh từng yêu cầu bằng một lệnh.
7. Viết timer chạy script sao lưu ở bài 4 mỗi ngày lúc 02:30 giờ Việt Nam, chạy bù khi máy tắt, và một lệnh báo động khi quá 26 giờ không có bản mới.

**C. Bổ sung (mỗi câu 3 điểm)**
8. Ổ đĩa báo đầy nhưng `du -sh /` chỉ ra ít hơn nhiều. Nêu hai nguyên nhân và lệnh kiểm tra.
9. Một tiến trình ở trạng thái `D` không giết được bằng `kill -9`. Vì sao và nhìn gì tiếp?

### Phần bổ sung

10. Một API chạy vài ngày thì báo `Too many open files`. Viết quy trình tìm gốc và cách sửa tạm trong lúc chờ.
11. Ổ `/var` đầy lúc 3 giờ sáng trên máy database. Viết từng bước, nêu thứ tuyệt đối không làm.
12. Container .NET có `--cpus 1 --memory 512m`, p99 cao và thỉnh thoảng biến mất. Nêu cách kiểm từng hiện tượng.
13. Thiết kế việc đưa một máy chủ mới vào dùng: tài khoản, SSH, cập nhật, dịch vụ, log, sao lưu.
14. `systemctl stop` một dịch vụ luôn mất đúng 90 giây mới xong. Giải thích, cách xác nhận và cách sửa.
15. Một tài khoản triển khai cần khởi động lại đúng một dịch vụ mà không được cấp quyền root đầy đủ. Viết cách cấp quyền, cách kiểm và một bẫy cần tránh.

<!-- answer -->
Tổng 20 điểm, đạt từ 14.

**A.**
1. `namei -l /srv/app/conf/a.json`: tìm thư mục cha thiếu quyền `x` cho `web`. Nếu quyền đều đúng thì xem ACL, SELinux hoặc AppArmor.
2. 137 là SIGKILL: hết bộ nhớ, hoặc không dừng kịp trong thời gian cho phép. 143 là chết vì SIGTERM: nhận tín hiệu nhưng chưa có xử lý dừng êm, việc đang dở có thể bị bỏ.
3. Không. Phần lớn RAM đang làm page cache và lấy lại được.
4. Ghi tuần tự một chỗ, gộp được nhiều giao dịch vào một fsync; các trang nằm rải rác được ghi sau và dựng lại được từ nhật ký.
5. `cat /proc/<pid>/limits` xem giới hạn thật; `LimitNOFILE` trong unit của systemd. Sau đó đếm fd theo thời gian để loại trừ rò rỉ.

**B.**
6. Cần `User=`, `Restart=on-failure`, `MemoryMax=200M`, `ProtectSystem=strict` cùng `StateDirectory=<tên>` (systemd tự tạo thư mục, đặt đúng chủ và cho phép ghi). Chứng minh: `ps -o user= -p <pid>`; `kill -9` rồi xem PID mới; `cat /sys/fs/cgroup/system.slice/<tên>.service/memory.max`; ghi thử vào `/etc` phải bị từ chối.
7. `OnCalendar=*-*-* 02:30:00 Asia/Ho_Chi_Minh`, `Persistent=true`, `WantedBy=timers.target`, đã `enable --now`. Báo động: `find kho -name 'backup-*' -mmin -1560 | grep -q . || echo BÁO ĐỘNG` (26 giờ = 1.560 phút).

**C. Bổ sung**

8. File đã xóa còn đang mở (`lsof +L1`); hết inode (`df -i`); hoặc file bị che dưới một điểm mount. Mỗi nguyên nhân đúng kèm lệnh được 1,5 điểm.
9. Đang chờ I/O trong kernel nên chưa xử lý tín hiệu. Xem `cat /proc/<pid>/stack` (root), `dmesg`, và ổ đĩa hoặc mount mạng mà nó đang chờ.

### Phần bổ sung: đáp án và cách chấm

Mỗi câu 4 điểm, tổng phần này 24, đạt từ 17.

10. Xem `/proc/<pid>/limits` và đếm fd theo thời gian (1); phân loại fd, xem trạng thái socket bằng `ss` (1); tìm chỗ không đóng tài nguyên hoặc tạo `HttpClient` mỗi request (1); tạm nâng `LimitNOFILE` hoặc khởi động lại có kế hoạch, hiểu rằng chỉ lùi ngày hỏng (1).
11. `df -h`, `df -i`, `du -x`, `lsof +L1` (1); giải phóng an toàn: log cũ, cache gói, `truncate` log đang mở (1); không xóa tay file trong thư mục dữ liệu hay `pg_wal`, tìm replication slot hoặc archive lỗi (1); sau đó mở rộng ổ, cảnh báo theo tốc độ, tách ổ (1).
12. p99: `nr_throttled`, `throttled_usec` trong `cpu.stat`, số luồng (1); đổi giới hạn hoặc giảm việc song song (1). Biến mất: mã thoát 137, `dmesg`, `memory.events` (1); xem working set, heap 75%, rò rỉ hay thiếu trần (1).
13. Tài khoản riêng, sudo theo lệnh, SSH chỉ khóa và cấm root (1); vá tự động, tường lửa, tắt thứ không dùng (1); unit chạy user riêng có giới hạn, `enable --now`, log journald có trần và gửi ra ngoài (1); sao lưu ra nơi khác, thử khôi phục, cảnh báo khi quá cũ, toàn bộ ghi thành mã (1).
14. Tiến trình không xử lý SIGTERM nên systemd chờ hết `TimeoutStopSec` (mặc định 90 giây) rồi gửi SIGKILL (1). Xác nhận bằng `journalctl -u` thấy hết giờ và bị kill (1). Kiểm xem script bọc ngoài có `exec` tiến trình chính không, để tín hiệu tới đúng chỗ (1). Thêm xử lý dừng êm; hạ timeout chỉ là che triệu chứng (1).
15. Luật `sudoers` qua `visudo` chỉ cho đúng lệnh `systemctl restart <tên>.service`, đường dẫn đầy đủ (2). Kiểm bằng `sudo -l -U <user>` và thử một lệnh khác phải bị từ chối (1). Tránh ký tự đại diện, hoặc cho sửa file unit hay script mà root sẽ chạy (1).
