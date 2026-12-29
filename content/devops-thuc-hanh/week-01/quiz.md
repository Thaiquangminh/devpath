---
title: Test tuần 1: Đóng gói ứng dụng
---

## Theo tinh thần DevOps, phát hành nhỏ và thường xuyên giúp gì?
- [x] Mỗi lần có ít thay đổi nên dễ tìm lỗi và quay lại
- [ ] Mỗi lần phát hành đỡ phải chạy kiểm thử
- [ ] Server phải khởi động lại ít lần hơn trong mỗi quý
- [ ] Không cần kế hoạch quay lại nữa
> Đợt phát hành lớn dồn nhiều rủi ro vào một lúc.

## Vì sao chép file .csproj và restore trước khi chép code?
- [x] Để dùng lại cache khi chỉ đổi code
- [ ] Để image cuối không chứa mã nguồn
- [ ] Vì `dotnet restore` không chạy khi có mã
- [ ] Để giảm số layer của image
> Layer thư viện chỉ làm lại khi file khai báo đổi.

## Build nhiều giai đoạn đem lại gì?
- [x] Image cuối không mang theo SDK
- [ ] Build nhanh gấp đôi nhờ chạy song song mọi lệnh
- [ ] Container tự khởi động lại khi lỗi
- [ ] Secret lúc build được mã hóa trong image
> Image nhỏ hơn và ít phần mềm thừa hơn.

## COPY một file bí mật rồi RUN rm file đó. Bí mật còn không?
- [x] Còn, trong layer trước
- [ ] Không, lệnh `rm` đã xóa hẳn khỏi image
- [ ] Không, nếu build với `--no-cache`
- [ ] Chỉ còn trên máy build, không theo image
> Mỗi lệnh là một layer, layer cũ không mất đi.

## Container thoát với mã 137. Nghĩa thường gặp?
- [x] Bị SIGKILL, do hết bộ nhớ hoặc quá giờ tắt
- [ ] Ứng dụng tự thoát vì lỗi cấu hình
- [ ] Nhận SIGTERM và đã tắt êm thành công
- [ ] Healthcheck thất bại ba lần liền
> 137 = 128 + 9, số 9 là SIGKILL.

## Trong container api, kết nối tới database ở container db bằng host nào?
- [x] db
- [ ] localhost
- [ ] 127.0.0.1
- [ ] host.docker.internal
> Trong mạng của Compose, tên dịch vụ là tên máy.

## depends_on không kèm điều kiện chờ tới khi nào?
- [x] Container kia bắt đầu chạy
- [ ] Container kia sẵn sàng nhận kết nối
- [ ] Healthcheck của container kia đạt
- [ ] Container kia chạy xong và thoát
> Muốn chờ sẵn sàng thì dùng service_healthy.

## Lệnh nào xóa cả dữ liệu trong volume?
- [x] docker compose down -v
- [ ] docker compose down
- [ ] docker compose stop
- [ ] docker compose rm -f
> Cờ -v xóa volume đã khai báo.

## Lỡ đẩy mật khẩu lên git. Việc đầu tiên?
- [x] Đổi mật khẩu đó
- [ ] Xóa dòng đó bằng một commit mới
- [ ] Viết lại lịch sử git rồi force push
- [ ] Chuyển kho sang chế độ riêng tư
> Coi như đã lộ từ lúc push; dọn lịch sử làm sau.

## Tắt êm nghĩa là gì?
- [x] Ngừng nhận việc mới và làm xong việc dở khi nhận SIGTERM
- [ ] Container dừng ngay lập tức khi nhận lệnh tắt
- [ ] Ứng dụng bỏ qua SIGTERM cho tới khi hết việc trong hàng đợi
- [ ] Lưu lại log rồi thoát, việc dở để lần sau
> Nhờ đó cập nhật không cắt ngang request.

## Lần triển khai gom ba tháng thay đổi bị lỗi. Vì sao khó xử lý hơn lần nhỏ?
- [x] Có quá nhiều thay đổi để nghi ngờ cùng lúc
- [ ] Công cụ triển khai không xử lý được bản lớn
- [ ] Bản lớn thì không chạy được test tự động
- [ ] Người viết mã đều đã quên cách build

> Phát hành nhỏ thì phạm vi tìm lỗi hẹp.

## Đội đo được tần suất triển khai tăng nhưng tỉ lệ gây lỗi cũng tăng gấp đôi. Đọc thế nào?
- [x] Phải xem cả nhóm tốc độ lẫn ổn định
- [ ] Tốt, vì triển khai nhiều hơn là mục tiêu
- [ ] Xấu, nên quay về phát hành theo quý
- [ ] Bình thường, lỗi tăng theo số lần là tất nhiên

> Chỉ nhìn tốc độ sẽ bỏ sót cái giá phải trả.

## Image chạy thật nặng 1 GB vì còn cả SDK. Cách giảm đúng?
- [x] Tách giai đoạn build và giai đoạn chạy
- [ ] Nén image bằng gzip trước khi đẩy
- [ ] Đổi sang Alpine nhưng vẫn giữ SDK
- [ ] Xóa SDK bằng `RUN rm` ở cuối

> Xóa ở layer sau không làm layer trước nhỏ đi.

## `ENTRYPOINT dotnet App.dll | tee log` và container luôn mất 10 giây mới dừng. Vì sao?
- [x] Shell làm PID 1 và không chuyển SIGTERM
- [ ] `tee` ghi log quá chậm nên tắt không kịp
- [ ] Ứng dụng .NET không xử lý được SIGTERM
- [ ] Docker luôn chờ đủ 10 giây trước khi gửi SIGTERM

> Dùng dạng mảng JSON và ghi log ra stdout.

## Dịch vụ tạo bảng chạy một lần, api phải đợi nó xong. Điều kiện nào?
- [x] `service_completed_successfully`
- [ ] `service_healthy`
- [ ] `service_started`
- [ ] `service_started` kèm `restart: always`

> Chờ việc một lần thoát với mã 0. Việc một lần rồi thoát thì không có trạng thái khỏe.

## Container `unhealthy` dưới Docker Compose thường. Điều gì xảy ra?
- [x] Nó vẫn chạy, không tự khởi động lại
- [ ] Docker khởi động lại nó ngay lập tức
- [ ] Nó bị gỡ khỏi mạng cho tới khi khỏe
- [ ] Compose tạo thêm một container thay thế

> `restart` chỉ can thiệp khi tiến trình thoát.

## Bí mật gắn vào dạng file ở `/run/secrets` hơn biến môi trường ở điểm nào?
- [x] Đặt được quyền và ít bị in lộ ra
- [ ] Được mã hóa khi ứng dụng đọc vào
- [ ] Ứng dụng không cần quyền để đọc
- [ ] Tự xoay vòng theo lịch định sẵn

> Biến môi trường hay lộ qua `docker inspect`, trang lỗi, tiến trình con.

## Container .NET giới hạn 512 MB nhưng đặt heap tối đa đúng 512 MB. Rủi ro?
- [x] Bị giết vì còn bộ nhớ ngoài heap
- [ ] GC chạy ít hơn nên ứng dụng nhanh hơn
- [ ] Container tự được cấp thêm bộ nhớ
- [ ] Chỉ gặp `OutOfMemoryException`, không bị giết

> Thư viện native, stack và bộ đệm nằm ngoài heap. Chừa phần dư.

## Ứng dụng ghi log ra file trong container. Vấn đề chính?
- [x] Log mất theo container và khó thu gom
- [ ] Ghi file chậm hơn ghi ra stdout nhiều
- [ ] File log làm image lớn dần lên
- [ ] Ứng dụng không xoay được file log

> Ghi ra stdout để nền tảng thu gom.

## Image tag `10.0` hôm nay build được, tuần sau build lại ra lỗi lạ. Cách để lặp lại được?
- [x] Ghim digest và có công cụ mở PR cập nhật
- [ ] Dùng tag `latest` để luôn có bản vá
- [ ] Build với `--no-cache` mỗi lần
- [ ] Giữ cache build thật lâu trên máy CI

> Tag di chuyển được, digest thì không.

## Token cần để tải gói riêng lúc build. Truyền bằng `ARG` có ổn không?
- [x] Không, nó còn lại trong lịch sử image
- [ ] Ổn, vì `ARG` chỉ tồn tại lúc build
- [ ] Ổn nếu không chép token sang `ENV`
- [ ] Ổn khi build nhiều giai đoạn và không đẩy image

> Dùng `RUN --mount=type=secret`.

## File `.env` thiếu `DB_PASSWORD`, muốn Compose dừng ngay kèm thông báo. Viết gì?
- [x] `${DB_PASSWORD:?chưa đặt}`
- [ ] `${DB_PASSWORD:-chưa đặt}`
- [ ] `${DB_PASSWORD-chưa đặt}`
- [ ] `$DB_PASSWORD!`

> Dạng `:-` đặt giá trị mặc định, che mất việc thiếu cấu hình.
