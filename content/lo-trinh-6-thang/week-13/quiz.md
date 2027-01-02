---
title: Test tuần 13: Testing và chất lượng kiến trúc
---

## Unit test nên có đặc điểm nào?
- [x] Nhanh, cô lập, kết quả ổn định
- [ ] Dùng database thật để sát production
- [ ] Kiểm nhiều hành vi trong một test
- [ ] Gọi API ngoài thật để bắt lỗi sớm
> Test chậm và chập chờn sẽ bị bỏ qua.

## Integration test kiểm tra gì?
- [x] Các thành phần thật phối hợp, ví dụ API với DB
- [ ] Một lớp riêng với mọi phụ thuộc được mock
- [ ] Luồng chính qua giao diện trên trình duyệt
- [ ] Schema response so với bản OpenAPI cũ
> Bắt lỗi ở điểm nối.

## Testcontainers giúp gì?
- [x] Dựng dịch vụ thật trong container cho test
- [ ] Mock database bằng bản chạy trong bộ nhớ
- [ ] Ghi lại response thật rồi phát lại
- [ ] Chạy test song song trên nhiều máy CI
> Test với PostgreSQL thật thay vì in-memory.

## Contract test bảo vệ điều gì?
- [x] Hợp đồng giữa bên cung cấp và bên dùng API
- [ ] Logic nội bộ của bên cung cấp API
- [ ] Độ trễ giữa hai service khi tải cao
- [ ] Luồng người dùng đi qua nhiều service
> Phát hiện thay đổi phá vỡ.

## Test pyramid gợi ý?
- [x] Nhiều unit, vừa integration, ít end-to-end
- [ ] Nhiều E2E, vừa integration, ít unit
- [ ] Nhiều integration, ít unit, không E2E
- [ ] Số lượng ba tầng bằng nhau
> Tầng càng cao càng chậm và dễ vỡ.

## Spike test là?
- [x] Tăng tải đột ngột
- [ ] Chạy tải vừa phải trong nhiều giờ
- [ ] Tăng tải từ từ tới khi hệ thống vỡ
- [ ] Giữ đúng tải dự kiến trong vài phút
> Xem hệ thống phản ứng và phục hồi.

## Ba trụ cột observability?
- [x] Log, metric, trace
- [ ] Log, alert, dashboard
- [ ] Metric, profiler, dump
- [ ] Trace, health check, audit
> Ba loại bổ sung cho nhau.

## Độ phủ 100% có đảm bảo không lỗi không?
- [x] Không, nó chỉ cho biết dòng nào đã chạy
- [ ] Có, nếu mọi test đều xanh
- [ ] Có, nếu tính cả độ phủ nhánh
- [ ] Không, nhưng mọi dòng đã được assert
> Chất lượng assert mới quan trọng.

## Unit test nên tập trung kiểm tra điều gì?
- [x] Hành vi quan sát được
- [ ] Số lần gọi phương thức của mock
- [ ] Cấu trúc các lớp bên trong
- [ ] Câu SQL chính xác được sinh ra
> Test chi tiết cài đặt rất dễ vỡ khi refactor.

## Mẫu AAA trong test là gì?
- [x] Arrange, Act, Assert
- [ ] Arrange, Assert, Act
- [ ] Assign, Act, Approve
- [ ] Act, Assert, Arrange
> Chuẩn bị, thực hiện, kiểm tra.

## Nên mock thứ gì trong unit test?
- [x] Biên như email, đồng hồ, API ngoài
- [ ] Mọi phụ thuộc, kể cả value object
- [ ] Đối tượng domain mà test đang kiểm
- [ ] Database trong mọi integration test
> Mock mọi thứ làm test mất ý nghĩa.

## WebApplicationFactory dùng để làm gì?
- [x] Khởi động API ngay trong test
- [ ] Mock HttpClient khi gọi API ngoài
- [ ] Dựng PostgreSQL thật trong container
- [ ] Sinh OpenAPI khi build ứng dụng
> Gọi vào bằng HttpClient.

## Integration test bắt được lỗi nào mà unit test thuần khó bắt?
- [x] Sai SQL, route, serialize, constraint
- [ ] Sai công thức trong một hàm thuần
- [ ] Sai chuyển trạng thái của entity
- [ ] Sai điều kiện biên khi tính ngày
> Đó là lỗi ghép nối giữa các thành phần.

## Vì sao test không nên phụ thuộc thứ tự chạy?
- [x] Kết quả sẽ thất thường và khó tái hiện
- [ ] Framework chỉ chạy được tuần tự
- [ ] Test sẽ chậm hơn khi đổi thứ tự
- [ ] Độ phủ sẽ bị tính thiếu
> Mỗi test tự chuẩn bị dữ liệu của mình.

## Testcontainers mang lại lợi ích gì?
- [x] Test trên PostgreSQL thật, dùng xong hủy
- [ ] Chạy PostgreSQL trong bộ nhớ, không cần Docker
- [ ] Ghi lại truy vấn rồi phát lại cho lần sau
- [ ] Dùng chung database dev đã có sẵn dữ liệu
> Môi trường giống production.

## Vì sao không nên thay PostgreSQL bằng SQLite khi integration test?
- [x] Kiểu, constraint, SQL có hành vi khác
- [ ] SQLite không chạy được trong CI
- [ ] SQLite không hỗ trợ transaction
- [ ] SQLite không dùng được với EF Core
> Test xanh mà production vẫn lỗi.

## Thay đổi nào là breaking change cho client?
- [x] Đổi tên một trường trong response
- [ ] Thêm trường tùy chọn vào response
- [ ] Thêm tham số tùy chọn vào request
- [ ] Nới độ dài tối đa của request
> Client cũ đọc theo tên trường cũ.

## Pact là công cụ cho loại kiểm thử nào?
- [x] Consumer-driven contract test
- [ ] Load test theo tốc độ cố định
- [ ] Snapshot test giao diện
- [ ] Mutation test cho domain
> Consumer khai báo điều mình cần.

## Soak test nhằm tìm gì?
- [x] Rò rỉ và suy giảm khi chạy lâu
- [ ] Sức chịu khi tải tăng đột ngột
- [ ] Điểm gãy của hệ thống
- [ ] Độ trễ ở đúng tải dự kiến
> Tải vừa phải nhưng kéo dài.

## Stress test khác load test ở điểm nào?
- [x] Tăng tải tới khi hệ thống vỡ
- [ ] Chạy tải dự kiến trong nhiều giờ
- [ ] Tăng tải vọt lên rồi hạ ngay
- [ ] Đo độ trễ khi chỉ có một người
> Để biết giới hạn và cách nó hỏng.

## Ba trụ cột của observability là gì?
- [x] Logs, metrics, traces
- [ ] Logs, dashboards, alerts
- [ ] Metrics, events, audits
- [ ] Traces, profiles, dumps
> Mỗi loại trả lời một kiểu câu hỏi.

## Muốn biết request chậm ở thành phần nào, công cụ phù hợp nhất là gì?
- [x] Distributed trace
- [ ] Metric p99 của endpoint
- [ ] Health check của từng instance
- [ ] Log lỗi của load balancer
> Trace cho thấy đường đi và thời gian từng chặng.

## Bốn golden signals gồm gì?
- [x] Latency, traffic, errors, saturation
- [ ] Latency, throughput, availability, cost
- [ ] CPU, memory, disk, network
- [ ] Rate, errors, duration, uptime
> Bộ chỉ số cốt lõi của một dịch vụ.

## Test pyramid khuyên phân bổ thế nào?
- [x] Nhiều unit, vừa integration, ít E2E
- [ ] Nhiều E2E, ít integration, ít unit
- [ ] Nhiều integration, ít unit và E2E
- [ ] Ba loại bằng nhau về số lượng
> Đáy rẻ và nhanh, đỉnh đắt và mong manh.

## Nên chọn tính năng nào để viết test trước?
- [x] Cái hỏng thì gây thiệt hại lớn
- [ ] Cái dễ viết test nhất
- [ ] Cái có độ phủ thấp nhất
- [ ] Cái vừa được viết xong
> Chọn theo rủi ro.

## OpenTelemetry là gì?
- [x] Chuẩn chung để phát log, metric, trace
- [ ] Database lưu metric dạng chuỗi thời gian
- [ ] Công cụ vẽ dashboard cho log và metric
- [ ] Định dạng log riêng của ASP.NET Core
> Tránh khóa chặt vào một nhà cung cấp.

## Tên test nên thể hiện điều gì?
- [x] Tình huống và hành vi mong đợi
- [ ] Tên phương thức nội bộ được gọi
- [ ] Số thứ tự và tên lớp được test
- [ ] Kiểu test và thời gian chạy dự kiến
> Ví dụ Approve_WhenNotPending_Throws.

## Ramp-up trong load test là gì?
- [x] Tăng dần số người dùng ảo
- [ ] Bắn toàn bộ tải ngay từ giây đầu
- [ ] Giữ tải ổn định trong suốt bài đo
- [ ] Giảm dần tải trước khi kết thúc
> Giúp thấy điểm bắt đầu suy giảm.

## Code gọi `DateTime.Now` làm test hết hạn đơn khó viết. Sửa?
- [x] Tiêm `TimeProvider` và dùng bản giả trong test
- [ ] Đổi giờ hệ thống của máy chạy test tạm thời
- [ ] Cho test ngủ tới khi qua hạn rồi mới kiểm
- [ ] Đổi sang `DateTime.UtcNow` để ổn định hơn
> Thời gian là phụ thuộc; điều khiển được thì test được.

## Một ca integration "nhân viên trạm khác duyệt đơn" nên kiểm những gì?
- [ ] Thời gian phản hồi dưới ngưỡng
- [ ] Số lần handler được gọi qua mock
- [ ] Mã trả về là đủ để kết luận
- [x] Mã trả về và database không đổi
> Kiểm cả thứ không được xảy ra.

## Lỗi nào unit test với mock khó bắt nhất?
- [x] Thiếu unique index trong database
- [ ] Sai điều kiện chuyển trạng thái
- [ ] Tính sai số ngày hết hạn đơn
- [ ] Trả sai kết quả khi đơn đã huỷ
> Mock không có ràng buộc.

## Đổi tên trường `age` thành `ageMonths` mà app cũ còn chạy. Bước đầu?
- [ ] Đổi tên nếu OpenAPI mới hợp lệ
- [ ] Ra `/v2` và tắt `/v1` cùng một ngày
- [ ] Đổi tên rồi báo đội mobile cập nhật
- [x] Trả cả hai trường trong một thời gian
> Thêm, chuyển, đo, rồi mới xoá.

## Muốn mô phỏng người dùng thật tiếp tục bấm khi server khựng. Chọn kiểu test?
- [x] Mở, gửi theo tốc độ cố định
- [ ] Đóng, tăng dần số người ảo
- [ ] Smoke, vài request mỗi phút
- [ ] Soak, chạy tải thấp nhiều giờ
> Kiểu mở không chờ request trước xong.

## Test nào để lộ rò rỉ bộ nhớ?
- [ ] Spike test tăng đột ngột
- [ ] Unit test chạy lặp lại
- [ ] Contract test trên CI
- [x] Soak test chạy nhiều giờ
> Rò rỉ cần thời gian mới hiện.

## Người dùng báo lỗi lúc 14:03. Thứ gì giúp lần đúng request của họ nhanh nhất?
- [ ] Tỉ lệ 5xx trung bình theo từng giờ
- [ ] Toàn bộ log mức Debug của ngày đó
- [x] Trace id hiện trong thông báo lỗi
- [ ] Biểu đồ p95 của cả hệ thống hôm đó
> Metric cho biết có vấn đề không; trace id chỉ ra đúng request.

## Test tải nên chạy khi nào trong quy trình?
- [ ] Chỉ sau khi hệ thống đã sập một lần
- [ ] Trên production trong giờ cao điểm
- [ ] Trên mỗi commit ở máy lập trình viên
- [x] Theo lịch hoặc trước đợt phát hành lớn
> Nó tốn thời gian và cần môi trường gần thực tế.

## Mock trả về điều dependency thật không bao giờ trả. Test xanh nghĩa là?
- [ ] Mã chắc chắn đúng khi chạy
- [ ] Dependency thật chắc đang bị lỗi rồi
- [ ] Cần thêm mock cho chắc hơn
- [x] Không nói gì về hành vi thật
> Cần contract hoặc integration test.

## Test flaky được cho chạy lại tới khi xanh. Vấn đề?
- [ ] CI không cho phép
- [x] Che mất lỗi có thật
- [ ] Làm độ phủ giảm đi
- [ ] Test chạy nhanh hơn
> Tìm nguyên nhân.

## Chỉ số nào trong golden signals đo "đầy tới đâu"?
- [ ] Traffic
- [x] Saturation
- [ ] Latency
- [ ] Errors
> Mức bão hòa tài nguyên.

## Đồng hồ giả (`TimeProvider`) giúp?
- [ ] Test chạy trên nhiều lõi hơn
- [x] Test hết hạn mà không phải chờ
- [ ] Log có dấu thời gian chuẩn
- [ ] Database được dùng chung một múi giờ
> Thời gian thành đầu vào.

## Đo tải trên laptop rồi công bố làm năng lực production?
- [ ] Được, nếu đo đủ nhiều lần
- [x] Không suy ra được, môi trường khác
- [ ] Được, chỉ cần nhân theo số máy production
- [ ] Không, vì laptop luôn nhanh hơn
> Chỉ so tương đối trong cùng điều kiện.

## Test duyệt đơn nên khẳng định gì ngoài mã 200?
- [ ] Tên lớp xử lý đã được dùng
- [ ] Số dòng log đã được ứng dụng ghi ra
- [x] Trạng thái trong database đã đúng
- [ ] Thời gian phản hồi dưới một giây
> Hiệu ứng thật.

## `CancellationToken` trong test treo nên?
- [ ] Dùng chung cho cả bộ test
- [ ] Hủy ngay trước khi gọi mọi hàm
- [ ] Luôn truyền `None` để cho kết quả được ổn định
- [x] Có thời hạn để test đỏ thay vì treo
> CI không bị kẹt.

## Ai hưởng lợi từ trace khi một request qua 3 dịch vụ?
- [ ] Người dùng cuối xem giao diện
- [ ] Trình biên dịch khi tối ưu mã
- [x] Người tìm xem thời gian mất ở đâu
- [ ] Database khi chọn plan truy vấn
> Trace cho cấu trúc và độ dài từng bước.
