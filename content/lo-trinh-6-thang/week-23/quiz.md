---
title: Test tuần 23: Observability nâng cao và tối ưu theo số liệu
---

## Trace id dùng để làm gì?
- [x] Nối log và span của cùng một request
- [ ] Để mã hóa nội dung log khi truyền
- [ ] Để tăng tốc việc xử lý request
- [ ] Để đếm số request đã nhận được
> Theo dõi xuyên service.

## Span là gì?
- [x] Một đơn vị công việc trong trace, có thời lượng
- [ ] Tổng thời gian của cả request
- [ ] Một dòng log có gắn timestamp và mức độ
- [ ] Một chỉ số đo CPU theo giây
> Span lồng nhau cho thấy thời gian đi đâu.

## Label metric nào nguy hiểm vì cardinality cao?
- [x] userId
- [ ] Tên route đã chuẩn hóa
- [ ] Mã trạng thái HTTP trả về
- [ ] Phương thức GET hay POST
> Mỗi giá trị tạo một chuỗi số liệu.

## Metric phù hợp để đo phân bố latency?
- [x] Histogram
- [ ] Counter cộng tổng thời gian
- [ ] Gauge ghi giá trị mới nhất
- [ ] Trung bình cộng tính sẵn ở app
> Từ histogram tính được percentile.

## RED method gồm?
- [x] Rate, Errors, Duration
- [ ] Requests, Errors, Dependencies
- [ ] Resources, Events, Delays
- [ ] Rate, Exceptions, Dashboards
> Dùng cho dịch vụ nhận request.

## Regression guard hiệu năng là?
- [x] Kiểm tra tự động so với ngưỡng baseline
- [ ] Người review đọc code đoán tốc độ
- [ ] Đo tay một lần rồi ghi vào wiki
- [ ] Tăng cấu hình máy khi bị chậm
> Phát hiện chậm đi sớm.

## View nào cho biết query tốn tổng thời gian nhất?
- [x] pg_stat_statements
- [ ] pg_stat_activity
- [ ] pg_stat_user_tables
- [ ] pg_locks
> Đây là extension cần bật.

## Phát hiện index ít dùng bằng?
- [x] pg_stat_user_indexes (idx_scan)
- [ ] pg_stat_statements (calls)
- [ ] pg_stat_activity (state)
- [ ] pg_indexes (indexdef)
> Kiểm tra cả replica và chu kỳ dài trước khi xóa.

## Trường nào giúp nối các dòng log của một request?
- [x] requestId hoặc traceId
- [ ] userAgent hoặc ipAddress
- [ ] timestamp của dòng log
- [ ] tên máy chủ đang chạy
> Truyền id đi xuyên suốt.

## Trong log nên định danh người dùng bằng gì?
- [x] userId nội bộ
- [ ] Email đầy đủ của người dùng
- [ ] Tên thật và số điện thoại
- [ ] Token đăng nhập đang dùng
> Tránh đưa PII vào log.

## Lỗi đã xử lý được nhưng bất thường nên log ở mức nào?
- [x] Warning
- [ ] Debug
- [ ] Information
- [ ] Critical
> Error dành cho việc cần chú ý xử lý.

## RED gồm những chỉ số nào?
- [x] Rate, Errors, Duration
- [ ] Utilization, Saturation, Errors
- [ ] Rate, Events, Dependencies
- [ ] Requests, Endpoints, Downtime
> Dùng cho dịch vụ nhận request.

## USE áp dụng cho đối tượng nào?
- [x] Tài nguyên như CPU, đĩa, pool
- [ ] Mọi endpoint của API công khai
- [ ] Hành trình của một người dùng
- [ ] Từng câu query riêng lẻ
> Utilization, Saturation, Errors.

## Vì sao không đưa userId vào label của metric?
- [x] Bùng nổ số chuỗi thời gian
- [ ] Vì userId là dữ liệu kiểu chuỗi
- [ ] Vì metric không nhận label động
- [ ] Vì tra theo người sẽ chậm hơn
> Cardinality quá cao rất tốn kém.

## Vì sao đo latency bằng histogram?
- [x] Tính được percentile khi tổng hợp
- [ ] Vì histogram lưu lại từng request
- [ ] Vì nhẹ hơn một counter đơn giản
- [ ] Để lấy đúng trung bình số học
> Trung bình che mất đuôi.

## Một trace gồm những gì?
- [x] Nhiều span cho từng bước
- [ ] Một dòng log dài kèm stack trace
- [ ] Các metric của một máy chủ
- [ ] Danh sách exception theo thời gian
> Mỗi span có thời gian và thuộc tính.

## Header chuẩn W3C để truyền trace context là gì?
- [x] traceparent
- [ ] X-Request-ID
- [ ] X-Forwarded-For
- [ ] Authorization
> OpenTelemetry dùng chuẩn này.

## Làm sao trace không đứt khi qua queue?
- [x] Gắn trace context vào message
- [ ] Tăng thời gian chờ của queue
- [ ] Dùng chung một biến tĩnh giữ id
- [ ] Để worker tự sinh trace id mới
> Consumer tiếp tục cùng trace.

## Sampling trong tracing nhằm mục đích gì?
- [x] Giảm chi phí lưu và gửi trace
- [ ] Để trace chính xác tuyệt đối
- [ ] Để tăng tốc xử lý request
- [ ] Để giấu dữ liệu người dùng
> Chỉ giữ một phần đại diện.

## Khi tìm nút cổ chai, vì sao mỗi lần chỉ đổi một thứ?
- [x] Biết chính xác thay đổi nào có tác dụng
- [ ] Vì hệ thống không cho đổi hai thứ
- [ ] Để mỗi lần đo chạy nhanh hơn
- [ ] Để khỏi phải đo lại baseline
> Đổi nhiều thì không quy được nguyên nhân.

## p95 tăng vọt trong khi CPU app thấp, DB hết kết nối. Nghi gì trước?
- [x] Pool kết nối DB là nút cổ chai
- [ ] Thiếu CPU ở máy chạy ứng dụng
- [ ] Mạng tới client quá chậm
- [ ] Garbage collector chạy liên tục
> Request xếp hàng chờ kết nối.

## Performance budget là gì?
- [x] Ngưỡng hiệu năng không được vượt
- [ ] Số tiền chi cho máy chủ mỗi tháng
- [ ] Thời gian dành cho việc tối ưu
- [ ] Mức trung bình đo được lần trước
> Ví dụ p95 và số query mỗi request.

## Cách tự động chặn N+1 quay lại là gì?
- [x] Test đếm số query của endpoint
- [ ] Test đo thời gian phản hồi một lần
- [ ] Tăng timeout của database
- [ ] Nhắc trong tài liệu hướng dẫn
> Số query tăng theo dữ liệu thì test đỏ.

## Vì sao benchmark trong CI cần dung sai?
- [x] Số đo dao động giữa các lần chạy
- [ ] Vì CI không đo được thời gian
- [ ] Để mọi lần chạy đều xanh
- [ ] Vì benchmark chỉ chạy một lần
> Test mong manh sẽ bị bỏ qua.

## Index có idx_scan = 0 gợi ý điều gì?
- [x] Có thể thừa, cần xem xét bỏ
- [ ] Index đang được dùng nhiều nhất
- [ ] Index bị hỏng cần tạo lại
- [ ] Bảng đang thiếu khóa chính
> Xem cả chu kỳ sử dụng trước khi DROP.

## Vì sao index thừa có hại?
- [x] Làm chậm ghi và tốn dung lượng
- [ ] Làm mọi câu đọc chậm đi
- [ ] Khiến planner trả kết quả sai
- [ ] Chặn mọi thao tác trên bảng
> Mỗi lần ghi phải cập nhật.

## Cấu trúc báo cáo performance nên đi theo mạch nào?
- [x] Vấn đề, bằng chứng, phương án, kết quả, đánh đổi
- [ ] Giải pháp, công nghệ, lời khen
- [ ] Lịch sử dự án, người tham gia, mốc thời gian
- [ ] Kết quả, rồi mới nêu vấn đề
> Người đọc hiểu vì sao và được gì.

## Vì sao nên ghi cả phương án không hiệu quả?
- [x] Người sau khỏi thử lại và học được
- [ ] Để báo cáo trông dài và công phu
- [ ] Để chứng minh người viết làm nhiều
- [ ] Vì chúng sẽ luôn hiệu quả về sau
> Đó cũng là bằng chứng.

## Nói "nhanh hơn nhiều" trong báo cáo thiếu gì?
- [x] Số trước, sau và điều kiện đo
- [ ] Tên người thực hiện tối ưu
- [ ] Sơ đồ kiến trúc hệ thống
- [ ] Công nghệ đã được sử dụng
> Cần số liệu, không tính từ.

## Người dùng báo lỗi kèm mã request. Cần gì để tra trong vài giây?
- [x] Log có trường mã đó, gom về một nơi
- [ ] Email người dùng gửi kèm ảnh
- [ ] Đăng nhập từng máy rồi `grep` log
- [ ] Bật `Debug` rồi đợi lỗi lặp lại
> Tìm theo trường thay vì đọc từng máy.

## Metric cho biết lỗi tăng, muốn biết chậm ở đâu trong một request. Dùng?
- [x] Trace
- [ ] Counter đếm tổng request
- [ ] Gauge đo CPU hiện tại
- [ ] Log mức `Error` của cả hệ
> Trace chia thời gian theo từng đoạn.

## Dashboard có 60 biểu đồ, lúc sự cố không ai biết nhìn đâu. Sửa?
- [x] Một trang đầu theo triệu chứng người dùng
- [ ] Thêm biểu đồ cho đủ mọi thành phần của hệ
- [ ] Xóa hết chỉ giữ CPU
- [ ] Xếp các biểu đồ theo bảng chữ cái
> Trang đầu trả lời "có ổn không".

## Log level `Error` cho cả việc người dùng gõ sai mật khẩu. Hại?
- [x] Lỗi thật bị chìm giữa tiếng ồn
- [ ] Log ghi chậm làm request treo
- [ ] Mật khẩu luôn bị ghi vào log
- [ ] Không lọc được theo người dùng
> Mức log phản ánh việc cần hành động.

## Load test cho p95 đẹp nhưng 8% request trả lỗi nhanh. Kết luận?
- [x] Không đạt, lỗi nhanh làm số đẹp giả
- [ ] Đạt, vì p95 dưới ngưỡng
- [ ] Đạt nếu bỏ qua request lỗi
- [ ] Cần tăng tải rồi mới xét lỗi
> Luôn đọc tỉ lệ lỗi cùng độ trễ.

## Muốn biết thay đổi có làm nhanh hơn khi nhiễu lớn. Cách đo?
- [x] Chạy nhiều lần mỗi bản rồi so phân bố
- [ ] Đo một lần mỗi bản cho công bằng
- [ ] Lấy lần nhanh nhất của bản mới
- [ ] Đo bản mới lúc máy rảnh hơn
> Một lần chạy không vượt được nhiễu.

## Gộp nhiều tối ưu trong một lần đo. Mất gì?
- [x] Không biết cái nào tạo ra kết quả
- [ ] Thời gian đo tăng gấp đôi
- [ ] Kết quả cộng lại bị sai số
- [ ] Không chạy lại được load test
> Mỗi lần đổi một thứ.

## `pg_stat_statements` xếp theo tổng thời gian thay vì trung bình vì?
- [x] Câu nhanh gọi rất nhiều vẫn có thể tốn nhất
- [ ] Vì trung bình không được lưu lại
- [ ] Vì tổng luôn bằng trung bình
- [ ] Để ẩn bớt các câu chạy chậm khỏi danh sách
> Tải thật là tần suất nhân chi phí.
