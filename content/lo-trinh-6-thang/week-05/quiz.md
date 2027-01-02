---
title: Test tuần 5: Đo hiệu năng và profiling
---

## Việc đầu tiên khi tối ưu hiệu năng là gì?
- [x] Đo và xác định nút thắt
- [ ] Thêm cache
- [ ] Thêm index
- [ ] Tăng pool
> Không đo thì không biết sửa gì và có tốt hơn không.

## p95 = 300ms nghĩa là gì?
- [x] 95% request xong trong không quá 300ms
- [ ] Latency trung bình của 95% request đầu là 300ms
- [ ] 5% request xong trong không quá 300ms
- [ ] 95% thời gian server phản hồi đúng 300ms
> Percentile cho thấy trải nghiệm phần đuôi.

## Vì sao không chỉ nhìn latency trung bình?
- [x] Trung bình che mất các request rất chậm
- [ ] Trung bình bị warm-up chi phối nên không lặp lại được
- [ ] Trung bình không tính được từ nhiều server
- [ ] Trung bình bỏ qua các request bị timeout
> Vài request chậm ít ảnh hưởng trung bình.

## Công cụ nào theo dõi counter của tiến trình .NET đang chạy?
- [x] dotnet-counters
- [ ] dotnet-dump
- [ ] dotnet-gcdump
- [ ] dotnet-user-secrets
> dotnet-counters xem CPU, GC, thread pool theo thời gian thực.

## Truy vấn EF Core chỉ đọc nên thêm gì để giảm chi phí?
- [x] AsNoTracking()
- [ ] AsSplitQuery()
- [ ] AsAsyncEnumerable()
- [ ] TagWith()
> Không cần change tracker khi không sửa entity.

## Projection (Select) giúp gì?
- [x] Chỉ lấy cột cần dùng
- [ ] Nạp đủ quan hệ liên quan
- [ ] Giữ entity được theo dõi
- [ ] Hoãn truy vấn tới khi đọc
> Giảm dữ liệu truyền và bộ nhớ.

## Cache phù hợp nhất với dữ liệu nào?
- [x] Đọc nhiều, ít đổi, chấp nhận hơi cũ
- [ ] Đổi liên tục và cần chính xác tức thời
- [ ] Mỗi request một khóa gần như không lặp lại
- [ ] Kết quả của thao tác ghi cần kiểm tra lại
> Cache đổi độ tươi lấy tốc độ.

## Dấu hiệu của N+1 query?
- [x] Một request sinh rất nhiều truy vấn gần giống nhau
- [ ] Một truy vấn JOIN trả rất nhiều dòng trùng
- [ ] Một truy vấn đơn lẻ quét cả bảng lớn
- [ ] Một request mở nhiều kết nối cùng lúc
> Xem log SQL để phát hiện.

## Baseline trong tối ưu hiệu năng là gì?
- [x] Số đo ban đầu để so sánh mọi thay đổi
- [ ] Mục tiêu latency cần đạt sau khi tối ưu
- [ ] Mức tải tối đa trước khi bắt đầu có lỗi
- [ ] Số đo tốt nhất trong các lần đã chạy
> Không có baseline thì không biết có cải thiện hay không.

## Vì sao cần warm-up trước khi đo tải?
- [x] Để JIT, cache, pool vào trạng thái ổn định
- [ ] Để làm đầy bảng dữ liệu trước khi đo
- [ ] Để server xóa cache cũ trước khi đo
- [ ] Để đo riêng được chi phí khởi động
> Vài request đầu thường chậm bất thường.

## Throughput đo cái gì?
- [x] Số request xử lý mỗi giây
- [ ] Thời gian xử lý một request
- [ ] Số request đang chờ cùng lúc
- [ ] Số người dùng đang kết nối
> Latency là thời gian, throughput là lưu lượng.

## p50 còn được gọi là gì?
- [x] Median
- [ ] Mean
- [ ] Mode
- [ ] Midrange
> Một nửa số request nhanh hơn giá trị này.

## Có được lấy trung bình p99 của nhiều server để ra p99 toàn hệ thống không?
- [x] Không, cần gộp histogram rồi tính lại
- [ ] Được, nếu lấy trung bình theo số request
- [ ] Được, nếu các server cùng cấu hình
- [ ] Không, cần lấy p99 lớn nhất làm p99 chung
> Percentile không cộng hay trung bình được.

## Một trang gọi nhiều API thì đuôi chậm ảnh hưởng thế nào?
- [x] Dễ dính ít nhất một request chậm hơn
- [ ] Đuôi chậm bù trừ giữa các lời gọi song song
- [ ] Latency trang bằng trung bình các lời gọi
- [ ] Tỉ lệ trang chậm bằng tỉ lệ một API chậm
> Càng nhiều lần gọi, xác suất dính đuôi càng cao.

## Công cụ PostgreSQL nào cho thống kê các truy vấn tốn thời gian?
- [x] pg_stat_statements
- [ ] pg_stat_activity
- [ ] pg_stat_user_tables
- [ ] pg_locks
> Nó gộp theo dạng câu lệnh với số lần gọi và tổng thời gian.

## Theo tư duy Amdahl, nên tối ưu phần nào trước?
- [x] Phần chiếm nhiều thời gian nhất
- [ ] Phần dễ tối ưu nhất
- [ ] Phần chạy chậm nhất mỗi lần gọi
- [ ] Phần được gọi nhiều nhất
> Cải thiện phần 2% thì tổng chỉ đổi tối đa 2%.

## dotnet-counters dùng để làm gì?
- [x] Theo dõi số liệu runtime đang chạy
- [ ] Ghi lại dump bộ nhớ để phân tích sau
- [ ] Ghi lại từng câu SQL ứng dụng gửi đi
- [ ] Đo thời gian chạy của từng phương thức
> Ví dụ CPU, GC, thread pool.

## Một truy vấn 5 ms chạy 10.000 lần và một truy vấn 2 s chạy 1 lần, cái nào tốn tổng thời gian hơn?
- [x] Truy vấn 5 ms, tổng 50 giây
- [ ] Truy vấn 2 s, vì mỗi lần chậm hơn 400 lần
- [ ] Hai truy vấn tốn tổng thời gian ngang nhau
- [ ] Truy vấn 5 ms, tổng khoảng 5 giây
> Nhìn tổng thời gian, không chỉ truy vấn chậm nhất.

## Lọc và tổng hợp nên làm ở đâu?
- [x] Ở database, chỉ trả kết quả cần
- [ ] Lọc ở database, còn tổng hợp kéo về RAM làm
- [ ] Kéo dữ liệu về rồi lọc bằng LINQ trên RAM
- [ ] Phân trang ở database rồi lọc ở ứng dụng
> Giảm dữ liệu truyền và bộ nhớ.

## ExecuteUpdateAsync trong EF Core có lợi gì?
- [x] Cập nhật hàng loạt không cần nạp entity
- [ ] Cập nhật entity đang theo dõi rồi mới ghi
- [ ] Gom thay đổi lại để SaveChanges ghi một lần
- [ ] Tự kiểm tra concurrency token của từng dòng
> Một câu UPDATE chạy thẳng ở database.

## AsSplitQuery giải quyết vấn đề gì?
- [x] Dòng nhân bản khi Include nhiều tập con
- [ ] Số truy vấn tăng theo số dòng cha (N+1)
- [ ] Change tracker giữ quá nhiều entity
- [ ] Truy vấn không dùng được index khi Include
> Đổi lại là thêm round trip.

## Dapper khác EF Core chủ yếu ở điểm nào?
- [x] Bạn tự viết SQL, thư viện chỉ map
- [ ] Dapper sinh SQL từ LINQ nhanh hơn EF
- [ ] Dapper theo dõi thay đổi nhẹ hơn EF
- [ ] Dapper tự cache kết quả của truy vấn
> Dapper là micro-ORM.

## Trong cache-aside, đọc bị miss thì làm gì?
- [x] Đọc DB rồi ghi kết quả vào cache
- [ ] Trả giá trị rỗng rồi nạp cache ở nền
- [ ] Ghi DB trước rồi đọc lại từ cache
- [ ] Đọc DB và trả về, không ghi vào cache
> Ứng dụng tự quản việc nạp cache.

## TTL của cache quyết định điều gì?
- [x] Độ cũ tối đa của dữ liệu được phục vụ
- [ ] Thời gian key được giữ kể từ lần đọc cuối
- [ ] Thời gian chờ tối đa khi đọc từ cache
- [ ] Thời điểm dữ liệu trong database được làm mới
> Chọn theo mức chấp nhận dữ liệu cũ.

## Dữ liệu nào không nên cache?
- [x] Số dư cần chính xác tức thời
- [ ] Danh sách giống mèo ít thay đổi
- [ ] Kết quả thống kê chấp nhận trễ vài phút
- [ ] Trang hồ sơ công khai được xem nhiều
> Dữ liệu đổi liên tục và phải đúng thì đọc từ nguồn gốc.

## Ưu tiên nào đáng làm trước khi lập kế hoạch tối ưu?
- [x] Tác động lớn mà công sức nhỏ
- [ ] Tác động lớn nhất, bất kể công sức
- [ ] Công sức nhỏ nhất, bất kể tác động
- [ ] Phần có code khó đọc nhất
> Đó là quick win.

## Error rate tăng vọt khi load test nghĩa là gì đối với số latency?
- [x] Latency đẹp có thể vô nghĩa vì lỗi trả nhanh
- [ ] Latency vẫn đúng vì chỉ đo request được gửi đi
- [ ] Latency luôn xấu hơn thật vì lỗi trả về chậm
- [ ] Chỉ throughput bị sai, còn phân vị vẫn đúng
> Luôn đọc latency cùng tỷ lệ lỗi.

## Báo cáo ghi "nhanh gấp 10 lần" nhưng bản trước đo 10 người dùng, bản sau 20. Vấn đề?
- [ ] Bản sau đo nhiều người hơn nên càng chắc chắn
- [ ] Cần chia kết quả bản sau cho hai là so được
- [ ] Phải dùng trung bình thay p95 mới so được
- [x] Hai điều kiện khác nhau nên không so được
> Giữ nguyên kịch bản, dữ liệu, máy.

## Độ trễ cao, CPU app thấp, thời gian database gần bằng cả request. Nghi gì?
- [ ] Thread pool bị chiếm bởi việc tính toán
- [ ] GC gen 2 chạy liên tục làm dừng ứng dụng
- [ ] Serialize response lớn tốn nhiều thời gian
- [x] Truy vấn nặng hoặc đang chờ khóa
> Thời gian nằm trong database.

## Sau khi thêm index, plan mất nút `Sort`. Vì sao?
- [ ] `LIMIT` nhỏ nên PostgreSQL bỏ bước sắp
- [x] Index đã trả dòng đúng thứ tự cần
- [ ] Kết quả đã nằm sẵn trong shared buffers
- [ ] Planner chuyển phần sắp xếp vào Seq Scan
> Đọc theo index rồi dừng khi đủ dòng.

## Vì sao khi sửa dữ liệu nên xóa key cache thay vì ghi giá trị mới vào?
- [ ] Xóa key thì không cần đặt TTL cho cache nữa
- [ ] Ghi vào cache tốn hơn xóa một key rất nhiều
- [ ] Xóa key làm database và cache thành nguyên tử
- [x] Request cũ có thể ghi đè sau request mới
> Thứ tự tới cache có thể khác thứ tự tới database.

## Muốn biết request chậm ở bước nào mà chưa cài công cụ gì. Cách rẻ?
- [ ] Chạy load test với nhiều người dùng hơn
- [x] Log thời gian từng bước bằng `Stopwatch`
- [ ] Xem p99 tổng của endpoint theo thời gian
- [ ] Đọc code tìm vòng lặp dài nhất trong handler
> Chia thời gian một request rồi cộng lại xem có khớp.

## Người dùng ảo chờ phản hồi rồi mới gửi tiếp. Khi server chậm đi thì tải thế nào?
- [ ] Vẫn giữ nguyên số request mỗi giây
- [x] Tự giảm theo, che bớt vấn đề
- [ ] Tăng lên để bù số request bị chậm
- [ ] Giảm, nhưng kết quả đo vẫn như thật
> Mô hình đóng: throughput phụ thuộc tốc độ trả lời.

## Endpoint trả 50 KB, màn hình chỉ dùng tên và tuổi. Sửa gì trước?
- [ ] Nén response trước khi trả về
- [ ] Thêm cache cho cả response 50 KB
- [ ] Thêm AsNoTracking cho truy vấn
- [x] Chỉ chọn cột cần, ra DTO
> Ít dữ liệu thì ít đọc, ít truyền, ít serialize.

## p99 rất cao, p50 thấp, pool thỉnh thoảng đầy. Lời giải thích hợp lý?
- [x] Một phần request phải chờ kết nối
- [ ] CPU của app luôn gần mức tối đa
- [ ] Mọi request đều chạy cùng một truy vấn chậm
- [ ] GC chạy ở mọi request làm chậm đều
> Chờ pool tạo đuôi dài cho một phần request.

## Công cụ đo gửi request mới chỉ sau khi nhận phản hồi. Khi server đứng, số đo?
- [ ] Xấu hơn thật vì request dồn vào hàng
- [ ] Đúng vì mỗi request được đo đầy đủ
- [x] Đẹp hơn thật vì ít request được gửi
- [ ] Bằng 0 vì công cụ tự dừng lại
> Coordinated omission.

## p99 của hai máy là 100 và 300 ms. p99 gộp?
- [ ] Đúng 300 ms
- [x] Không tính được từ hai số đó
- [ ] Khoảng 400 ms
- [ ] Đúng 200 ms
> Cần histogram hoặc dữ liệu thô.

## Endpoint chậm do chờ kết nối từ pool. Dấu hiệu?
- [ ] Truy vấn hiện ra rất chậm trong `pg_stat_statements`
- [x] Thời gian lấy kết nối cao, truy vấn vẫn nhanh
- [ ] Mọi request trả lỗi xác thực ngay
- [ ] CPU database đầy còn ứng dụng rảnh
> Database chỉ tính từ lúc nhận câu.

## Một truy vấn 1 ms gọi 300 lần mỗi request. Nên?
- [ ] Tối ưu câu đó xuống 0,9 ms
- [x] Gộp lại thành ít lượt đi về hơn
- [ ] Thêm một index cho câu đó
- [ ] Tăng `max_connections` lên
> Chi phí nằm ở số lần.

## Sửa ba thứ cùng lúc, nhanh hơn 2 lần. Hạn chế?
- [x] Không biết cái nào có tác dụng
- [ ] Không còn lùi lại được về bản cũ
- [ ] Kết quả đo chắc chắn sai
- [ ] Không đo được p95 nữa
> Có thể một cái làm chậm mà bị che.

## Nén phản hồi JSON lớn đánh đổi gì?
- [ ] Mất dữ liệu để bớt dung lượng
- [x] Tốn thêm CPU để bớt byte truyền
- [ ] Tốn thêm truy vấn để bớt RAM
- [ ] Tốn đĩa để bớt thời gian JIT
> Có lợi khi mạng là phần chậm.

## GC chạy liên tục dưới tải. Nghi gì?
- [ ] Đồng hồ hệ thống bị lệch giờ
- [x] Cấp phát quá nhiều đối tượng ngắn hạn
- [ ] Database trả kết quả về quá nhanh cho GC
- [ ] Thiếu index ở bảng được đọc
> Xem tốc độ cấp phát bằng dotnet-counters.

## Cache hit 95%, miss 100 ms, hit 2 ms. Trung bình?
- [x] Khoảng 7 ms
- [ ] Khoảng 95 ms
- [ ] Khoảng 51 ms
- [ ] Khoảng 2 ms
> 0,95×2 + 0,05×100 = 6,9.
