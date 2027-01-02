---
title: Test tuần 3
---

## Bạn muốn chứng minh endpoint xóa đơn từ chối người không phải chủ. Mức test phù hợp?
- [ ] Snapshot tài liệu OpenAPI của endpoint đó
- [ ] Benchmark hàm kiểm quyền của ứng dụng
- [x] Integration test qua HTTP với người dùng giả
- [ ] Unit test cho riêng lớp entity của đơn hàng
> Phân quyền nằm trong pipeline.

## Test integration xanh trên database rỗng, production lỗi khi thêm cột `NOT NULL`. Thiếu gì?
- [ ] Thêm unit test cho lớp ánh xạ dữ liệu
- [ ] Chạy bộ test với nhiều luồng song song hơn
- [x] Test nâng cấp lược đồ trên dữ liệu có sẵn
- [ ] Đổi Respawn sang rollback transaction
> Bảng rỗng che lỗi.

## `CREATE TABLE IF NOT EXISTS` được thêm một cột mới. Database cũ thì sao?
- [ ] Có cột, giá trị null
- [ ] Lệnh báo lỗi trùng
- [x] Không có cột đó
- [ ] Bảng bị tạo lại
> Bảng đã tồn tại nên lệnh bị bỏ qua; cần `ALTER TABLE`.

## Mười người mua tranh ba món. Khẳng định tốt nhất?
- [ ] Mọi request đều trả về cùng mã trạng thái
- [ ] Ba người gửi đầu tiên là người mua được
- [ ] Thời gian xử lý mỗi request gần bằng nhau
- [x] Đúng ba đơn thành công và tồn không âm
> Khẳng định bất biến, không khẳng định thứ tự.

## `timestamptz` đọc lại lệch vài trăm nano giây so với giá trị ghi. Do đâu?
- [ ] Múi giờ máy chủ bị cấu hình sai
- [x] PostgreSQL lưu tới micro giây
- [ ] Đồng hồ container chạy chậm hơn
- [ ] Npgsql làm tròn về giây gần nhất
> .NET có độ phân giải mịn hơn.

## Thay `IPaymentGateway` bằng substitute trong integration test. Phần nào không còn được chạy?
- [ ] Câu SQL lưu đơn sau khi thanh toán
- [x] Lớp gọi HTTP và cách đọc phản hồi
- [ ] Endpoint thanh toán và phần routing
- [ ] Luật chuyển trạng thái của đơn hàng
> Giả ở mức mạng giữ được phần đó.

## Gateway timeout sau khi đã gửi request. Thử lại an toàn khi nào?
- [x] Khi lần sau mang cùng khóa idempotency
- [ ] Khi đổi sang một `HttpClient` mới tạo
- [ ] Khi số tiền nhỏ hơn hạn mức cho phép
- [ ] Khi chờ thêm đúng bằng thời gian timeout
> Không biết lần trước đã làm chưa.

## Mở rộng cửa sổ tranh chấp trong test đồng thời bằng cách nào ở bài học?
- [ ] Tăng số kết nối database
- [x] Làm cổng giả trả lời chậm
- [ ] Chạy test ở chế độ Release
- [ ] Đặt `Thread.Sleep` trong test
> Request đầu còn chờ thì các request khác đã đọc đơn.

## Cổng đã thu tiền nhưng lưu đơn thất bại và không ai thử lại. Cần gì?
- [x] Tiến trình đối soát, có test riêng
- [ ] Timeout dài hơn cho lời gọi cổng
- [ ] Circuit breaker quanh lời gọi cổng
- [ ] Thêm unit test cho hàm tính tổng
> Idempotency không tự sửa nếu không có lần gọi sau.

## Circuit breaker đang mở. Khẳng định nào đáng giá trong test?
- [ ] Server giả nhận nhiều request hơn lúc đóng
- [ ] Database bị khóa để tránh ghi sai dữ liệu
- [x] Endpoint không liên quan vẫn trả lời bình thường
- [ ] Mọi endpoint trả 503 cho tới khi mở lại
> Mục đích là khoanh vùng sự cố.

## Tin "hủy đơn" đến trước "tạo đơn". Điều gì cần có?
- [x] Ca test cho thứ tự đảo và cách xử lý rõ ràng
- [ ] Giả định hàng đợi luôn giữ đúng thứ tự
- [ ] Tăng số consumer để xử lý nhanh hơn
- [ ] Xóa tin hủy vì đơn chưa tồn tại lúc đó
> Thứ tự không được bảo đảm ở nhiều hệ thống.

## Contract test phát hiện được thay đổi nào?
- [x] Đổi tên trường mà consumer đang gửi
- [ ] Công thức tính phí bị sai một phần trăm
- [ ] Truy vấn chậm đi mười lần khi dữ liệu lớn
- [ ] Hai request đồng thời cùng thu tiền một đơn
> Nó kiểm hình dạng giao tiếp.

## Dùng SQLite thay PostgreSQL cho test repository. Vì sao không nên?
- [ ] Npgsql bị chậm khi dùng SQLite
- [ ] SQLite không hỗ trợ khóa chính
- [ ] SQLite không chạy được trong CI
- [x] Khác kiểu, ràng buộc và cách khóa
> Kết quả không chuyển được sang production.

## Test đỏ chỉ trên CI, lỗi "too many connections". Hướng xử lý đầu tiên?
- [ ] Tăng timeout của từng test lên
- [ ] Bỏ các test dùng database khỏi CI
- [x] Giới hạn song song và kích thước pool
- [ ] Thêm chạy lại tự động ba lần
> Cạn tài nguyên do quá nhiều kết nối cùng lúc.

## `appsettings.Development.json` được nạp trong test. Rủi ro?
- [ ] Không đăng ký được dịch vụ nào
- [ ] Client test không gửi được JSON
- [x] Hành vi lỗi khác với production
- [ ] Container database không khởi động
> Đặt môi trường tường minh khi test hành vi đó.

## Mỗi lớp test dùng một database riêng trong cùng container. Lợi ích?
- [ ] Test được lỗi của nhiều phiên bản PostgreSQL
- [ ] Không còn cần tạo lược đồ cho mỗi database
- [ ] Không cần dọn dữ liệu giữa các test nữa
- [x] Chạy song song mà không giẫm dữ liệu
> Trong một lớp vẫn cần dọn giữa các test.
