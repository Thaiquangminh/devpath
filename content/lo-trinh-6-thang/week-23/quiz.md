---
title: Test tuần 23: Observability nâng cao và tối ưu theo số liệu
---

## Trace id dùng để làm gì?
- [x] Nối log và span của cùng một request
- [ ] Để mã hóa nội dung log khi truyền
- [ ] Để tăng tốc việc xử lý request
- [ ] Để đếm số request đã nhận được
> Theo dõi xuyên service. Nó không mã hóa, không tăng tốc và không phải bộ đếm.

## Span là gì?
- [x] Một đơn vị công việc trong trace, có thời lượng
- [ ] Tổng thời gian của cả request
- [ ] Một dòng log có gắn timestamp và mức độ
- [ ] Một chỉ số đo CPU theo giây
> Span lồng nhau cho thấy thời gian đi đâu. Tổng request là cả trace, log và metric CPU là tín hiệu khác.

## Label metric nào nguy hiểm vì cardinality cao?
- [x] userId
- [ ] Tên route đã chuẩn hóa
- [ ] Mã trạng thái HTTP trả về
- [ ] Phương thức GET hay POST
> Mỗi giá trị tạo một chuỗi số liệu. Route chuẩn hóa, mã trạng thái và phương thức chỉ có ít giá trị.

## Metric phù hợp để đo phân bố latency?
- [x] Histogram
- [ ] Counter cộng tổng thời gian
- [ ] Gauge ghi giá trị mới nhất
- [ ] Trung bình cộng tính sẵn ở app
> Từ histogram tính được percentile. Counter và trung bình mất phân bố, gauge chỉ giữ giá trị cuối.

## RED method gồm?
- [x] Rate, Errors, Duration
- [ ] Requests, Errors, Dependencies
- [ ] Resources, Events, Delays
- [ ] Rate, Exceptions, Dashboards
> Dùng cho dịch vụ nhận request. Các bộ còn lại trộn tên không thuộc RED.

## Regression guard hiệu năng là?
- [x] Kiểm tra tự động so với ngưỡng baseline
- [ ] Người review đọc code đoán tốc độ
- [ ] Đo tay một lần rồi ghi vào wiki
- [ ] Tăng cấu hình máy khi bị chậm
> Phát hiện chậm đi sớm. Đọc code đoán, đo một lần hay nâng máy không tự chặn hồi quy.

## View nào cho biết query tốn tổng thời gian nhất?
- [x] pg_stat_statements
- [ ] pg_stat_activity
- [ ] pg_stat_user_tables
- [ ] pg_locks
> Đây là extension cần bật. `pg_stat_activity` xem phiên đang chạy, `user_tables` xem bảng, `pg_locks` xem khóa.

## Phát hiện index ít dùng bằng?
- [x] pg_stat_user_indexes (idx_scan)
- [ ] pg_stat_statements (calls)
- [ ] pg_stat_activity (state)
- [ ] pg_indexes (indexdef)
> Kiểm tra cả replica và chu kỳ dài trước khi xóa. Ba view kia cho thống kê câu lệnh, phiên hoặc định nghĩa, không đếm lượt quét index.

## Trường nào giúp nối các dòng log của một request?
- [x] requestId hoặc traceId
- [ ] userAgent hoặc ipAddress
- [ ] timestamp của dòng log
- [ ] tên máy chủ đang chạy
> Truyền id đi xuyên suốt. User agent, IP, thời gian và tên máy trùng giữa nhiều request.

## Trong log nên định danh người dùng bằng gì?
- [x] userId nội bộ
- [ ] Email đầy đủ của người dùng
- [ ] Tên thật và số điện thoại
- [ ] Token đăng nhập đang dùng
> Tránh đưa PII vào log. Email, tên, số điện thoại là PII, còn token cho phép mạo danh.

## Lỗi đã xử lý được nhưng bất thường nên log ở mức nào?
- [x] Warning
- [ ] Debug
- [ ] Information
- [ ] Critical
> Error dành cho việc cần chú ý xử lý. `Debug`, `Information` dễ bị lờ, `Critical` dành cho sự cố nghiêm trọng.

## RED gồm những chỉ số nào?
- [x] Rate, Errors, Duration
- [ ] Utilization, Saturation, Errors
- [ ] Rate, Events, Dependencies
- [ ] Requests, Endpoints, Downtime
> Dùng cho dịch vụ nhận request. Bộ đầu tiên trộn với USE, hai bộ còn lại không phải chỉ số chuẩn.

## USE áp dụng cho đối tượng nào?
- [x] Tài nguyên như CPU, đĩa, pool
- [ ] Mọi endpoint của API công khai
- [ ] Hành trình của một người dùng
- [ ] Từng câu query riêng lẻ
> Utilization, Saturation, Errors. Endpoint, hành trình hay câu query được đo bằng RED hoặc trace.

## Vì sao không đưa userId vào label của metric?
- [x] Bùng nổ số chuỗi thời gian
- [ ] Vì userId là dữ liệu kiểu chuỗi
- [ ] Vì metric không nhận label động
- [ ] Vì tra theo người sẽ chậm hơn
> Cardinality quá cao rất tốn kém. Kiểu chuỗi hay nhãn động vẫn dùng được, vấn đề là số giá trị.

## Vì sao đo latency bằng histogram?
- [x] Tính được percentile khi tổng hợp
- [ ] Vì histogram lưu lại từng request
- [ ] Vì nhẹ hơn một counter đơn giản
- [ ] Để lấy đúng trung bình số học
> Trung bình che mất đuôi. Histogram không giữ từng request, không nhẹ hơn counter và không cho trung bình chính xác hơn.

## Một trace gồm những gì?
- [x] Nhiều span cho từng bước
- [ ] Một dòng log dài kèm stack trace
- [ ] Các metric của một máy chủ
- [ ] Danh sách exception theo thời gian
> Mỗi span có thời gian và thuộc tính. Log, metric và danh sách lỗi là tín hiệu khác.

## Header chuẩn W3C để truyền trace context là gì?
- [x] traceparent
- [ ] X-Request-ID
- [ ] X-Forwarded-For
- [ ] Authorization
> OpenTelemetry dùng chuẩn này. Ba header kia không thuộc chuẩn Trace Context.

## Làm sao trace không đứt khi qua queue?
- [x] Gắn trace context vào message
- [ ] Tăng thời gian chờ của queue
- [ ] Dùng chung một biến tĩnh giữ id
- [ ] Để worker tự sinh trace id mới
> Consumer tiếp tục cùng trace. Đợi lâu, biến tĩnh hay id mới đều không nối được qua tiến trình khác.

## Sampling trong tracing nhằm mục đích gì?
- [x] Giảm chi phí lưu và gửi trace
- [ ] Để trace chính xác tuyệt đối
- [ ] Để tăng tốc xử lý request
- [ ] Để giấu dữ liệu người dùng
> Chỉ giữ một phần đại diện. Lấy mẫu làm mất bớt dữ liệu, không tăng tốc đáng kể và không che thông tin.

## Khi tìm nút cổ chai, vì sao mỗi lần chỉ đổi một thứ?
- [x] Biết chính xác thay đổi nào có tác dụng
- [ ] Vì hệ thống không cho đổi hai thứ
- [ ] Để mỗi lần đo chạy nhanh hơn
- [ ] Để khỏi phải đo lại baseline
> Đổi nhiều thì không quy được nguyên nhân. Hệ thống không cấm, và mục đích không phải đo nhanh hay bỏ baseline.

## p95 tăng vọt trong khi CPU app thấp, DB hết kết nối. Nghi gì trước?
- [x] Pool kết nối DB là nút cổ chai
- [ ] Thiếu CPU ở máy chạy ứng dụng
- [ ] Mạng tới client quá chậm
- [ ] Garbage collector chạy liên tục
> Request xếp hàng chờ kết nối. CPU thấp nói không thiếu CPU; mạng client hay GC không làm hết kết nối.

## Performance budget là gì?
- [x] Ngưỡng hiệu năng không được vượt
- [ ] Số tiền chi cho máy chủ mỗi tháng
- [ ] Thời gian dành cho việc tối ưu
- [ ] Mức trung bình đo được lần trước
> Ví dụ p95 và số query mỗi request. Nó không phải chi phí tiền, thời gian làm hay số trung bình cũ.

## Cách tự động chặn N+1 quay lại là gì?
- [x] Test đếm số query của endpoint
- [ ] Test đo thời gian phản hồi một lần
- [ ] Tăng timeout của database
- [ ] Nhắc trong tài liệu hướng dẫn
> Số query tăng theo dữ liệu thì test đỏ. Đo thời gian một lần dễ nhiễu, tăng timeout hay ghi tài liệu không chặn được.

## Vì sao benchmark trong CI cần dung sai?
- [x] Số đo dao động giữa các lần chạy
- [ ] Vì CI không đo được thời gian
- [ ] Để mọi lần chạy đều xanh
- [ ] Vì benchmark chỉ chạy một lần
> Test mong manh sẽ bị bỏ qua. CI đo được thời gian nhưng không ổn định; dung sai không nhằm luôn xanh.

## Index có idx_scan = 0 gợi ý điều gì?
- [x] Có thể thừa, cần xem xét bỏ
- [ ] Index đang được dùng nhiều nhất
- [ ] Index bị hỏng cần tạo lại
- [ ] Bảng đang thiếu khóa chính
> Xem cả chu kỳ sử dụng trước khi DROP. Không có lượt quét thì không thể đang dùng nhiều, và số này không nói hỏng hay thiếu khóa.

## Vì sao index thừa có hại?
- [x] Làm chậm ghi và tốn dung lượng
- [ ] Làm mọi câu đọc chậm đi
- [ ] Khiến planner trả kết quả sai
- [ ] Chặn mọi thao tác trên bảng
> Mỗi lần ghi phải cập nhật. Index thừa thường không làm đọc chậm, làm sai kết quả hay chặn bảng.

## Cấu trúc báo cáo performance nên đi theo mạch nào?
- [x] Vấn đề, bằng chứng, phương án, kết quả, đánh đổi
- [ ] Giải pháp, công nghệ, lời khen
- [ ] Lịch sử dự án, người tham gia, mốc thời gian
- [ ] Kết quả, rồi mới nêu vấn đề
> Người đọc hiểu vì sao và được gì. Ba mạch kia thiếu bằng chứng và đánh đổi, hoặc đảo thứ tự làm khó hiểu.

## Vì sao nên ghi cả phương án không hiệu quả?
- [x] Người sau khỏi thử lại và học được
- [ ] Để báo cáo trông dài và công phu
- [ ] Để chứng minh người viết làm nhiều
- [ ] Vì chúng sẽ luôn hiệu quả về sau
> Đó cũng là bằng chứng. Mục đích không phải độ dài, khoe việc hay tin rằng sau này sẽ hiệu quả.

## Nói "nhanh hơn nhiều" trong báo cáo thiếu gì?
- [x] Số trước, sau và điều kiện đo
- [ ] Tên người thực hiện tối ưu
- [ ] Sơ đồ kiến trúc hệ thống
- [ ] Công nghệ đã được sử dụng
> Cần số liệu, không tính từ. Tên người, sơ đồ hay công nghệ không cho biết nhanh hơn bao nhiêu.

## Người dùng báo lỗi kèm mã request. Cần gì để tra trong vài giây?
- [x] Log có trường mã đó, gom về một nơi
- [ ] Email người dùng gửi kèm ảnh
- [ ] Đăng nhập từng máy rồi `grep` log
- [ ] Bật `Debug` rồi đợi lỗi lặp lại
> Tìm theo trường thay vì đọc từng máy. Email, `grep` từng máy hay chờ lỗi lặp đều chậm hoặc không chắc.

## Metric cho biết lỗi tăng, muốn biết chậm ở đâu trong một request. Dùng?
- [x] Trace
- [ ] Counter đếm tổng request
- [ ] Gauge đo CPU hiện tại
- [ ] Log mức `Error` của cả hệ
> Trace chia thời gian theo từng đoạn. Counter, gauge và log lỗi không chia thời gian của một request.

## Dashboard có 60 biểu đồ, lúc sự cố không ai biết nhìn đâu. Sửa?
- [x] Một trang đầu theo triệu chứng người dùng
- [ ] Thêm biểu đồ cho đủ mọi thành phần của hệ
- [ ] Xóa hết chỉ giữ CPU
- [ ] Xếp các biểu đồ theo bảng chữ cái
> Trang đầu trả lời "có ổn không". Thêm biểu đồ làm rối hơn, chỉ CPU thì mù, xếp chữ cái không giúp ưu tiên.

## Log level `Error` cho cả việc người dùng gõ sai mật khẩu. Hại?
- [x] Lỗi thật bị chìm giữa tiếng ồn
- [ ] Log ghi chậm làm request treo
- [ ] Mật khẩu luôn bị ghi vào log
- [ ] Không lọc được theo người dùng
> Mức log phản ánh việc cần hành động. Tác hại chính không phải tốc độ ghi, lộ mật khẩu hay khả năng lọc.

## Load test cho p95 đẹp nhưng 8% request trả lỗi nhanh. Kết luận?
- [x] Không đạt, lỗi nhanh làm số đẹp giả
- [ ] Đạt, vì p95 dưới ngưỡng
- [ ] Đạt nếu bỏ qua request lỗi
- [ ] Cần tăng tải rồi mới xét lỗi
> Luôn đọc tỉ lệ lỗi cùng độ trễ. Lỗi trả sớm kéo percentile xuống, nên bỏ qua hay để sau là đọc sai.

## Muốn biết thay đổi có làm nhanh hơn khi nhiễu lớn. Cách đo?
- [x] Chạy nhiều lần mỗi bản rồi so phân bố
- [ ] Đo một lần mỗi bản cho công bằng
- [ ] Lấy lần nhanh nhất của bản mới
- [ ] Đo bản mới lúc máy rảnh hơn
> Một lần chạy không vượt được nhiễu. Một lần, lấy lần tốt nhất hay đổi điều kiện đều cho so sánh thiên lệch.

## Gộp nhiều tối ưu trong một lần đo. Mất gì?
- [x] Không biết cái nào tạo ra kết quả
- [ ] Thời gian đo tăng gấp đôi
- [ ] Kết quả cộng lại bị sai số
- [ ] Không chạy lại được load test
> Mỗi lần đổi một thứ. Vấn đề không phải thời gian đo, sai số cộng dồn hay khả năng chạy lại.

## `pg_stat_statements` xếp theo tổng thời gian thay vì trung bình vì?
- [x] Câu nhanh gọi rất nhiều vẫn có thể tốn nhất
- [ ] Vì trung bình không được lưu lại
- [ ] Vì tổng luôn bằng trung bình
- [ ] Để ẩn bớt các câu chạy chậm khỏi danh sách
> Tải thật là tần suất nhân chi phí. Trung bình vẫn có lưu, tổng không bằng trung bình và cách xếp không ẩn câu nào.

## Muốn biết vì sao một request cụ thể chậm, dùng gì trước?
- [ ] Metric trung bình toàn hệ
- [x] Trace của request đó
- [ ] Lịch sử commit của repo
- [ ] Báo cáo chi phí tháng
> Trace chia thời gian theo chặng.

## Muốn biết xu hướng tỉ lệ lỗi cả tuần?
- [ ] Core dump
- [ ] Một dòng log
- [x] Metric
- [ ] Một trace riêng lẻ
> Metric rẻ và gộp được theo thời gian.

## Đuôi độ trễ thường được báo bằng?
- [x] p95 và p99
- [ ] Trung bình cộng
- [ ] Giá trị nhỏ nhất
- [ ] Tổng số request
> Trung bình giấu đuôi.

## Bốn tầng log mức `Information` trong vòng lặp nóng gây gì?
- [ ] Không có tác động nào
- [ ] Giảm cardinality metric
- [ ] Tăng độ chính xác số đo
- [x] Tốn tiền và chậm thêm
> Log cũng có chi phí.

## Exemplar hoặc trace id trên dashboard giúp gì?
- [ ] Thay thế hoàn toàn cho log
- [ ] Nén dữ liệu metric lại cho nhỏ hơn nhiều
- [x] Nhảy từ số liệu sang request cụ thể
- [ ] Tự sửa lỗi đang xảy ra
> Nối các tín hiệu lại.

## Sửa hiệu năng xong, làm gì để giữ?
- [x] Thêm guard tự động cho chỉ số đó
- [ ] Khóa file không cho ai sửa
- [ ] Đo lại một lần vào năm sau
- [ ] Nhắc cả đội tự ghi nhớ chỉ số đó trong đầu
> Không có guard thì sẽ trôi.

## Giả thuyết trong điều tra hiệu năng nên?
- [ ] Dựa trên công cụ mới nhất
- [x] Kiểm được bằng một phép đo
- [ ] Đủ rộng để kết quả nào cũng đúng
- [ ] Giữ kín tới khi sửa xong
> Bác bỏ được thì mới học được.

## So hai bản công bằng cần?
- [ ] Đo vào hai tải khác nhau
- [ ] Hai máy khác cấu hình
- [x] Cùng tải, dữ liệu và máy
- [ ] Dữ liệu mới cho bản mới
> Chỉ đổi một yếu tố.
