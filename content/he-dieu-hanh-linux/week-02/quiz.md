---
title: Test tuần 2: Tiến trình, CPU và bộ nhớ
---

## Mã thoát 137 nghĩa là gì?
- [x] Tiến trình bị SIGKILL, thường do hết bộ nhớ hoặc bị ép dừng
- [ ] Tiến trình chết vì SIGTERM và đã kịp dọn dẹp xong
- [ ] Lỗi phân vùng bộ nhớ
- [ ] Không tìm thấy lệnh cần chạy trong container
> 137 = 128 + 9.

## Xử lý zombie bằng cách nào?
- [x] Sửa hoặc dừng tiến trình cha
- [ ] `kill -9` chính zombie đó
- [ ] Khởi động lại mỗi ngày
- [ ] Tăng `pid_max`
> Zombie đã chết, chỉ còn chờ cha gọi wait.

## Vì sao container dùng sh làm PID 1 thường tắt mất đủ 10 giây?
- [x] PID 1 không có hành vi mặc định với SIGTERM nên tín hiệu bị bỏ qua
- [ ] `sh` cần đủ 10 giây mới chuyển được tín hiệu SIGTERM sang tiến trình con
- [ ] Docker không gửi SIGTERM cho PID 1 mà chờ thẳng
- [ ] `sh` biến ứng dụng thành zombie nên Docker phải đợi
> Dùng dạng mảng cho CMD, exec, hoặc --init.

## Load cao nhưng CPU rảnh thường do đâu?
- [x] Nhiều task đang chờ đĩa hoặc NFS
- [ ] Quá nhiều task đang ngủ chờ mạng từ client
- [ ] Số lõi ít hơn số tiến trình đang tồn tại
- [ ] Bộ nhớ cache quá lớn
> Linux tính cả task ngủ không ngắt được vào load.

## p99 cao trong khi CPU trung bình của pod thấp, nên kiểm tra gì trước?
- [x] Số lần bị throttle trong cpu.stat
- [ ] Load trung bình của node
- [ ] Số Pod đang chạy trên node
- [ ] Mức bộ nhớ của Pod
> Hết hạn mức trong chu kỳ thì mọi luồng bị đóng băng.

## Cột nào của free cho biết còn dùng được bao nhiêu bộ nhớ?
- [x] available
- [ ] free
- [ ] total
- [ ] buff/cache
> Page cache trả lại được khi cần.

## Ứng dụng biến mất không có log lỗi, nên tìm ở đâu?
- [x] Log của kernel, tìm Killed process
- [ ] Log access của reverse proxy
- [ ] File core trong thư mục ứng dụng
- [ ] Lịch sử lệnh của shell
> OOM killer dùng SIGKILL nên ứng dụng không kịp ghi gì.

## Cách phổ biến nhất để tránh deadlock khi cần hai khóa?
- [x] Luôn lấy khóa theo một thứ tự cố định
- [ ] Mỗi luồng lấy khóa theo thứ tự nó cần
- [ ] Dùng khóa tái nhập cho mọi trường hợp
- [ ] Tăng số luồng để có luồng phá kẹt
> Thứ tự thống nhất phá vòng chờ.

## Dấu `>` của shell được thực hiện ở thời điểm nào khi chạy lệnh?
- [x] Trong tiến trình con, giữa `fork` và `exec`
- [ ] Trong shell cha, trước khi `fork`
- [ ] Trong chương trình đích, sau khi `exec`
- [ ] Trong kernel, lúc chương trình ghi lần đầu

> Đó là lý do tách `fork` và `exec`.

## Mã thoát 143 nghĩa là gì?
- [x] Chết vì SIGTERM
- [ ] Bị SIGKILL
- [ ] Bị SIGINT
- [ ] Lỗi phân vùng bộ nhớ

> 128 + 15.

## Ứng dụng console là PID 1 không đăng ký xử lý SIGTERM. `docker stop` ra sao?
- [x] Chờ đủ thời gian rồi bị SIGKILL
- [ ] Ứng dụng chết ngay với mã 143
- [ ] Kernel chuyển tín hiệu cho tiến trình con
- [ ] Container dừng ngay vì PID 1 nhận SIGTERM

> Kernel không áp hành vi mặc định cho PID 1.

## `some avg10=30` trong `/proc/pressure/io` nghĩa là gì?
- [x] 30% thời gian gần đây có việc phải chờ I/O
- [ ] Trung bình có 30 task đang chờ I/O
- [ ] Đĩa đang dùng 30% băng thông
- [ ] CPU chờ I/O 30 giây vừa qua

> PSI đo thời gian phải chờ tài nguyên.

## Chuyển ngữ cảnh đắt chủ yếu vì đâu?
- [x] Cache CPU phải nạp lại
- [ ] Vì phải ghi trạng thái xuống đĩa
- [ ] Vì kernel phải tạo lại bảng file
- [ ] Vì mỗi lần chuyển là một lần `fork`

> Phần trực tiếp chỉ vài micro giây.

## Duyệt mảng lớn theo thứ tự ngẫu nhiên chậm hơn nhiều so với tuần tự. Lý do?
- [x] Trượt cache và TLB liên tục
- [ ] Truy cập ngẫu nhiên cần nhiều lệnh CPU hơn
- [ ] GC chạy khi đọc nhảy cóc
- [ ] Mỗi lần đọc gây một major page fault

> Cùng O(n) mà hằng số khác xa.

## Heap .NET trong container giới hạn 1 GB mặc định tối đa khoảng?
- [x] 750 MB
- [ ] 1 GB
- [ ] 500 MB
- [ ] 256 MB

> 75% giới hạn cgroup.

## Ứng dụng nhận SIGHUP từ công cụ xoay log. Quy ước thường là?
- [x] Nạp lại cấu hình hoặc mở lại file
- [ ] Thoát êm rồi để trình quản lý bật lại
- [ ] Bỏ qua vì không còn terminal
- [ ] Ghi dump để gỡ lỗi

> Nhiều dịch vụ dùng SIGHUP như vậy.

## Chỉ cần giới hạn tối đa 5 lời gọi đồng thời tới API đối tác trong mã async. Dùng gì?
- [x] `SemaphoreSlim`
- [ ] `lock`
- [ ] `Mutex`
- [ ] `Interlocked`

> Semaphore cho tối đa N và chờ được bằng `await`.

## Một tính năng cần một phần chết mà phần khác vẫn sống. Chọn?
- [x] Tách thành nhiều tiến trình
- [ ] Tách thành nhiều luồng trong một tiến trình
- [ ] Bọc từng phần bằng `try/catch`
- [ ] Chạy mỗi phần trên một `Task` riêng

> Tiến trình cho cô lập.

## Hai phần cần nói chuyện trên cùng máy, sau này có thể tách máy. Mặc định chọn?
- [x] Socket
- [ ] Shared memory
- [ ] Pipe
- [ ] Tín hiệu

> Dễ gỡ lỗi và đổi sang TCP không nhiều.

## Đoạn mã gọi callback của người dùng khi đang giữ khóa. Rủi ro?
- [x] Callback lấy khóa khác và gây deadlock
- [ ] Callback chạy chậm hơn khi có khóa
- [ ] Khóa tự nhả giữa chừng khi gọi ra ngoài
- [ ] Callback bị chạy hai lần

> Không gọi mã lạ khi đang giữ khóa.
