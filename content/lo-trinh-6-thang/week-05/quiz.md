---
title: Test tuần 5: Đo hiệu năng và profiling
---

## Việc đầu tiên khi tối ưu hiệu năng là gì?
- [x] Đo và xác định nút thắt
- [ ] Thêm cache
- [ ] Nâng cấu hình máy
- [ ] Viết lại bằng ngôn ngữ khác
> Không đo thì không biết sửa gì và có tốt hơn không.

## p95 = 300ms nghĩa là gì?
- [x] 95% request xong trong không quá 300ms
- [ ] Trung bình là 300ms
- [ ] 95 request mất 300ms
- [ ] Chậm nhất là 300ms
> Percentile cho thấy trải nghiệm phần đuôi.

## Vì sao không chỉ nhìn latency trung bình?
- [x] Trung bình che mất các request rất chậm
- [ ] Trung bình khó tính
- [ ] Trung bình luôn lớn hơn p99
- [ ] Công cụ không hỗ trợ
> Vài request chậm ít ảnh hưởng trung bình.

## Công cụ nào theo dõi counter của tiến trình .NET đang chạy?
- [x] dotnet-counters
- [ ] git bisect
- [ ] psql
- [ ] npm audit
> dotnet-counters xem CPU, GC, thread pool theo thời gian thực.

## Truy vấn EF Core chỉ đọc nên thêm gì để giảm chi phí?
- [x] AsNoTracking()
- [ ] ToList() sớm
- [ ] Include mọi bảng
- [ ] Lazy loading
> Không cần change tracker khi không sửa entity.

## Projection (Select) giúp gì?
- [x] Chỉ lấy cột cần dùng
- [ ] Tự tạo index
- [ ] Khóa dòng
- [ ] Tăng pool size
> Giảm dữ liệu truyền và bộ nhớ.

## Cache phù hợp nhất với dữ liệu nào?
- [x] Đọc nhiều, ít đổi, chấp nhận hơi cũ
- [ ] Đổi liên tục và cần chính xác tuyệt đối
- [ ] Chỉ dùng một lần
- [ ] Mật khẩu dạng rõ
> Cache đổi độ tươi lấy tốc độ.

## Dấu hiệu của N+1 query?
- [x] Một request sinh rất nhiều truy vấn gần giống nhau
- [ ] Một truy vấn có JOIN
- [ ] Có index thừa
- [ ] CPU bằng 0
> Xem log SQL để phát hiện.

## Baseline trong tối ưu hiệu năng là gì?
- [x] Số đo ban đầu để so sánh mọi thay đổi
- [ ] Mức tải tối đa mà server chịu được
- [ ] Cấu hình mặc định của framework
- [ ] Mục tiêu latency khách hàng yêu cầu
> Không có baseline thì không biết có cải thiện hay không.

## Vì sao cần warm-up trước khi đo tải?
- [x] Để JIT, cache, pool vào trạng thái ổn định
- [ ] Để công cụ tải tự sinh thêm dữ liệu
- [ ] Để server xóa hết log cũ trước khi đo
- [ ] Để giảm số kết nối xuống bằng không
> Vài request đầu thường chậm bất thường.

## Throughput đo cái gì?
- [x] Số request xử lý mỗi giây
- [ ] Thời gian của một request
- [ ] Tỷ lệ request bị lỗi
- [ ] Dung lượng RAM đang dùng
> Latency là thời gian, throughput là lưu lượng.

## p50 còn được gọi là gì?
- [x] Median
- [ ] Mean
- [ ] Mode
- [ ] Max
> Một nửa số request nhanh hơn giá trị này.

## Có được lấy trung bình p99 của nhiều server để ra p99 toàn hệ thống không?
- [x] Không, cần gộp histogram rồi tính lại
- [ ] Được, đó là cách tính chính xác nhất
- [ ] Được, nếu các server cùng cấu hình
- [ ] Không, vì p99 luôn bằng giá trị max
> Percentile không cộng hay trung bình được.

## Một trang gọi nhiều API thì đuôi chậm ảnh hưởng thế nào?
- [x] Dễ dính ít nhất một request chậm hơn
- [ ] Các request chậm tự bù trừ cho nhau
- [ ] Latency trang bằng request nhanh nhất
- [ ] Đuôi chậm biến mất nhờ lấy trung bình
> Càng nhiều lần gọi, xác suất dính đuôi càng cao.

## Công cụ PostgreSQL nào cho thống kê các truy vấn tốn thời gian?
- [x] pg_stat_statements
- [ ] pg_dump
- [ ] pg_basebackup
- [ ] pg_restore
> Nó gộp theo dạng câu lệnh với số lần gọi và tổng thời gian.

## Theo tư duy Amdahl, nên tối ưu phần nào trước?
- [x] Phần chiếm nhiều thời gian nhất
- [ ] Phần có ít dòng code nhất
- [ ] Phần được viết gần đây nhất
- [ ] Phần dễ đọc hiểu nhất
> Cải thiện phần 2% thì tổng chỉ đổi tối đa 2%.

## dotnet-counters dùng để làm gì?
- [x] Theo dõi số liệu runtime đang chạy
- [ ] Đếm số dòng code trong solution
- [ ] Tạo migration cho database
- [ ] Sinh dữ liệu giả để load test
> Ví dụ CPU, GC, thread pool.

## Một truy vấn 5 ms chạy 10.000 lần và một truy vấn 2 s chạy 1 lần, cái nào tốn tổng thời gian hơn?
- [x] Truy vấn 5 ms, tổng 50 giây
- [ ] Truy vấn 2 s, tổng 2 giây
- [ ] Hai truy vấn bằng nhau
- [ ] Không thể so sánh được
> Nhìn tổng thời gian, không chỉ truy vấn chậm nhất.

## Lọc và tổng hợp nên làm ở đâu?
- [x] Ở database, chỉ trả kết quả cần
- [ ] Kéo cả bảng về rồi lọc ở RAM
- [ ] Gửi hết về client để tự lọc
- [ ] Lọc trong middleware của API
> Giảm dữ liệu truyền và bộ nhớ.

## ExecuteUpdateAsync trong EF Core có lợi gì?
- [x] Cập nhật hàng loạt không cần nạp entity
- [ ] Tự tạo index cho cột được cập nhật
- [ ] Luôn khóa bảng để tránh xung đột
- [ ] Theo dõi mọi entity trước khi ghi
> Một câu UPDATE chạy thẳng ở database.

## AsSplitQuery giải quyết vấn đề gì?
- [x] Dòng nhân bản khi Include nhiều tập con
- [ ] Kết nối bị rò rỉ khi quên dispose
- [ ] Tracking làm tốn bộ nhớ khi đọc
- [ ] Tham số SQL bị ghép thành chuỗi
> Đổi lại là thêm round trip.

## Dapper khác EF Core chủ yếu ở điểm nào?
- [x] Bạn tự viết SQL, thư viện chỉ map
- [ ] Dapper tự sinh migration cho bảng
- [ ] Dapper theo dõi thay đổi của entity
- [ ] Dapper không hỗ trợ tham số hóa
> Dapper là micro-ORM.

## Trong cache-aside, đọc bị miss thì làm gì?
- [x] Đọc DB rồi ghi kết quả vào cache
- [ ] Trả lỗi 404 cho client ngay
- [ ] Chờ cache tự nạp dữ liệu
- [ ] Ghi giá trị rỗng vào database
> Ứng dụng tự quản việc nạp cache.

## TTL của cache quyết định điều gì?
- [x] Độ cũ tối đa của dữ liệu được phục vụ
- [ ] Số key tối đa mà cache chứa được
- [ ] Thời gian tối đa của một truy vấn DB
- [ ] Số client được đọc key cùng lúc
> Chọn theo mức chấp nhận dữ liệu cũ.

## Dữ liệu nào không nên cache?
- [x] Số dư cần chính xác tức thời
- [ ] Danh sách giống mèo ít đổi
- [ ] Cấu hình hiển thị công khai
- [ ] Trang giới thiệu tĩnh
> Dữ liệu đổi liên tục và phải đúng thì đọc từ nguồn gốc.

## Ưu tiên nào đáng làm trước khi lập kế hoạch tối ưu?
- [x] Tác động lớn mà công sức nhỏ
- [ ] Tác động nhỏ mà công sức lớn
- [ ] Việc thú vị nhất về kỹ thuật
- [ ] Việc liên quan công nghệ mới
> Đó là quick win.

## Error rate tăng vọt khi load test nghĩa là gì đối với số latency?
- [x] Latency đẹp có thể vô nghĩa vì lỗi trả nhanh
- [ ] Latency càng đáng tin hơn vì lúc đó server đang chạy hết sức
- [ ] Không ảnh hưởng gì tới kết quả đo
- [ ] Chỉ ảnh hưởng tới dung lượng log
> Luôn đọc latency cùng tỷ lệ lỗi.
