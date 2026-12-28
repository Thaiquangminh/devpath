---
title: Test tuần 9: Load balancing, availability và resilience
---

## Load balancer làm gì?
- [x] Phân phối request tới các instance khỏe
- [ ] Lưu dữ liệu
- [ ] Biên dịch code
- [ ] Mã hóa DB
> Đồng thời loại instance hỏng.

## Liveness khác readiness?
- [x] Liveness: còn sống không; readiness: sẵn sàng nhận traffic chưa
- [ ] Giống nhau
- [ ] Readiness dùng để restart DB
- [ ] Liveness đo chi phí
> Trộn hai loại dễ gây restart dây chuyền.

## Circuit breaker ở trạng thái open thì sao?
- [x] Từ chối nhanh, không gọi dịch vụ lỗi
- [ ] Gọi nhiều hơn
- [ ] Xóa dữ liệu
- [ ] Retry vô hạn
> Sau một thời gian chuyển half-open để thử.

## Single point of failure là gì?
- [x] Thành phần hỏng làm cả hệ thống ngừng
- [ ] Điểm log duy nhất
- [ ] Một index
- [ ] Một API chậm
> Khắc phục bằng dự phòng.

## 99,9% availability cho phép ngừng khoảng bao lâu mỗi 30 ngày?
- [x] Khoảng 43 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 4 phút
- [ ] Khoảng 1 ngày
> 0,1% của 43.200 phút.

## Graceful degradation là gì?
- [x] Giữ chức năng chính khi phần phụ lỗi
- [ ] Tắt toàn hệ thống
- [ ] Ẩn mọi lỗi bằng 200
- [ ] Giảm số log
> Ví dụ gợi ý lỗi thì vẫn xem được danh sách.

## Backoff nên kèm jitter vì sao?
- [x] Tránh các client retry cùng lúc
- [ ] Tăng bảo mật
- [ ] Giảm RAM
- [ ] Để đúng HTTP
> Rải tải khi dịch vụ đang phục hồi.

## Stateless service lưu session ở đâu?
- [x] Kho ngoài như Redis hoặc dùng token
- [ ] Biến static
- [ ] RAM từng instance
- [ ] File tạm cục bộ
> Instance có thể bị thay bất cứ lúc nào.

## Load balancer có vai trò gì?
- [x] Chia request cho nhiều instance phía sau
- [ ] Lưu dữ liệu bền cho toàn bộ ứng dụng
- [ ] Biên dịch mã nguồn trước khi triển khai
- [ ] Tự viết lại truy vấn SQL chậm của app
> Nó cũng loại instance hỏng khỏi vòng chia.

## Thuật toán least connections chọn instance nào?
- [x] Instance đang có ít kết nối nhất
- [ ] Instance kế tiếp theo vòng tròn cố định
- [ ] Instance có địa chỉ IP nhỏ nhất trong nhóm
- [ ] Instance được khởi động gần đây nhất
> Hợp khi request dài ngắn khác nhau.

## TLS termination tại load balancer nghĩa là gì?
- [x] LB giải mã HTTPS rồi chuyển vào trong
- [ ] LB chặn mọi kết nối dùng HTTPS từ ngoài
- [ ] App phải tự giải mã còn LB chỉ đếm byte
- [ ] Chứng chỉ được cài trên từng trình duyệt
> Quản lý chứng chỉ tập trung một chỗ.

## Sau LB, app lấy IP thật của client từ đâu?
- [x] Header X-Forwarded-For từ proxy tin cậy
- [ ] Địa chỉ kết nối TCP trực tiếp tới app
- [ ] Trường Host trong chuỗi kết nối database
- [ ] Header User-Agent do trình duyệt gửi lên
> Chỉ tin header này khi đến từ proxy của mình.

## ALB khác NLB chủ yếu ở điểm nào?
- [x] ALB hiểu HTTP, route được theo path
- [ ] ALB chỉ chuyển gói TCP không đọc nội dung
- [ ] NLB mới route được theo host và đường dẫn
- [ ] ALB không thể làm TLS termination được
> ALB là L7, NLB là L4.

## Nơi nào hay giấu trạng thái làm hỏng scale out?
- [x] Session lưu trong RAM của instance
- [ ] Dữ liệu nghiệp vụ lưu trong PostgreSQL
- [ ] File người dùng lưu trên S3 dùng chung
- [ ] Bộ đếm lưu trong Redis của cả cụm
> Request sau sang instance khác sẽ mất session.

## Sticky session có nhược điểm gì?
- [x] Tải lệch và mất phiên khi instance chết
- [ ] Mọi request đều bị từ chối sau một phút
- [ ] Không thể dùng HTTPS cùng với load balancer
- [ ] Database phải chuyển sang mô hình không quan hệ
> Nó chỉ che đi việc app còn giữ state.

## Tắt êm (graceful shutdown) nghĩa là gì?
- [x] Ngừng nhận mới, xử lý nốt việc đang dở
- [ ] Ngắt tiến trình ngay lập tức không chờ
- [ ] Xóa toàn bộ log trước khi tắt tiến trình
- [ ] Khởi động lại server mà không báo cho LB
> Tránh request bị đứt giữa chừng khi deploy.

## Liveness check thất bại thì orchestrator làm gì?
- [x] Restart instance
- [ ] Chỉ rút instance khỏi load balancer
- [ ] Xóa database rồi tạo lại từ backup
- [ ] Giữ nguyên và chỉ ghi một dòng log
> Liveness trả lời "tiến trình còn sống không".

## Readiness check thất bại thì nên xảy ra gì?
- [x] Tạm không gửi traffic tới instance
- [ ] Restart liên tục cho tới khi qua được
- [ ] Xóa instance khỏi mã nguồn triển khai
- [ ] Chuyển mọi request thành phản hồi 200
> Không restart, chỉ rút khỏi vòng chia.

## Vì sao liveness không nên kiểm tra database?
- [x] DB lỗi sẽ khiến mọi instance bị restart
- [ ] Vì database không trả lời được truy vấn nào
- [ ] Vì liveness chỉ chạy một lần lúc khởi động
- [ ] Vì kiểm tra DB sẽ tự xóa dữ liệu test
> Gây cascade, restart cũng không sửa được DB.

## Dependency chậm thường nguy hiểm hơn chết hẳn vì sao?
- [x] Nó giữ thread và kết nối, lỗi lan rộng
- [ ] Nó luôn làm hỏng dữ liệu trong database
- [ ] Nó khiến log ứng dụng ngừng ghi hoàn toàn
- [ ] Nó tự tắt load balancer của hệ thống
> Vì vậy cần timeout.

## Bulkhead là gì?
- [x] Cô lập tài nguyên để lỗi không lan
- [ ] Sao chép dữ liệu sang nhiều region khác
- [ ] Gộp mọi kết nối vào một pool duy nhất
- [ ] Thử lại vô hạn cho tới khi thành công
> Như các khoang kín của con tàu.

## Circuit breaker ở trạng thái Open làm gì?
- [x] Trả lỗi hoặc fallback ngay, không gọi
- [ ] Gọi dependency bình thường và đếm lỗi
- [ ] Tăng số lần retry lên gấp đôi mỗi lần
- [ ] Chờ vô hạn tới khi dependency trả lời
> Cho dependency thời gian hồi phục.

## Trạng thái Half-open dùng để làm gì?
- [x] Thử vài request xem đã hồi phục chưa
- [ ] Chặn một nửa số người dùng vĩnh viễn
- [ ] Ghi dữ liệu vào cả hai database cùng lúc
- [ ] Tắt hoàn toàn việc đếm lỗi của breaker
> Thành công thì Closed, lỗi thì Open lại.

## SPOF là gì?
- [x] Thành phần hỏng làm cả hệ thống hỏng
- [ ] Thành phần có hai bản sao chạy song song
- [ ] Một loại index dùng cho bảng rất lớn
- [ ] Mức tải cao nhất hệ thống từng ghi nhận
> Single point of failure.

## Ba thành phần nối tiếp, mỗi cái 99,9%, thì tổng khoảng bao nhiêu?
- [x] 99,7%
- [ ] 99,9%
- [ ] 99,99%
- [ ] 100%
> Nhân các xác suất với nhau.

## Multi-AZ chịu được sự cố nào?
- [x] Mất một Availability Zone
- [ ] Người dùng xóa nhầm toàn bộ bảng
- [ ] Lỗi logic trong mã vừa triển khai
- [ ] Mất toàn bộ mọi region cùng lúc
> Dự phòng không thay thế backup.

## Vì sao dự phòng không thay được backup?
- [x] Lệnh xóa nhầm cũng được sao sang bản dự phòng
- [ ] Bản dự phòng không bao giờ chứa dữ liệu
- [ ] Backup chạy nhanh hơn việc chuyển đổi dự phòng
- [ ] Dự phòng chỉ áp dụng cho tầng giao diện
> Replica sao chép cả lỗi.

## Redis (chỉ làm cache) bị tắt thì hệ thống suy giảm tốt nên làm gì?
- [x] Đọc từ DB, chấp nhận chậm hơn
- [ ] Trả 500 cho toàn bộ các endpoint
- [ ] Treo request cho tới khi Redis bật lại
- [ ] Trả dữ liệu rỗng và báo thành công
> Dependency không thiết yếu thì bỏ qua.
