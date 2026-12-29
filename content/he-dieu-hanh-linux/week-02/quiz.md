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

## Container thoát mã 137 và `memory.events` không tăng `oom_kill`. Nghi gì?
- [x] Bị `SIGKILL` do quá hạn dừng êm
- [ ] Ứng dụng tự gọi thoát với lỗi
- [ ] Lệnh khởi động không tìm thấy
- [ ] Ứng dụng nhận `SIGINT` từ bàn phím

> 137 chỉ nói bị `SIGKILL`; OOM là một trong các nguồn.

## `load average` 12 trên máy 8 lõi, CPU rảnh 70%. Bước tiếp hợp lý?
- [x] Tìm tiến trình ở trạng thái `D`
- [ ] Thêm lõi CPU cho máy ngay
- [ ] Hạ độ ưu tiên của mọi tiến trình khác
- [ ] Khởi động lại bộ lập lịch

> Load của Linux gồm cả việc chờ I/O không ngắt được.

## Độ trễ p99 xấu đều ở mọi request, `nr_throttled` tăng nhanh. Đổi nào đúng hướng?
- [x] Nâng giới hạn CPU hoặc giảm số luồng
- [ ] Thêm RAM cho container đó
- [ ] Tăng timeout của load balancer phía trước
- [ ] Đặt `nice 19` cho ứng dụng

> Vấn đề là hạn mức CPU trong chu kỳ.

## `available` còn 100 MB, `si/so` liên tục khác 0. Máy đang làm gì?
- [x] Đẩy trang qua lại giữa RAM và swap
- [ ] Dùng RAM dư làm cache đọc file
- [ ] Chờ mạng gửi xong dữ liệu
- [ ] Chạy bình thường, chưa có gì đáng lo

> Swap vào ra liên tục là dấu hiệu thiếu bộ nhớ thật.

## Tiến trình cha chết trước con. Con ra sao?
- [x] Được một tiến trình khác nhận nuôi
- [ ] Bị kernel giết ngay theo cha
- [ ] Trở thành zombie vĩnh viễn
- [ ] Tạm dừng cho tới khi có cha mới gọi

> Init hoặc subreaper nhận con mồ côi và `wait` khi nó chết.

## Vì sao một luồng cho mỗi request không hợp với API chủ yếu chờ I/O tải cao?
- [x] Luồng nằm chờ vẫn tốn stack và chi phí chuyển
- [ ] Mỗi luồng chờ I/O chiếm trọn một lõi của CPU
- [ ] Kernel chỉ cho tối đa 256 luồng
- [ ] I/O không chạy được trên luồng phụ

> Async trả luồng về pool trong lúc chờ.

## Khi nào một biến đếm dùng `Interlocked` hoặc atomic là đủ?
- [x] Khi chỉ cần cập nhật đúng một giá trị
- [ ] Khi phải cập nhật hai trường cùng nhau
- [ ] Khi cần đọc rồi quyết định ghi sổ
- [ ] Khi thao tác gọi tới database

> Atomic không bảo vệ được bất biến trải trên nhiều biến.

## `SIGTERM` tới, ứng dụng web nên làm theo thứ tự nào?
- [x] Ngừng nhận mới, làm nốt việc dở, rồi thoát
- [ ] Thoát ngay để load balancer chuyển máy
- [ ] Tiếp tục nhận request mới cho tới khi bị giết
- [ ] Xóa dữ liệu tạm rồi mới ngừng nghe

> Dừng êm giữ request đang chạy không bị cắt.

## `wait` trả 139 cho một tiến trình. Tra cứu thế nào?
- [x] 139 − 128 = 11, là `SIGSEGV`
- [ ] 139 là mã lỗi của ứng dụng
- [ ] 139 − 128 = 11, là `SIGTERM`
- [ ] Kernel hết bộ nhớ số 139

> Lỗi truy cập bộ nhớ.

## Cha bỏ qua `SIGCHLD` và không `wait`, con chết. Trên Linux?
- [x] Con được dọn ngay, không thành zombie
- [ ] Con thành zombie tới khi cha chết
- [ ] Cha bị giết theo con
- [ ] Con tiếp tục chạy nền

> Đặt `SIG_IGN` cho `SIGCHLD` là yêu cầu kernel tự dọn.

## CPU 100% nhưng `sy` 70%. Nghĩa là?
- [x] Phần lớn thời gian chạy trong kernel
- [ ] Phần lớn thời gian chờ đĩa trả lời
- [ ] Phần lớn thời gian bị hypervisor lấy
- [ ] Phần lớn thời gian chạy ở độ ưu tiên thấp

> Xem system call, ngắt, chuyển ngữ cảnh.

## Container giới hạn 512 MB ghi nhiều file vào `tmpfs`. Điều gì đúng?
- [x] Dữ liệu `tmpfs` tính vào giới hạn bộ nhớ
- [ ] `tmpfs` nằm trên đĩa nên không tính
- [ ] `tmpfs` chỉ tính vào bộ nhớ máy chủ
- [ ] Ghi vào `tmpfs` không bao giờ lỗi

> `tmpfs` sống trong RAM.

## Một luồng .NET chờ khóa lâu. Nó có tốn CPU không?
- [x] Gần như không, nó đang ngủ
- [ ] Có, trọn một lõi
- [ ] Có, tăng theo thời gian chờ
- [ ] Chỉ tốn khi máy nhiều lõi

> Chờ kiểu chặn là ngủ; chờ quay vòng mới tốn.

## `SIGINT` và `SIGTERM` khác nhau chủ yếu ở đâu?
- [x] Nguồn gửi thường gặp: bàn phím hay công cụ dừng
- [ ] Một cái thì chương trình bắt được, cái kia thì không
- [ ] Một cái dừng tạm, một cái dừng hẳn
- [ ] Một cái chỉ root gửi được

> Cả hai đều bắt được.

## Sửa rò rỉ bộ nhớ chưa được, dịch vụ cứ vài ngày chết. Biện pháp tạm hợp lý?
- [x] Đặt trần và khởi động lại có kiểm soát
- [ ] Tắt OOM killer trên máy chủ
- [ ] Thêm swap thật lớn rồi quên đi
- [ ] Hạ `nice` cho tiến trình

> Giữ dịch vụ sống trong lúc tìm gốc.

## Một biến `bool stop` do luồng khác đặt, vòng lặp không bao giờ thấy. Vì sao?
- [x] Trình biên dịch có thể giữ giá trị cũ
- [ ] Hai luồng có bộ nhớ riêng hoàn toàn
- [ ] Kernel chặn ghi biến giữa luồng
- [ ] `bool` không dùng được đa luồng

> Dùng `CancellationToken` hoặc `volatile`.
