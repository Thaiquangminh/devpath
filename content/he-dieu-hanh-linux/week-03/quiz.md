---
title: Test tuần 3: File descriptor, đĩa và I/O
---

## Sửa limits.conf mà dịch vụ systemd vẫn giới hạn cũ, vì sao?
- [x] Dịch vụ systemd dùng LimitNOFILE trong unit
- [ ] Phải khởi động lại máy thì limits.conf mới có hiệu lực
- [ ] limits.conf chỉ áp dụng cho tài khoản root
- [ ] `fs.file-max` đang đè lên limits.conf
> limits.conf do PAM áp dụng khi đăng nhập.

## Dấu hiệu chắc nhất của rò rỉ file descriptor?
- [x] Số mục trong /proc/pid/fd tăng đều theo thời gian
- [ ] `lsof` cho thấy tiến trình mở hàng trăm file
- [ ] Số fd mới cấp có giá trị lớn hơn 1.000
- [ ] Lỗi `Too many open files` xuất hiện đúng giờ cao điểm
> Nâng giới hạn chỉ lùi ngày hỏng.

## Lệnh write thành công nghĩa là dữ liệu đã ở đâu?
- [x] Trong page cache của kernel
- [ ] Đã được ghi bền trên đĩa
- [ ] Trong bộ đệm của ứng dụng gọi
- [ ] Trong journal của hệ thống file
> Phải fsync mới chắc sau khi mất điện.

## Vì sao nhiều kết nối cùng commit lại đạt thông lượng cao hơn?
- [x] Một lần fsync được gộp cho nhiều giao dịch
- [ ] Kernel chạy các commit trên nhiều nhân nên fsync nhanh hơn
- [ ] Mỗi kết nối được fsync riêng trên một hàng đợi của đĩa
- [ ] Các giao dịch bỏ qua fsync khi hàng đợi đông
> Đó là group commit.

## Ưu điểm chính của epoll so với select?
- [x] Chi phí theo số kết nối đang hoạt động, không theo tổng số
- [ ] Không giới hạn số fd vì epoll nhanh hơn select một hằng số
- [ ] Chạy được trên mọi hệ điều hành POSIX
- [ ] Đọc hộ dữ liệu vào bộ đệm trước khi báo
> Danh sách được đăng ký một lần và kernel giữ lại.

## Điều cấm kỵ trong một vòng lặp sự kiện đơn luồng?
- [x] Chạy việc chặn hoặc tính toán lâu
- [ ] Mở quá nhiều socket không chặn cùng lúc
- [ ] Đăng ký nhiều fd vào một instance epoll
- [ ] Dùng `await` cho thao tác mạng
> Mọi khách cùng phải chờ việc đó.

## Đĩa đầy do một log đang được ghi, nên làm gì?
- [x] truncate file về 0
- [ ] `rm` file log rồi tạo lại
- [ ] Đổi tên file log sang thư mục khác
- [ ] Nén file log ngay tại chỗ bằng `gzip`
> rm không trả chỗ khi tiến trình còn mở file.

## Vì sao fstab nên dùng UUID và nofail?
- [x] Tên thiết bị có thể đổi, và thiếu ổ phụ không làm máy kẹt lúc khởi động
- [ ] UUID giúp mount nhanh hơn, còn nofail bỏ qua fsck
- [ ] Tên thiết bị quá dài, còn nofail cho mount chỉ đọc
- [ ] UUID cho phép đổi hệ thống file mà khỏi sửa fstab, còn nofail bỏ kiểm lỗi
> Kiểm tra bằng findmnt --verify trước khi khởi động lại.

## Cha và con sau `fork` cùng đọc một fd đã mở trước đó. Điều gì xảy ra?
- [x] Chúng chung vị trí đọc nên chia nhau dữ liệu
- [ ] Mỗi bên đọc được toàn bộ file từ vị trí lúc fork
- [ ] Con đọc lại từ đầu file, cha đọc tiếp chỗ cũ
- [ ] Lệnh đọc của con lỗi vì fd thuộc về cha

> Cùng một open file description.

## Lệnh xem tiến trình nào đang giữ cổng 80?
- [x] `ss -ltnp`
- [ ] `ip route get`
- [ ] `ss -s`
- [ ] `df -h`

> `-l` socket đang nghe, `-p` kèm tiến trình. `ss -s` chỉ cho số tổng hợp, không cho biết tiến trình.

## Vừa `rm` nhầm file dữ liệu mà dịch vụ vẫn đang mở nó. Làm gì ngay?
- [x] Chép ra từ `/proc/<pid>/fd` trước khi dừng
- [ ] Dừng dịch vụ ngay để khỏi ghi đè lên chỗ cũ
- [ ] Khởi động lại máy để journal phục hồi file
- [ ] Chạy `fsck` trên phân vùng đang mount

> Dừng dịch vụ là mất hẳn.

## ext4 journaling bảo đảm gì sau mất điện ở chế độ mặc định?
- [x] Cấu trúc hệ thống file nhất quán
- [ ] Không mất byte nào đã `write`
- [ ] Mọi file giữ đúng nội dung mới nhất
- [ ] Các file được ghi trọn vẹn hoặc không ghi

> Metadata được journal; nội dung vẫn cần fsync.

## `%util` 100% nhưng `r_await` 0,3 ms trên NVMe. Đánh giá?
- [x] Chưa chắc đĩa đã hết sức
- [ ] Đĩa đã quá tải, cần thay ổ ngay
- [ ] Mỗi yêu cầu đang phải xếp hàng rất lâu
- [ ] NVMe đang lỗi nên báo sai cả hai số

> SSD xử lý song song nên `%util` không nói hết.

## 10.000 kết nối, chỉ 5 cái có dữ liệu. epoll lợi ở đâu?
- [x] Chỉ trả về 5 cái đã sẵn sàng
- [ ] Đọc sẵn dữ liệu của 5 kết nối đó cho chương trình
- [ ] Đóng 9.995 kết nối đang rảnh
- [ ] Tạo đúng 5 luồng để xử lý chúng

> Chi phí theo số đang hoạt động.

## Container ghi nhiều vào file database nằm trong lớp ghi overlayfs. Nên?
- [x] Đưa dữ liệu ra volume
- [ ] Tăng dung lượng ổ chứa lớp ghi của container
- [ ] Commit container thành image định kỳ
- [ ] Đặt database lên `tmpfs` cho nhanh

> Lớp ghi chậm và mất theo container; `tmpfs` thì mất khi tắt.

## Xóa nhầm bảng trên máy có RAID 1. RAID giúp được không?
- [x] Không, lệnh xóa cũng được chép sang
- [ ] Được, rút một ổ ra là có dữ liệu cũ
- [ ] Được, RAID giữ phiên bản trước vài giờ
- [ ] Được, nếu dừng database ngay lập tức

> RAID chống hỏng ổ, không chống thao tác sai.

## Log container Docker phình chiếm hết đĩa. Phòng ngay từ đầu?
- [x] Đặt `max-size` và `max-file` cho log
- [ ] Chạy `docker logs --tail` để giới hạn
- [ ] Khởi động lại container mỗi đêm
- [ ] Đặt `--memory` cho container

> Driver `json-file` mặc định không giới hạn.

## `EAGAIN` khi đọc socket không chặn nghĩa là gì?
- [x] Chưa có dữ liệu, thử lại sau
- [ ] Đầu kia đã đóng kết nối
- [ ] Kết nối bị lỗi, phải mở lại
- [ ] Bộ đệm nhận đã đầy, cần đọc nhanh hơn

> Không phải lỗi thật.

## Vì sao `fsync` thư mục sau khi tạo file?
- [x] Để tên file cũng được ghi bền
- [ ] Để nội dung file được ghi xuống đĩa
- [ ] Để quyền của file được áp dụng cho user khác
- [ ] Để page cache của thư mục được giải phóng

> Tên nằm trong thư mục, không nằm trong file.

## Giá trị nào là trần mà tiến trình thường không tự nâng vượt được?
- [x] Hard limit
- [ ] Soft limit
- [ ] `ulimit -s`
- [ ] Giá trị trong `/etc/profile`

> Soft tự nâng được tới hard; chỉ root nâng hard.
