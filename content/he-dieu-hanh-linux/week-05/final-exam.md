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
