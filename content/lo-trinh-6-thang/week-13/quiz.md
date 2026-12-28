---
title: Test tuần 13: Testing và chất lượng kiến trúc
---

## Unit test nên có đặc điểm nào?
- [x] Nhanh, cô lập, kết quả ổn định
- [ ] Cần mạng thật
- [ ] Phụ thuộc thứ tự chạy
- [ ] Chạy trên production
> Test chậm và chập chờn sẽ bị bỏ qua.

## Integration test kiểm tra gì?
- [x] Các thành phần thật phối hợp, ví dụ API với DB
- [ ] Một hàm thuần
- [ ] Màu giao diện
- [ ] Chỉ cú pháp
> Bắt lỗi ở điểm nối.

## Testcontainers giúp gì?
- [x] Dựng dịch vụ thật trong container cho test
- [ ] Mock mọi thứ
- [ ] Deploy production
- [ ] Đo chi phí AWS
> Test với PostgreSQL thật thay vì in-memory.

## Contract test bảo vệ điều gì?
- [x] Hợp đồng giữa bên cung cấp và bên dùng API
- [ ] Tốc độ CPU
- [ ] Kích thước ảnh
- [ ] Index
> Phát hiện thay đổi phá vỡ.

## Test pyramid gợi ý?
- [x] Nhiều unit, vừa integration, ít end-to-end
- [ ] Chỉ end-to-end
- [ ] Không cần unit
- [ ] Ít nhất là unit
> Tầng càng cao càng chậm và dễ vỡ.

## Spike test là?
- [x] Tăng tải đột ngột
- [ ] Chạy tải thấp nhiều ngày
- [ ] Test một hàm
- [ ] Test giao diện
> Xem hệ thống phản ứng và phục hồi.

## Ba trụ cột observability?
- [x] Log, metric, trace
- [ ] Git, CI, CD
- [ ] CPU, RAM, đĩa
- [ ] API, UI, DB
> Ba loại bổ sung cho nhau.

## Độ phủ 100% có đảm bảo không lỗi không?
- [x] Không, nó chỉ cho biết dòng nào đã chạy
- [ ] Có
- [ ] Có nếu là C#
- [ ] Có nếu CI xanh
> Chất lượng assert mới quan trọng.

## Unit test nên tập trung kiểm tra điều gì?
- [x] Hành vi quan sát được
- [ ] Số lần gọi các hàm nội bộ
- [ ] Tên biến private bên trong lớp
- [ ] Thứ tự khai báo phương thức
> Test chi tiết cài đặt rất dễ vỡ khi refactor.

## Mẫu AAA trong test là gì?
- [x] Arrange, Act, Assert
- [ ] Add, Apply, Approve
- [ ] Analyze, Abort, Audit
- [ ] Async, Await, Accept
> Chuẩn bị, thực hiện, kiểm tra.

## Nên mock thứ gì trong unit test?
- [x] Biên như email, đồng hồ, API ngoài
- [ ] Mọi lớp mà đối tượng đang dùng tới
- [ ] Chính đối tượng đang được kiểm thử
- [ ] Các value object đơn giản của domain
> Mock mọi thứ làm test mất ý nghĩa.

## WebApplicationFactory dùng để làm gì?
- [x] Khởi động API ngay trong test
- [ ] Sinh mã controller từ database
- [ ] Đóng gói ứng dụng thành image
- [ ] Tạo tải giả cho production
> Gọi vào bằng HttpClient.

## Integration test bắt được lỗi nào mà unit test thuần khó bắt?
- [x] Sai SQL, route, serialize, constraint
- [ ] Sai phép cộng trong một hàm tính tiền
- [ ] Sai điều kiện if của một value object
- [ ] Sai cách đặt tên biến trong hàm
> Đó là lỗi ghép nối giữa các thành phần.

## Vì sao test không nên phụ thuộc thứ tự chạy?
- [x] Kết quả sẽ thất thường và khó tái hiện
- [ ] Trình chạy test luôn chạy theo bảng chữ cái
- [ ] Database không cho phép chạy tuần tự
- [ ] Unit test sẽ biến thành load test
> Mỗi test tự chuẩn bị dữ liệu của mình.

## Testcontainers mang lại lợi ích gì?
- [x] Test trên PostgreSQL thật, dùng xong hủy
- [ ] Test chạy được mà không cần Docker nào
- [ ] Thay toàn bộ database bằng bộ nhớ RAM
- [ ] Tự viết assertion cho các endpoint
> Môi trường giống production.

## Vì sao không nên thay PostgreSQL bằng SQLite khi integration test?
- [x] Kiểu, constraint, SQL có hành vi khác
- [ ] SQLite không chạy được trên máy dev
- [ ] SQLite luôn chậm hơn PostgreSQL nhiều lần
- [ ] SQLite không hỗ trợ lệnh SELECT
> Test xanh mà production vẫn lỗi.

## Thay đổi nào là breaking change cho client?
- [x] Đổi tên một trường trong response
- [ ] Thêm một trường tùy chọn vào response
- [ ] Thêm một endpoint hoàn toàn mới
- [ ] Cải thiện tốc độ của một truy vấn
> Client cũ đọc theo tên trường cũ.

## Pact là công cụ cho loại kiểm thử nào?
- [x] Consumer-driven contract test
- [ ] Soak test chạy nhiều giờ liền
- [ ] Unit test cho thuật toán thuần
- [ ] Kiểm thử giao diện bằng mắt thường
> Consumer khai báo điều mình cần.

## Soak test nhằm tìm gì?
- [x] Rò rỉ và suy giảm khi chạy lâu
- [ ] Giới hạn khi tải tăng vọt tức thì
- [ ] Lỗi cú pháp trong câu truy vấn
- [ ] Sai lệch giữa hai bản contract
> Tải vừa phải nhưng kéo dài.

## Stress test khác load test ở điểm nào?
- [x] Tăng tải tới khi hệ thống vỡ
- [ ] Chỉ dùng đúng mức tải dự kiến
- [ ] Chỉ gửi đúng một request đơn lẻ
- [ ] Không đo latency hay lỗi nào cả
> Để biết giới hạn và cách nó hỏng.

## Ba trụ cột của observability là gì?
- [x] Logs, metrics, traces
- [ ] Unit, integration, E2E
- [ ] CPU, RAM, ổ đĩa
- [ ] Alert, ticket, email
> Mỗi loại trả lời một kiểu câu hỏi.

## Muốn biết request chậm ở thành phần nào, công cụ phù hợp nhất là gì?
- [x] Distributed trace
- [ ] Bộ đếm tổng số request
- [ ] File README của dự án
- [ ] Báo cáo chi phí hàng tháng
> Trace cho thấy đường đi và thời gian từng chặng.

## Bốn golden signals gồm gì?
- [x] Latency, traffic, errors, saturation
- [ ] CPU, RAM, disk, network bandwidth
- [ ] Logs, metrics, traces, alerting rules
- [ ] Build, test, deploy, rollback pipeline
> Bộ chỉ số cốt lõi của một dịch vụ.

## Test pyramid khuyên phân bổ thế nào?
- [x] Nhiều unit, vừa integration, ít E2E
- [ ] Nhiều E2E, ít integration, không unit
- [ ] Ba loại bằng nhau về số lượng test
- [ ] Chỉ integration, bỏ hai loại còn lại
> Đáy rẻ và nhanh, đỉnh đắt và mong manh.

## Nên chọn tính năng nào để viết test trước?
- [x] Cái hỏng thì gây thiệt hại lớn
- [ ] Cái có ít dòng code nhất hệ thống
- [ ] Cái vừa được đổi tên gần đây
- [ ] Cái dễ viết assertion nhất
> Chọn theo rủi ro.

## OpenTelemetry là gì?
- [x] Chuẩn chung để phát log, metric, trace
- [ ] Database chuyên lưu chỉ số thời gian
- [ ] Công cụ sinh tải cho API HTTP
- [ ] Trình quản lý secret của cloud
> Tránh khóa chặt vào một nhà cung cấp.

## Tên test nên thể hiện điều gì?
- [x] Tình huống và hành vi mong đợi
- [ ] Tên người viết và ngày viết test
- [ ] Số thứ tự tăng dần của test case
- [ ] Tên file mã nguồn chứa test
> Ví dụ Approve_WhenNotPending_Throws.

## Ramp-up trong load test là gì?
- [x] Tăng dần số người dùng ảo
- [ ] Bắn toàn bộ tải ngay lập tức
- [ ] Giảm dữ liệu trước khi chạy
- [ ] Khởi động lại server liên tục
> Giúp thấy điểm bắt đầu suy giảm.
