---
title: Test tuần 9: Load balancing, availability và resilience
---

## Load balancer làm gì?
- [x] Phân phối request tới các instance khỏe
- [ ] Chia dữ liệu giữa các database theo khóa
- [ ] Đồng bộ phiên đăng nhập giữa các instance
- [ ] Khởi động thêm instance khi tải tăng cao
> Đồng thời loại instance hỏng.

## Liveness khác readiness?
- [x] Liveness: còn sống không; readiness: sẵn sàng nhận traffic chưa
- [ ] Liveness: nhận traffic chưa; readiness: cần restart không
- [ ] Liveness kiểm database, readiness chỉ kiểm tiến trình
- [ ] Liveness chạy lúc khởi động, readiness chạy lúc tắt
> Trộn hai loại dễ gây restart dây chuyền.

## Circuit breaker ở trạng thái open thì sao?
- [x] Từ chối nhanh, không gọi dịch vụ lỗi
- [ ] Cho vài lời gọi đi qua để thăm dò
- [ ] Gọi bình thường và đếm số lần lỗi
- [ ] Xếp lời gọi vào hàng chờ tới khi đóng
> Sau một thời gian chuyển half-open để thử.

## Single point of failure là gì?
- [x] Thành phần hỏng làm cả hệ thống ngừng
- [ ] Thành phần chậm nhất trên đường request
- [ ] Thành phần nhận nhiều tải nhất hệ thống
- [ ] Thành phần không có metric giám sát
> Khắc phục bằng dự phòng.

## 99,9% availability cho phép ngừng khoảng bao lâu mỗi 30 ngày?
- [x] Khoảng 43 phút
- [ ] Khoảng 4,3 phút
- [ ] Khoảng 7,2 giờ
- [ ] Khoảng 8,8 giờ
> 0,1% của 43.200 phút.

## Graceful degradation là gì?
- [x] Giữ chức năng chính khi phần phụ lỗi
- [ ] Tắt cả tính năng khi một phần phụ lỗi
- [ ] Trả 200 rỗng để người dùng không thấy lỗi
- [ ] Retry phần phụ tới khi đủ rồi mới trả
> Ví dụ gợi ý lỗi thì vẫn xem được danh sách.

## Backoff nên kèm jitter vì sao?
- [x] Tránh các client retry cùng lúc
- [ ] Rút ngắn tổng thời gian chờ của mỗi client
- [ ] Giới hạn số lần retry của mỗi client
- [ ] Giữ đúng thứ tự các request được gửi lại
> Rải tải khi dịch vụ đang phục hồi.

## Stateless service lưu session ở đâu?
- [x] Kho ngoài như Redis hoặc dùng token
- [ ] RAM từng instance kèm sticky session
- [ ] Biến static được khóa an toàn
- [ ] Ổ đĩa cục bộ của mỗi container
> Instance có thể bị thay bất cứ lúc nào.

## Load balancer có vai trò gì?
- [x] Chia request cho nhiều instance phía sau
- [ ] Lưu dữ liệu bền cho toàn bộ ứng dụng
- [ ] Biên dịch mã nguồn trước khi triển khai
- [ ] Tự viết lại truy vấn SQL chậm của app
> Nó cũng loại instance hỏng khỏi vòng chia.

## Thuật toán least connections chọn instance nào?
- [x] Instance đang có ít kết nối nhất
- [ ] Instance kế tiếp theo vòng tròn
- [ ] Instance có CPU đang thấp nhất
- [ ] Instance có độ trễ trung bình thấp nhất
> Hợp khi request dài ngắn khác nhau.

## TLS termination tại load balancer nghĩa là gì?
- [x] LB giải mã HTTPS rồi chuyển vào trong
- [ ] LB chuyển nguyên TLS để app tự giải mã
- [ ] LB ngắt kết nối TLS không hợp lệ rồi thôi
- [ ] LB mã hóa thêm một lớp trước khi chuyển
> Quản lý chứng chỉ tập trung một chỗ.

## Sau LB, app lấy IP thật của client từ đâu?
- [x] Header X-Forwarded-For từ proxy tin cậy
- [ ] Địa chỉ của kết nối TCP tới app
- [ ] Header X-Forwarded-For của bất kỳ ai
- [ ] Header Host do load balancer chuyển tiếp
> Chỉ tin header này khi đến từ proxy của mình.

## ALB khác NLB chủ yếu ở điểm nào?
- [x] ALB hiểu HTTP, route được theo path
- [ ] ALB chuyển theo kết nối TCP, không đọc HTTP
- [ ] NLB mới định tuyến được theo host và path
- [ ] ALB không làm được TLS termination
> ALB là L7, NLB là L4.

## Nơi nào hay giấu trạng thái làm hỏng scale out?
- [x] Session lưu trong RAM của instance
- [ ] Dữ liệu nghiệp vụ trong PostgreSQL
- [ ] File người dùng lưu trên S3
- [ ] Bộ đếm lưu trong Redis của cụm
> Request sau sang instance khác sẽ mất session.

## Sticky session có nhược điểm gì?
- [x] Tải lệch và mất phiên khi instance chết
- [ ] Phải dùng chung kho phiên giữa các máy
- [ ] Không dùng được cùng với HTTPS
- [ ] Health check không loại được máy hỏng
> Nó chỉ che đi việc app còn giữ state.

## Tắt êm (graceful shutdown) nghĩa là gì?
- [x] Ngừng nhận mới, xử lý nốt việc đang dở
- [ ] Chờ hết mọi kết nối keep-alive rồi mới ngừng nhận
- [ ] Ngừng cả việc đang dở rồi để client gửi lại
- [ ] Khởi động lại tiến trình mà không báo LB
> Tránh request bị đứt giữa chừng khi deploy.

## Liveness check thất bại thì orchestrator làm gì?
- [x] Restart instance
- [ ] Chỉ rút instance khỏi load balancer
- [ ] Giữ instance và chỉ phát cảnh báo
- [ ] Chuyển traffic sang region khác
> Liveness trả lời "tiến trình còn sống không".

## Readiness check thất bại thì nên xảy ra gì?
- [x] Tạm không gửi traffic tới instance
- [ ] Restart instance cho tới khi qua
- [ ] Vẫn gửi traffic nhưng ghi cảnh báo
- [ ] Thay instance bằng một bản mới
> Không restart, chỉ rút khỏi vòng chia.

## Vì sao liveness không nên kiểm tra database?
- [x] DB lỗi sẽ khiến mọi instance bị restart
- [ ] Vì kiểm database làm liveness luôn báo khỏe
- [ ] Vì liveness chỉ chạy một lần lúc khởi động
- [ ] Vì LB sẽ không còn đích nào để gửi request
> Gây cascade, restart cũng không sửa được DB.

## Dependency chậm thường nguy hiểm hơn chết hẳn vì sao?
- [x] Nó giữ thread và kết nối, lỗi lan rộng
- [ ] Nó làm circuit breaker mở ngay lập tức
- [ ] Nó trả về dữ liệu sai thay vì lỗi
- [ ] Nó khiến health check liveness thất bại
> Vì vậy cần timeout.

## Bulkhead là gì?
- [x] Cô lập tài nguyên để lỗi không lan
- [ ] Ngừng gọi dependency sau nhiều lỗi
- [ ] Giới hạn thời gian chờ của mỗi lời gọi
- [ ] Trả dữ liệu cache khi dependency lỗi
> Như các khoang kín của con tàu.

## Circuit breaker ở trạng thái Open làm gì?
- [x] Trả lỗi hoặc fallback ngay, không gọi
- [ ] Cho vài lời gọi thăm dò đi qua
- [ ] Gọi bình thường và đếm số lỗi
- [ ] Xếp hàng lời gọi chờ dịch vụ hồi
> Cho dependency thời gian hồi phục.

## Trạng thái Half-open dùng để làm gì?
- [x] Thử vài request xem đã hồi phục chưa
- [ ] Chia đôi traffic cho hai phiên bản
- [ ] Đếm lỗi trước khi mạch được mở
- [ ] Trả fallback cho một nửa request
> Thành công thì Closed, lỗi thì Open lại.

## SPOF là gì?
- [x] Thành phần hỏng làm cả hệ thống hỏng
- [ ] Thành phần chậm nhất của hệ thống
- [ ] Thành phần đắt nhất khi phải thay
- [ ] Thành phần chỉ chạy ở một region
> Single point of failure.

## Ba thành phần nối tiếp, mỗi cái 99,9%, thì tổng khoảng bao nhiêu?
- [x] 99,7%
- [ ] 99,9%
- [ ] 99,99%
- [ ] 97%
> Nhân các xác suất với nhau.

## Multi-AZ chịu được sự cố nào?
- [x] Mất một Availability Zone
- [ ] Mất toàn bộ một region
- [ ] Người dùng xóa nhầm cả bảng
- [ ] Lỗi logic trong bản vừa triển khai
> Dự phòng không thay thế backup.

## Vì sao dự phòng không thay được backup?
- [x] Lệnh xóa nhầm cũng được sao sang bản dự phòng
- [ ] Bản dự phòng chỉ chứa dữ liệu của hôm trước
- [ ] Failover quá chậm so với khôi phục backup
- [ ] Bản dự phòng nằm cùng AZ với bản chính
> Replica sao chép cả lỗi.

## Redis (chỉ làm cache) bị tắt thì hệ thống suy giảm tốt nên làm gì?
- [x] Đọc từ DB, chấp nhận chậm hơn
- [ ] Trả 503 cho endpoint có dùng cache
- [ ] Chờ Redis sống lại rồi mới trả lời
- [ ] Trả dữ liệu rỗng và báo thành công
> Dependency không thiết yếu thì bỏ qua.

## Health check chỉ trả 200 cố định. Một instance cấu hình sai đang trả 500 cho đa số request. Cần gì?
- [ ] Liveness kiểm tra database để instance sai cấu hình bị giết
- [ ] Bật sticky session để mỗi người chỉ gặp lỗi trên một máy
- [x] Readiness kiểm tra thứ thiết yếu và cảnh báo 5xx theo từng máy
- [ ] Đổi sang `least_conn` để máy trả lỗi nhanh nhận ít request
> Kiểm tra quá nông thì máy hỏng vẫn được coi là khoẻ.

## Sticky session giải quyết được gì và không giải quyết được gì?
- [x] Giữ được phiên tạm thời nhưng vẫn mất khi máy chết
- [ ] Chia tải đều hơn nhưng làm mất phiên sau mỗi request
- [ ] Đồng bộ phiên giữa các máy nên scale in không còn ảnh hưởng
- [ ] Làm app thành stateless nhưng cần thêm một kho dùng chung
> Nó chỉ che trạng thái trong process, và còn làm tải lệch.

## Connection draining khi triển khai dùng để làm gì?
- [x] Cho request đang chạy hoàn thành trước khi gỡ máy
- [ ] Đóng sạch kết nối database trước khi nhận request mới
- [ ] Ngắt các kết nối chậm để việc triển khai nhanh hơn
- [ ] Chuyển request đang dở sang máy mới để làm tiếp
> Máy đang gỡ không nhận việc mới nhưng được làm nốt việc cũ.

## Sự cố nào sau đây thường làm sập lan rộng nhất nếu không có phòng vệ?
- [ ] Một instance API bị khởi động lại đột ngột
- [ ] Cache bị xoá sạch trong lúc tải đang thấp
- [x] Phụ thuộc trả lời rất chậm
- [ ] Phụ thuộc chết hẳn và từ chối kết nối ngay
> Chậm giữ tài nguyên chung; chết hẳn thì lỗi nhanh và giải phóng ngay.

## Dịch vụ email sập 10 phút. Vì sao chỉ retry là không đủ?
- [ ] Email trùng sẽ được nhà cung cấp tự lọc nên phí công
- [ ] Retry làm mạch mở sớm hơn và mất hết email
- [ ] Retry không dùng được cho thao tác gửi qua HTTP
- [x] Sự cố kéo dài nên retry chỉ dồn thêm tải
> Cần breaker và hàng đợi để gửi sau.

## Redis hỏng và app đọc thẳng database. Điều cần kiểm tra thêm ngoài việc không lỗi 500?
- [ ] Cookie đăng nhập có được mã hoá bằng khoá mới hay chưa
- [ ] Redis có giữ lại được toàn bộ key khi khởi động lại
- [ ] Load balancer có đổi thuật toán khi cache ngừng hoạt động
- [x] Database có chịu nổi phần tải cache từng đỡ
> Fallback đúng chức năng nhưng có thể làm database sập theo.

## Một hộp trong sơ đồ chỉ có một bản và bạn chấp nhận. Nên làm gì?
- [x] Ghi rõ đó là lựa chọn và điều kiện sẽ nâng cấp
- [ ] Đổi mục tiêu thành 99,99% để buộc phải xử lý sau
- [ ] Thêm một bản trên cùng máy để hết điểm chết đơn
- [ ] Bỏ hộp đó khỏi sơ đồ để khỏi bị hỏi khi review
> Chấp nhận rủi ro có ghi chép khác với bỏ sót.

## Phương án đa vùng bớt thêm 16 triệu thiệt hại mỗi năm nhưng tốn thêm 300 triệu. Kết luận?
- [x] Chưa đáng làm ở mức thiệt hại hiện tại
- [ ] Đáng làm vì tăng thêm một số 9 giảm mười lần thời gian ngừng
- [ ] Không tính được vì availability không quy ra tiền được
- [ ] Đáng làm vì độ sẵn sàng cao hơn thì luôn tốt hơn
> So chi phí với thiệt hại tránh được, không chỉ nhìn số 9.

## Ba máy chịu tải vừa đủ. Một máy chết thì?
- [ ] Load balancer tự tạo máy thay thế
- [ ] Tải gửi tới tự giảm một phần ba tương ứng
- [ ] Không ảnh hưởng vì còn hai máy
- [x] Hai máy còn lại có thể quá tải theo
> Cần dư công suất N+1.

## Retry kèm circuit breaker: thứ tự mục đích?
- [x] Retry cho lỗi thoáng qua, breaker cho sập kéo dài
- [ ] Retry cho sập kéo dài, breaker cho lỗi thoáng qua
- [ ] Hai thứ làm cùng một việc nên chỉ chọn một
- [ ] Breaker tăng số lần retry khi dịch vụ đang lỗi
> Bổ sung cho nhau.

## Liveness trả lỗi liên tục do bug khởi động. Orchestrator làm?
- [ ] Xóa image khỏi registry
- [ ] Chuyển máy sang chỉ đọc
- [ ] Giữ máy và gửi thêm request
- [x] Khởi động lại lặp đi lặp lại
> Vòng crash.

## Connection draining bảo vệ gì?
- [ ] Khóa ngoại trong database
- [ ] Dữ liệu đang nằm trong cache của máy
- [ ] Cấu hình của load balancer
- [x] Request đang chạy lúc rút máy
> Cho chạy nốt trước khi tắt.

## Đọc điểm đánh giá lỗi thì trang hồ sơ vẫn hiện. Đây là?
- [ ] Cân bằng tải
- [ ] Sao lưu nóng
- [ ] Sticky session
- [x] Suy giảm có kiểm soát
> Mất phần phụ, giữ phần chính.

## Để biết RTO thật, cách duy nhất đáng tin?
- [ ] Tính từ dung lượng bản sao lưu
- [x] Khôi phục thử và đo thời gian
- [ ] Hỏi người viết script sao lưu
- [ ] Đọc tài liệu của nhà cung cấp
> Chưa thử thì chỉ là ước đoán.

## Timeout đặt ở đâu trong chuỗi gọi?
- [ ] Chỉ cần đặt ở tầng ngoài cùng là đủ rồi
- [ ] Mỗi tầng dài hơn tầng gọi nó
- [ ] Chỉ ở database, nơi chậm nhất
- [x] Mỗi tầng, ngắn dần vào phía trong
> Tầng trong phải bỏ cuộc trước tầng ngoài.

## Một job định kỳ cần chỉ chạy một nơi khi scale. Dùng?
- [ ] Đặt giờ lệch nhau giữa các máy
- [x] Khóa chung ở database hoặc Redis
- [ ] Biến `static` trong mỗi instance
- [ ] Sticky session ở load balancer
> Cần điểm thống nhất chung.
