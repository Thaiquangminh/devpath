---
title: Bài test cuối khóa: Hệ điều hành và Linux
---

<!-- exercise -->
Thời gian 100 phút. Phần C làm trong lab, không tra bài.

**A. Giải thích ngắn (mỗi câu 2 điểm)**
1. Vì sao xóa file log 40 GB mà `df` không đổi? Cách giải phóng mà không khởi động lại ứng dụng?
2. `write()` trả về thành công, máy mất điện. Dữ liệu còn không?
3. Load 40 trên máy 8 lõi, CPU 12%. Đọc thế nào?
4. Container chỉ là gì, nói bằng ba khái niệm của kernel?
5. Vì sao một luồng nginx phục vụ được hàng nghìn kết nối?

**B. Tình huống (mỗi câu 4 điểm)**
6. Pod .NET giới hạn 512 MB, 1 CPU: thỉnh thoảng chết mã 137, p99 tăng vọt theo chu kỳ. Nêu giả thuyết và cách xác nhận cho **từng** hiện tượng.
7. Mỗi lần phát hành có khoảng 20 request lỗi 502. Mô tả trình tự dừng đúng, từ load balancer tới tiến trình.
8. Script sao lưu báo thành công suốt 3 tháng, hôm cần thì file rỗng. Kể ba lỗ hổng và cách bịt.

**C. Thực hành (mỗi câu 4 điểm)**
9. Từ `access.log` ở bài 3, trong 5 phút: IP đáng ngờ, phút có sự cố, đường dẫn bị ảnh hưởng, p99 của nó.
10. Nhờ người khác chạy `suco` với một số ngẫu nhiên. Tìm nguyên nhân trong 10 phút, viết bệnh án 5 dòng.

**D. Bổ sung (mỗi câu 3 điểm)**
11. `systemctl status` cho thấy dịch vụ khởi động lại liên tục rồi dừng hẳn với `start-limit-hit`. Giải thích và các bước xử lý.
12. Một script chạy tay thì đúng, chạy bằng timer thì lỗi `command not found`. Vì sao?

### Phần bổ sung

13. Máy chủ database bỗng chậm từ sáng nay. Viết 10 lệnh đầu tiên theo thứ tự và điều bạn tìm ở mỗi lệnh.
14. Một dịch vụ chạy tốt ba ngày rồi treo, CPU gần 0, không log. Nêu hai giả thuyết và cách chụp bằng chứng trước khi khởi động lại.
15. Viết kế hoạch diễn tập "máy chủ biến mất", gồm thứ cần chuẩn bị, các bước và tiêu chí đạt.
16. Đĩa đầy inode do thư mục phiên làm việc. Nêu cách xác nhận, dọn an toàn và phòng tái diễn.
17. Sau khi khởi động lại máy, API không tự lên dù hôm qua vẫn chạy. Nêu các khả năng và lệnh kiểm từng cái.
18. Một người lỡ `chmod -R 777` lên thư mục ứng dụng trên máy chủ. Đánh giá rủi ro, cách khôi phục và cách phòng.

<!-- answer -->
Tổng 30 điểm, đạt từ 21.

**A.** (1) Tiến trình còn mở file; `lsof +L1`, rồi `: > /proc/<pid>/fd/<n>`. (2) Không chắc: mới ở page cache, cần `fsync`. (3) Khoảng 40 task đang chạy hoặc kẹt I/O; CPU thấp nên nghi đĩa hoặc NFS, xem trạng thái `D`. (4) Namespace (nhìn thấy gì), cgroup (dùng được bao nhiêu), overlayfs (hệ thống file nào), dùng chung kernel. (5) Socket không chặn cùng epoll: chỉ xử lý kết nối đang có dữ liệu.

**B.**
6. Mã 137: OOM, xác nhận bằng `OOMKilled` hoặc `memory.events`; hoặc bị ép dừng khi quá thời gian. p99: throttle khi GC chạy nhiều luồng, xác nhận bằng `nr_throttled`, `throttled_usec` và đối chiếu thời điểm GC. Phải tách hai hiện tượng, đừng gán chung một nguyên nhân.
7. Đánh dấu không sẵn sàng → chờ load balancer ngừng gửi (vài giây) → SIGTERM → ngừng nhận mới, làm nốt → đóng kết nối → thoát 0, tất cả trong thời gian ân hạn. Kiểm tra PID 1 có nhận tín hiệu không.
8. Thiếu `pipefail` nên lỗi của `pg_dump` bị che; không kiểm tra kích thước và nội dung; không bao giờ khôi phục thử. Cộng thêm: không có dấu mốc để báo khi không chạy.

**C.**
9. `203.0.113.9` dò `/login`; 08:30–08:31; `/api/orders`; p99 khoảng 1.550 ms.
10. Chấm theo: triệu chứng đúng (1), lệnh chứng minh (1), nguyên nhân (1), cách phòng cụ thể (1).

**D. Bổ sung**

11. Nó thoát quá nhiều lần trong một khoảng nên systemd ngừng thử. Đọc `journalctl -u`, sửa nguyên nhân gốc, rồi `systemctl reset-failed` và khởi động lại.
12. Môi trường khác: `PATH` ngắn, không nạp file cấu hình shell, thư mục làm việc khác. Dùng đường dẫn đầy đủ hoặc khai báo `Environment=` trong unit.

### Phần bổ sung: đáp án và cách chấm

Mỗi câu 3 điểm, tổng phần này 18, đạt từ 13.

13. `uptime`, `dmesg`, `vmstat`, `mpstat`, `pidstat`, `iostat`, `free`, `sar`, `ss`, `df`; nêu đúng điều cần nhìn (2) theo thứ tự hợp lý và có hỏi "vừa đổi gì" (1).
14. Deadlock hoặc cạn thread pool, hoặc chờ một dịch vụ ngoài không có timeout (1). Chụp stack các luồng vài lần, `ss -tanp`, `/proc/<pid>/status`, `strace` ngắn (1). Giữ một máy ngoài load balancer để điều tra (1).
15. Chuẩn bị: mã thiết lập, bản sao lưu ở nơi khác, bí mật lấy lại được, tài liệu (1). Bước: dựng máy mới, chạy script, khôi phục, đổi địa chỉ, kiểm tra (1). Đạt khi người khác làm theo được trong thời gian mục tiêu và mức mất dữ liệu nằm trong giới hạn (1).
16. `df -i` rồi đếm file theo thư mục (1). Xóa file cũ theo tuổi bằng `find ... -mtime ... -delete` sau khi xem danh sách trước (1). Đặt hạn cho phiên, việc dọn định kỳ, cảnh báo inode (1).
17. Unit chưa `enable` (`systemctl is-enabled`) (1). Khởi động sớm hơn mạng hoặc ổ đĩa, database (`journalctl -b -u`, xem `After=`, `Wants=`, `Restart=`) (1). Phụ thuộc vào thứ chỉ làm tay: mount không có trong `fstab`, biến môi trường hay tiến trình chạy trong phiên SSH (1).
18. Ai cũng sửa được mã và đọc được bí mật, nên coi bí mật đã lộ; SSH và một số dịch vụ còn từ chối file khóa quá mở (1). Khôi phục quyền đúng bằng cách triển khai lại hoặc theo quyền từ bản chuẩn, đổi bí mật (1). Phòng: ứng dụng chạy user riêng, quyền đặt trong mã triển khai, không sửa tay trên máy chủ (1).
