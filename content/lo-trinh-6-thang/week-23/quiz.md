---
title: Test tuần 23: Observability nâng cao và tối ưu theo số liệu
---

## Trace id dùng để làm gì?
- [x] Nối log và span của cùng một request
- [ ] Đặt tên bảng
- [ ] Mã hóa
- [ ] Đếm user
> Theo dõi xuyên service.

## Span là gì?
- [x] Một đơn vị công việc trong trace, có thời lượng
- [ ] Một bảng log
- [ ] Một server
- [ ] Một index
> Span lồng nhau cho thấy thời gian đi đâu.

## Label metric nào nguy hiểm vì cardinality cao?
- [x] userId
- [ ] method
- [ ] status code
- [ ] region
> Mỗi giá trị tạo một chuỗi số liệu.

## Metric phù hợp để đo phân bố latency?
- [x] Histogram
- [ ] Counter
- [ ] Chuỗi log
- [ ] Boolean
> Từ histogram tính được percentile.

## RED method gồm?
- [x] Rate, Errors, Duration
- [ ] Read, Edit, Delete
- [ ] RAM, Egress, Disk
- [ ] Retry, Event, DNS
> Dùng cho dịch vụ nhận request.

## Regression guard hiệu năng là?
- [x] Kiểm tra tự động so với ngưỡng baseline
- [ ] Tắt test
- [ ] Chỉ nhìn bằng mắt
- [ ] Khóa nhánh main mãi
> Phát hiện chậm đi sớm.

## View nào cho biết query tốn tổng thời gian nhất?
- [x] pg_stat_statements
- [ ] pg_tables
- [ ] pg_roles
- [ ] pg_views
> Đây là extension cần bật.

## Phát hiện index ít dùng bằng?
- [x] pg_stat_user_indexes (idx_scan)
- [ ] information_schema.columns
- [ ] SELECT version()
- [ ] pg_sleep
> Kiểm tra cả replica và chu kỳ dài trước khi xóa.

## Trường nào giúp nối các dòng log của một request?
- [x] requestId hoặc traceId
- [ ] Tên file mã nguồn
- [ ] Phiên bản của Docker
- [ ] Dung lượng RAM còn trống
> Truyền id đi xuyên suốt.

## Trong log nên định danh người dùng bằng gì?
- [x] userId nội bộ
- [ ] Email đầy đủ
- [ ] Số điện thoại
- [ ] Mật khẩu đã nhập
> Tránh đưa PII vào log.

## Lỗi đã xử lý được nhưng bất thường nên log ở mức nào?
- [x] Warning
- [ ] Error
- [ ] Debug
- [ ] Critical
> Error dành cho việc cần chú ý xử lý.

## RED gồm những chỉ số nào?
- [x] Rate, Errors, Duration
- [ ] Read, Edit, Delete
- [ ] RAM, Ethernet, Disk
- [ ] Retry, Expire, Drop
> Dùng cho dịch vụ nhận request.

## USE áp dụng cho đối tượng nào?
- [x] Tài nguyên như CPU, đĩa, pool
- [ ] Giao diện người dùng
- [ ] Quy trình review mã
- [ ] Hợp đồng với khách hàng
> Utilization, Saturation, Errors.

## Vì sao không đưa userId vào label của metric?
- [x] Bùng nổ số chuỗi thời gian
- [ ] Metric không nhận kiểu chuỗi
- [ ] userId làm latency bằng không
- [ ] Histogram sẽ tự xóa label đó
> Cardinality quá cao rất tốn kém.

## Vì sao đo latency bằng histogram?
- [x] Tính được percentile khi tổng hợp
- [ ] Chỉ cần lưu giá trị trung bình
- [ ] Không tốn chút bộ nhớ nào
- [ ] Tự sửa các request chậm
> Trung bình che mất đuôi.

## Một trace gồm những gì?
- [x] Nhiều span cho từng bước
- [ ] Nhiều bảng trong database
- [ ] Các file log nén theo ngày
- [ ] Danh sách mọi commit
> Mỗi span có thời gian và thuộc tính.

## Header chuẩn W3C để truyền trace context là gì?
- [x] traceparent
- [ ] Authorization
- [ ] Retry-After
- [ ] X-Frame-Options
> OpenTelemetry dùng chuẩn này.

## Làm sao trace không đứt khi qua queue?
- [x] Gắn trace context vào message
- [ ] Tạo trace mới ở mỗi consumer
- [ ] Dùng timestamp để tự đoán
- [ ] Ghi trace id vào tên queue
> Consumer tiếp tục cùng trace.

## Sampling trong tracing nhằm mục đích gì?
- [x] Giảm chi phí lưu và gửi trace
- [ ] Tăng số span của mỗi request
- [ ] Đảm bảo giữ 100% mọi request
- [ ] Mã hóa nội dung của span
> Chỉ giữ một phần đại diện.

## Khi tìm nút cổ chai, vì sao mỗi lần chỉ đổi một thứ?
- [x] Biết chính xác thay đổi nào có tác dụng
- [ ] Vì công cụ tải chỉ cho đổi một tham số
- [ ] Vì database khóa khi đổi nhiều cấu hình
- [ ] Để khỏi phải đo lại sau khi sửa
> Đổi nhiều thì không quy được nguyên nhân.

## p95 tăng vọt trong khi CPU app thấp, DB hết kết nối. Nghi gì trước?
- [x] Pool kết nối DB là nút cổ chai
- [ ] Cần thêm CPU cho máy chạy app
- [ ] Trình duyệt người dùng quá chậm
- [ ] Docker image đang quá lớn
> Request xếp hàng chờ kết nối.

## Performance budget là gì?
- [x] Ngưỡng hiệu năng không được vượt
- [ ] Số tiền trả cho công cụ đo tải
- [ ] Thời gian dành để viết benchmark
- [ ] Số server tối đa được thuê
> Ví dụ p95 và số query mỗi request.

## Cách tự động chặn N+1 quay lại là gì?
- [x] Test đếm số query của endpoint
- [ ] Tăng kích thước connection pool
- [ ] Tắt log SQL trên môi trường CI
- [ ] Thêm sleep trước mỗi truy vấn
> Số query tăng theo dữ liệu thì test đỏ.

## Vì sao benchmark trong CI cần dung sai?
- [x] Số đo dao động giữa các lần chạy
- [ ] Vì CI không đo được thời gian
- [ ] Vì ngưỡng phải luôn bằng không
- [ ] Vì test hiệu năng luôn đúng
> Test mong manh sẽ bị bỏ qua.

## Index có idx_scan = 0 gợi ý điều gì?
- [x] Có thể thừa, cần xem xét bỏ
- [ ] Đang được dùng nhiều nhất
- [ ] Bảng đã bị hỏng dữ liệu
- [ ] Truy vấn chắc chắn nhanh hơn
> Xem cả chu kỳ sử dụng trước khi DROP.

## Vì sao index thừa có hại?
- [x] Làm chậm ghi và tốn dung lượng
- [ ] Làm SELECT trả sai kết quả
- [ ] Làm mất ràng buộc khóa chính
- [ ] Làm transaction không commit được
> Mỗi lần ghi phải cập nhật.

## Cấu trúc báo cáo performance nên đi theo mạch nào?
- [x] Vấn đề, bằng chứng, phương án, kết quả, đánh đổi
- [ ] Công nghệ đã dùng, mã nguồn, cảm nhận và lời hứa cải thiện
- [ ] Kết luận, lời cảm ơn, ảnh chụp màn hình
- [ ] Danh sách commit theo thứ tự thời gian
> Người đọc hiểu vì sao và được gì.

## Vì sao nên ghi cả phương án không hiệu quả?
- [x] Người sau khỏi thử lại và học được
- [ ] Để báo cáo trông dài hơn
- [ ] Để che phần đã làm được
- [ ] Vì số liệu xấu luôn bị loại
> Đó cũng là bằng chứng.

## Nói "nhanh hơn nhiều" trong báo cáo thiếu gì?
- [x] Số trước, sau và điều kiện đo
- [ ] Tên của người đã viết mã
- [ ] Màu của biểu đồ sử dụng
- [ ] Phiên bản hệ điều hành máy đọc
> Cần số liệu, không tính từ.
