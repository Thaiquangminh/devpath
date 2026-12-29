---
title: Test tuần 5: Chẩn đoán máy chủ
---

## Trong phương pháp USE, chữ S nghĩa là gì?
- [x] Mức bão hòa: có việc phải xếp hàng không
- [ ] Tốc độ xử lý của tài nguyên đang đo
- [ ] Mức sử dụng: tài nguyên bận bao nhiêu phần
- [ ] Số lỗi tài nguyên đó báo ra trong ngày
> Bão hòa cho biết người dùng có đang phải chờ không.

## Vì sao dmesg nằm trong những lệnh đầu tiên?
- [x] Rẻ và nhiều khi nói thẳng nguyên nhân như OOM hoặc lỗi đĩa
- [ ] Nó liệt kê tiến trình tốn CPU nhất nên biết ngay thủ phạm
- [ ] Nó ghi lại log của mọi ứng dụng kể từ lần khởi động đầu
- [ ] Nó tự sửa được lỗi đĩa trong lúc bạn đang xem
> Mất một giây mà loại trừ được nhiều thứ.

## Tăng mức sử dụng từ 90% lên 95% thì độ trễ thay đổi thế nào?
- [x] Khoảng gấp đôi
- [ ] Tăng thêm khoảng 5%
- [ ] Gần như không đổi
- [ ] Tăng khoảng mười lần
> Độ trễ tỉ lệ với 1 chia cho phần còn rảnh. Phần còn rảnh giảm một nửa, từ 10% xuống 5%.

## Vì sao eBPF nhẹ hơn strace?
- [x] Đếm và gộp ngay trong kernel, không dừng tiến trình ở từng lần gọi
- [ ] Vì eBPF chỉ lấy mẫu một phần trăm số tiến trình trên máy
- [ ] Vì eBPF chạy trên một lõi riêng không dùng cho ứng dụng
- [ ] Vì eBPF chỉ đọc số liệu có sẵn trong `/proc`
> strace dừng tiến trình hai lần cho mỗi system call.

## strace đứng yên ở recvfrom nghĩa là gì?
- [x] Tiến trình đang chờ bên kia gửi dữ liệu
- [ ] strace đã mất kết nối với tiến trình
- [ ] Tiến trình đang gửi mà bên kia chưa đọc
- [ ] Tiến trình đang chạy vòng lặp tính toán
> Xem fd đó nối tới đâu và có đặt timeout không.

## Trên flame graph CPU, chiều rộng của một ô là gì?
- [x] Tỉ lệ mẫu có hàm đó, tức là thời gian CPU
- [ ] Thứ tự thời gian hàm được gọi
- [ ] Số lần hàm đó được gọi trong lúc đo
- [ ] Lượng bộ nhớ hàm đó cấp phát
> Trục ngang không phải trục thời gian.

## Trước khi khởi động lại một tiến trình đang hỏng nên làm gì?
- [x] Lấy nhanh bằng chứng: trạng thái, stack, fd, log
- [ ] Xóa file log lớn để dịch vụ có chỗ ghi
- [ ] Sửa vài cấu hình nghi ngờ để khỏi phải khởi động lại
- [ ] Gắn debugger và dừng tiến trình chờ tới sáng
> Khởi động lại cứu dịch vụ nhưng xóa hiện trường.

## Cách kiểm tra sao lưu đáng tin nhất?
- [x] Định kỳ khôi phục thử vào chỗ khác
- [ ] Xem log của job sao lưu mỗi ngày
- [ ] So kích thước file sao lưu với hôm trước
- [ ] Giữ thêm nhiều bản trên cùng ổ
> Bản sao lưu chưa khôi phục thử thì chưa chắc dùng được.

## Người dùng báo chậm. Bắt đầu từ RED hay USE?
- [x] RED để xem ảnh hưởng, rồi USE tìm vì sao
- [ ] USE để tìm nguyên nhân, không cần biết người dùng thấy gì
- [ ] Chỉ RED, vì USE dành cho lúc lập kế hoạch dung lượng
- [ ] Chỉ xem CPU trước vì đó là nguyên nhân hay gặp nhất

> Từ dịch vụ xuống tài nguyên.

## CPU trung bình 70% nhưng hàng đợi thỉnh thoảng rất dài. Đánh giá?
- [x] Có bão hòa, người dùng đang phải chờ
- [ ] Ổn, vì trung bình còn dư 30%
- [ ] Ổn, miễn là không lúc nào chạm 100% lâu
- [ ] Thiếu đĩa, vì CPU còn chưa dùng hết

> Bão hòa quan trọng hơn mức sử dụng.

## Muốn xem độ trễ đĩa có phải "hai loại" khác nhau không. Dùng gì?
- [x] Histogram bằng `hist()`
- [ ] Giá trị `await` trung bình
- [ ] Cột `%util` của `iostat`
- [ ] Số IOPS đếm theo từng phút

> Trung bình che mất hình dạng. Số trung bình che mất hai nhóm độ trễ.

## Máy ảo dòng burstable bỗng chậm sau nhiều giờ tải cao. Nghi gì?
- [x] Đã dùng hết credit CPU
- [ ] Đĩa đã đầy log
- [ ] Rò rỉ file descriptor
- [ ] Kernel tự hạ độ ưu tiên mọi tiến trình

> Kiểm cột `st` và số credit.

## Cần biết hàm C# nào đang tốn CPU, gần như không làm chậm. Dùng?
- [x] `dotnet-trace`
- [ ] `strace -f`
- [ ] `createdump`
- [ ] `gdb` đặt breakpoint

> Lấy mẫu CPU của .NET. Ba cách này dừng tiến trình hoặc chỉ cho syscall.

## Ba lần chụp stack cách vài giây, một luồng đứng nguyên chỗ. Ý nghĩa?
- [x] Nó là nghi phạm, có thể đang kẹt
- [ ] Luồng đó rảnh nên bỏ qua được
- [ ] Luồng đó chắc chắn đang tốn nhiều CPU nhất
- [ ] Công cụ chụp stack bị lỗi

> Lấy mẫu thủ công, đơn giản mà hiệu quả.

## Script bpftrace chạy trên production nên có gì để không quên chạy mãi?
- [x] `interval:s:10 { exit(); }`
- [ ] `BEGIN { exit(); }`
- [ ] `END { clear(@); }`
- [ ] `profile:hz:99 { @[comm] = count(); }`

> Luôn đặt thời gian kết thúc.

## Khởi động lại máy, dịch vụ không tự chạy. Kiểm lệnh nào?
- [x] `systemctl is-enabled`
- [ ] `systemctl is-active`
- [ ] `systemctl list-timers`
- [ ] `systemctl daemon-reload`

> Quên `enable` là mẫu kinh điển. `is-active` chỉ nói hiện tại, không nói có tự chạy khi boot.

## `dmesg` cho dòng "Killed process" đúng lúc API biến mất. Phòng lần sau?
- [x] Đặt giới hạn bộ nhớ và cảnh báo sớm
- [ ] Đặt `Restart=always` là đủ
- [ ] Tắt OOM killer của kernel
- [ ] Khởi động lại API theo lịch mỗi giờ

> Và tìm vì sao bộ nhớ tăng.

## Vì sao đổi ba cấu hình cùng lúc khi gỡ sự cố là không tốt?
- [x] Không biết thay đổi nào có tác dụng
- [ ] Vì mỗi lần đổi đều phải khởi động lại máy
- [ ] Vì hệ thống chỉ nạp được một thay đổi mỗi lần
- [ ] Vì công cụ giám sát không ghi được ba thay đổi

> Đổi một thứ, đo, rồi mới tới thứ sau.

## Sao lưu hằng đêm giữ 7 bản ngay trên cùng ổ với database. Thiếu gì?
- [x] Một bản ở nơi khác
- [ ] Một bản sao lưu mỗi giờ
- [ ] Nén các bản sao lưu lại
- [ ] Thêm quyền `600` cho file sao lưu

> Ổ hỏng là mất cả dữ liệu lẫn bản sao lưu.

## Muốn biết máy chết khi chính công cụ giám sát trên máy cũng chết. Cần?
- [x] Kiểm tra từ bên ngoài
- [ ] Ghi log chi tiết hơn trên máy
- [ ] Đặt `Restart=always` cho agent giám sát
- [ ] Cron trên máy tự gửi mail khi lỗi

> Máy tắt thì không tự báo được.

## Máy chậm, `wa` cao, `r` thấp, nhiều tiến trình `b`. Nhìn đâu tiếp?
- [x] `iostat -x` để xem đĩa
- [ ] `top` sắp theo CPU
- [ ] `ss -s` xem kết nối
- [ ] `free -h` rồi kết luận

> Tiến trình đang bị chặn vì I/O.

## Một API chậm nhưng CPU, RAM, đĩa đều thấp. Bước hợp lý?
- [x] Xem nó đang chờ gì: stack, kết nối ra
- [ ] Nâng cấu hình lên máy lớn hơn rồi đo lại
- [ ] Khởi động lại theo lịch
- [ ] Tăng số luồng gấp mười

> Chậm mà tài nguyên rảnh thường là đang chờ bên khác.

## Sau sự cố, bệnh án nên tập trung vào gì?
- [x] Hệ thống để lỗi xảy ra và lọt ra sao
- [ ] Người đã gõ đúng lệnh gây ra sự cố đó
- [ ] Danh sách mọi lệnh đã chạy
- [ ] Thời gian mỗi người trực

> Sửa hệ thống mới ngăn lặp lại.

## Muốn biết tiến trình nào mở file cấu hình nào trên toàn máy, ít ảnh hưởng nhất?
- [x] eBPF gắn vào tracepoint `openat`
- [ ] `strace -f` vào PID 1
- [ ] `lsof` chạy lặp lại mỗi giây
- [ ] Bật log debug mọi dịch vụ

> `lsof` chỉ thấy file đang mở tại một thời điểm.

## Dịch vụ chạy tốt tới khi khởi động lại máy thì không lên. Kiểm hai thứ nào?
- [x] `is-enabled` và mount trong `fstab`
- [ ] CPU và băng thông mạng
- [ ] `ulimit` của shell và biến `PATH`
- [ ] Page cache và swap

> Cấu hình chỉ đúng ở phiên đang chạy.

## CPU máy burstable tụt sau giờ cao điểm, `st` cao. Giải thích?
- [x] Hypervisor đang hạn chế CPU cấp cho máy
- [ ] Ứng dụng tự giảm số luồng
- [ ] Đĩa hết IOPS dự trữ
- [ ] Kernel tự chuyển CPU sang chế độ tiết kiệm

> `st` là thời gian CPU bị lấy mất.

## Muốn chứng minh một thay đổi cấu hình có tác dụng. Cách làm?
- [x] Đổi một thứ, đo trước và sau
- [ ] Đổi vài thứ cùng lúc cho nhanh
- [ ] Hỏi người dùng thấy sao
- [ ] So với máy khác cấu hình

> Nếu không, không biết nhờ đâu.

## Giám sát chỉ chạy trên chính máy được giám sát. Lỗ hổng?
- [x] Máy chết thì không còn ai báo
- [ ] Số đo CPU bị nhân đôi
- [ ] Không đo được dung lượng ổ đĩa
- [ ] Không ghi được lịch sử

> Cần một kiểm tra từ bên ngoài.

## Máy chậm định kỳ mỗi giờ. Cách bắt?
- [x] Ghi số liệu liên tục rồi đối chiếu lịch job
- [ ] Đợi tới đúng lúc máy chậm rồi vào gõ `top` xem
- [ ] Khởi động lại mỗi giờ
- [ ] Tăng RAM gấp đôi

> `sar` hay giám sát giữ lịch sử.

## Khôi phục dịch vụ và tìm nguyên nhân, ưu tiên nào trước?
- [x] Khôi phục, nhưng giữ lại bằng chứng
- [ ] Tìm xong nguyên nhân mới khôi phục
- [ ] Khôi phục và xóa log cho sạch
- [ ] Chờ người viết mã

> Giảm thiệt hại trước.

## `ss -s` cho hàng chục nghìn `TIME-WAIT`. Đó nói gì?
- [x] Nhiều kết nối ngắn do phía này đóng
- [ ] Ứng dụng quên gọi `close`
- [ ] Server đang bị hết RAM
- [ ] Đĩa đang đầy

> `CLOSE-WAIT` mới là quên đóng.

## Cảnh báo tốt nhất nên dựa vào gì?
- [x] Triệu chứng người dùng cảm nhận
- [ ] Mọi lần CPU vượt 50%
- [ ] Mọi dòng log mức info
- [ ] Số tiến trình đang có

> Nguyên nhân dùng để điều tra.

## `dmesg` báo lỗi I/O trên ổ. Việc hợp lý?
- [x] Sao lưu gấp và thay ổ
- [ ] Chạy `fsck` khi đang mount
- [ ] Xóa log để hết lỗi
- [ ] Tăng swap

> Phần cứng đang hỏng.

## Một tiến trình ăn 100% một lõi, không phản hồi. Trước khi giết?
- [x] Lấy vài mẫu stack
- [ ] Đổi `nice` thành 19
- [ ] Xóa file log của nó
- [ ] Tắt swap

> Sau khi giết là mất manh mối.

## Runbook tốt cho một cảnh báo gồm gì?
- [x] Cách xác minh, giảm thiệt hại, leo thang
- [ ] Lịch sử đầy đủ của mọi sự cố công ty từng gặp
- [ ] Toàn bộ tài liệu kernel
- [ ] Tên người hay sửa nhất

> Người trực cần làm được ngay.

## Diễn tập mất database cho thấy khôi phục mất 6 giờ, cam kết là 1 giờ. Làm gì?
- [x] Đổi cách sao lưu hoặc sửa cam kết
- [ ] Diễn tập lại cho tới khi nhanh
- [ ] Ghi nhận rồi để đó
- [ ] Sao lưu ít đi

> Số đo thật phải khớp lời hứa.
