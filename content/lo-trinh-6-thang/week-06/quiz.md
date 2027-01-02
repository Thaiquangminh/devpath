---
title: Test tuần 6: Caching, Redis và tối ưu API
---

## Lệnh Redis nào đặt key kèm thời hạn?
- [x] SET key value EX 60
- [ ] SET key value NX 60
- [ ] SETNX key value 60
- [ ] SET key value KEEPTTL 60
> EX đặt TTL theo giây.

## Trong cache-aside, khi cache miss thì ai đọc DB?
- [x] Ứng dụng đọc DB rồi ghi vào cache
- [ ] Redis tự đọc DB thông qua một data loader
- [ ] Database đẩy dòng mới sang Redis bằng trigger
- [ ] Một job nền nạp cache rồi request mới đọc
> Ứng dụng điều phối cả hai.

## Sau khi cập nhật DB, cách invalidation phổ biến là?
- [x] Xóa key cache liên quan
- [ ] Đặt TTL dài hơn cho key liên quan
- [ ] Ghi giá trị mới vào key trước khi commit
- [ ] Xóa key trước khi mở transaction
> Lần đọc sau sẽ nạp dữ liệu mới.

## Cache stampede là gì?
- [x] Key hết hạn, nhiều request cùng đổ vào DB
- [ ] Redis đầy bộ nhớ và đẩy key hàng loạt
- [ ] Hỏi liên tục key không tồn tại nên lần nào cũng xuống DB
- [ ] Nhiều request cùng ghi đè một key bằng giá trị cũ
> Chống bằng lock, TTL lệch ngẫu nhiên hoặc làm mới sớm.

## Thêm jitter vào TTL để làm gì?
- [x] Tránh nhiều key hết hạn cùng lúc
- [ ] Tránh một key nóng bị nhiều request nạp lại
- [ ] Kéo dài tuổi của key mỗi lần được đọc
- [ ] Tránh Redis đẩy key khi đầy bộ nhớ
> Rải đều thời điểm hết hạn.

## Vượt rate limit nên trả mã nào?
- [x] 429 Too Many Requests
- [ ] 503 Service Unavailable
- [ ] 403 Forbidden
- [ ] 408 Request Timeout
> Có thể kèm header Retry-After.

## Retry an toàn cần điều kiện gì?
- [x] Thao tác idempotent, có giới hạn và backoff
- [ ] Thao tác là POST, có giới hạn và backoff
- [ ] Có backoff, không cần giới hạn số lần
- [ ] Lỗi trả về nhanh, thử lại ngay ba lần
> Retry bừa làm sự cố nặng thêm.

## Vì sao mọi lời gọi mạng cần timeout?
- [x] Tránh tài nguyên bị giữ vô hạn khi bên kia treo
- [ ] Để bên kia biết mà hủy thao tác đang làm dở
- [ ] Để thao tác ghi chắc chắn không bị thực hiện
- [ ] Để circuit breaker có thể đóng lại sớm hơn
> Chờ vô hạn dẫn tới lỗi dây chuyền.

## Lệnh nào đặt key trong Redis kèm thời hạn 60 giây?
- [x] SET k v EX 60
- [ ] SET k v PX 60
- [ ] SET k v XX 60
- [ ] EXPIRE k v 60
> EX đặt TTL tính bằng giây.

## Kiểu dữ liệu Redis nào phù hợp cho bảng xếp hạng theo điểm?
- [x] Sorted set
- [ ] Set
- [ ] List
- [ ] Hash
> ZADD lưu phần tử kèm điểm và giữ thứ tự.

## Vì sao không dùng KEYS * trên production?
- [x] Quét toàn bộ key và chặn Redis
- [ ] Nó chỉ thấy các key đã đặt TTL nên thiếu
- [ ] Nó làm mất TTL của các key được liệt kê
- [ ] Nó chỉ quét một phần key nên kết quả thiếu
> Dùng SCAN để duyệt từng phần.

## Redis bị lỗi trong lúc API đọc cache thì nên làm gì?
- [x] Bắt lỗi, ghi log và đọc từ DB
- [ ] Trả 503 để client thử lại khi Redis sống lại
- [ ] Retry Redis vài lần với timeout mặc định rồi mới đọc DB
- [ ] Trả dữ liệu rỗng và ghi log cảnh báo
> Cache là tăng tốc, không được là điểm chết.

## Negative caching là gì?
- [x] Cache ngắn hạn cả kết quả không tồn tại
- [ ] Xóa cache khi phát hiện dữ liệu đã sai
- [ ] Cache phản hồi lỗi 500 để khỏi gọi lại DB
- [ ] Nhớ các key miss nhiều để không cache chúng
> Tránh dội DB vì cùng một id không tồn tại.

## Khi ghi dữ liệu trong cache-aside, thứ tự thường được khuyên là gì?
- [x] Cập nhật DB trước rồi xóa cache
- [ ] Xóa cache trước rồi mới cập nhật DB
- [ ] Cập nhật cache trước rồi mới cập nhật DB
- [ ] Xóa cache trong transaction đang chưa commit
> Xóa trước dễ để request khác nạp lại bản cũ.

## Vì sao vẫn nên đặt TTL dù đã xóa key khi ghi?
- [x] Làm lưới an toàn khi xóa bị lỡ hoặc đua
- [ ] Vì xóa key chỉ có hiệu lực khi key có TTL
- [ ] Để Redis biết key nào được phép xóa khi ghi
- [ ] Để việc xóa và commit trở thành nguyên tử
> TTL giới hạn thời gian dữ liệu sai tồn tại.

## Version key giúp gì cho cache danh sách?
- [x] Đổi version là bỏ qua loạt key cũ
- [ ] Giữ lại lịch sử các bản cũ để quay lại
- [ ] Tự xóa các key cũ ngay khi đổi version
- [ ] Ngăn nhiều request cùng nạp một danh sách
> Khỏi phải tìm và xóa từng key danh sách.

## Cache stampede xảy ra khi nào?
- [x] Key nóng hết hạn và nhiều request cùng miss
- [ ] Redis đầy bộ nhớ nên đẩy hàng loạt key ít dùng
- [ ] Nhiều request hỏi các id không hề tồn tại
- [ ] Một key quá lớn làm Redis chặn các lệnh khác
> Tất cả cùng đổ vào DB.

## Jitter cho TTL nghĩa là gì?
- [x] Cộng thêm khoảng ngẫu nhiên vào TTL
- [ ] Lệch thời điểm retry giữa các client bị lỗi
- [ ] Gia hạn TTL mỗi khi key được đọc lại
- [ ] Đặt TTL ngắn cho kết quả không tìm thấy
> Tránh nhiều key hết hạn cùng lúc.

## Single-flight làm gì?
- [x] Chỉ một request nạp lại, số còn lại chờ
- [ ] Mỗi instance nạp một bản rồi so kết quả
- [ ] Request đến sau nhận lỗi để thử lại
- [ ] Trả bản cũ cho tất cả, không ai nạp lại
> Giảm tải DB khi key nóng hết hạn.

## Vượt giới hạn rate limit nên trả mã nào?
- [x] 429 kèm Retry-After
- [ ] 503 kèm Retry-After
- [ ] 403 kèm Retry-After
- [ ] 409 kèm Retry-After
> 429 Too Many Requests là lỗi phía client.

## Thuật toán nào cho phép bùng nổ ngắn nhưng giữ tốc độ trung bình?
- [x] Token bucket
- [ ] Fixed window
- [ ] Sliding window log
- [ ] Concurrency limiter
> Token tích lũy được dùng cho đợt request dồn.

## Nhược điểm của fixed window là gì?
- [x] Có thể dồn gấp đôi quanh ranh giới cửa sổ
- [ ] Tốn bộ nhớ vì lưu mốc thời gian từng request
- [ ] Không cho phép bùng nổ ngắn trong một cửa sổ
- [ ] Bộ đếm không reset được khi sang cửa sổ mới
> Cuối cửa sổ này và đầu cửa sổ sau đều được phép.

## API chạy nhiều instance thì bộ đếm rate limit nên đặt ở đâu?
- [x] Kho chung như Redis
- [ ] RAM từng instance, chia đều hạn mức
- [ ] RAM từng instance, kèm sticky session
- [ ] Bảng cấu hình đọc một lần khi khởi động
> Đếm riêng thì giới hạn thực bị nhân theo số instance.

## Lỗi nào đáng retry?
- [x] 503 tạm thời
- [ ] 400 dữ liệu sai
- [ ] 401 thiếu token
- [ ] 409 xung đột nghiệp vụ
> Chỉ lỗi thoáng qua mới có cơ hội thành công khi thử lại.

## Exponential backoff là gì?
- [x] Thời gian chờ tăng dần theo cấp số nhân
- [ ] Chờ tăng đều thêm một giây sau mỗi lần thử
- [ ] Chờ ngẫu nhiên quanh một mức cố định
- [ ] Ngừng gọi một thời gian khi lỗi vượt ngưỡng
> Cho phía bị gọi thời gian hồi phục.

## Ba tầng đều retry 3 lần (mỗi tầng tối đa 3 lần gọi) thì tầng cuối có thể nhận bao nhiêu lần gọi?
- [x] 27
- [ ] 9
- [ ] 12
- [ ] 64
> Retry nhân nhau qua các tầng: 3 x 3 x 3.

## Hit ratio thấp cho thấy điều gì?
- [x] Cache tốn công mà ít mang lại lợi ích
- [ ] Database đang trả dữ liệu cũ cho cache
- [ ] TTL quá dài làm dữ liệu trong cache bị cũ
- [ ] Stampede đang xảy ra ở một key rất nóng
> Xem lại key, TTL hoặc bỏ cache.

## Timeout của cuộc gọi ra ngoài nên đặt thế nào so với timeout của người gọi mình?
- [x] Nhỏ hơn
- [ ] Bằng đúng timeout của người gọi
- [ ] Lớn hơn để chắc chắn nhận được kết quả
- [ ] Bằng timeout người gọi nhân số lần retry
> Để còn thời gian xử lý lỗi và trả lời trước khi bị bỏ.

## Người dùng sửa hồ sơ xong thì vẫn thấy tên cũ trong vài phút. Code ghi database nhưng không đụng cache. Sửa thế nào?
- [ ] Giảm kích thước `maxmemory` để key cũ bị đẩy ra sớm
- [ ] Tăng TTL để lần nạp lại diễn ra khi database đã chắc chắn ổn định
- [x] Xoá key hồ sơ sau khi commit thành công
- [ ] Đổi kiểu lưu từ chuỗi JSON sang hash để Redis tự đồng bộ dữ liệu
> Đường ghi phải vô hiệu cache; TTL chỉ là lưới đỡ cuối.

## Bạn đếm số lần gọi API bằng `INCR` rồi `EXPIRE` riêng. App chết giữa hai lệnh. Rủi ro?
- [ ] Bộ đếm về 0 ngay lập tức nên người dùng được gọi không giới hạn
- [ ] Redis tự đặt hạn mặc định 60 giây cho mọi key được tạo bằng `INCR`
- [ ] Lệnh `INCR` bị hoàn tác vì Redis coi hai lệnh liên tiếp là một giao dịch
- [x] Key không có hạn, bộ đếm tăng mãi và người dùng bị chặn hẳn
> Gộp hai bước trong một Lua script để không có khoảng hở.

## Redis được dùng làm cache và bị `kill -9` rồi khởi động lại. Thiết kế đúng phải chịu được điều gì?
- [ ] Không mất gì vì Redis luôn ghi đĩa trước khi trả lời mỗi lệnh
- [ ] Mất cấu hình chính sách đẩy key nên phải cài đặt lại toàn bộ máy chủ
- [ ] Mất dữ liệu trong database vì cache và database cùng ghi chung một log
- [x] Mất một phần key và dựng lại được từ database
> Với snapshot mặc định, key mới có thể mất. Cache không được là nguồn sự thật duy nhất.

## Key chứa một tập hợp hàng triệu phần tử cần xoá mà không làm khựng Redis. Dùng gì?
- [ ] `KEYS` để tìm từng phần tử rồi xoá lần lượt trong một lệnh duy nhất
- [ ] `DEL` vì lệnh xoá luôn mất thời gian như nhau với mọi key
- [x] `UNLINK` để phần giải phóng bộ nhớ chạy nền
- [ ] `FLUSHDB` để Redis bỏ toàn bộ dữ liệu cho nhanh rồi nạp lại từ đầu
> `UNLINK` gỡ key ngay và dọn bộ nhớ ở luồng khác.

## Khi Redis lỗi, endpoint đăng nhập có rate limit dựa trên Redis nên cân nhắc điều gì?
- [ ] Trả 200 kèm token tạm để người dùng vào được trong lúc chờ Redis sống lại
- [ ] Luôn cho qua vì người dùng hợp lệ quan trọng hơn mọi rủi ro dò mật khẩu
- [ ] Tắt hẳn việc kiểm tra mật khẩu cho tới khi bộ đếm hoạt động bình thường
- [x] Chặn hay cho qua, rồi ghi rõ quyết định và có lớp dự phòng
> Fail open hay fail closed là đánh đổi giữa sẵn sàng và an toàn, không nên để xảy ra ngẫu nhiên.

## Trang web phải xong trong 2 giây, phần gọi API ngoài còn khoảng 1,5 giây. Cấu hình nào khớp ngân sách?
- [ ] Giữ mặc định 100 giây của `HttpClient` rồi để trình duyệt tự huỷ
- [x] Tổng hạn chót 1,5 giây bao cả các lần thử và khoảng chờ
- [ ] Mỗi lần thử được 1,5 giây và cho phép thử lại tối đa ba lần
- [ ] Timeout tầng trong 5 giây và tầng ngoài 1 giây để trả lời sớm cho khách
> Ngân sách là cho cả thao tác, không phải cho từng lần thử.

## Ba tầng gọi nhau, tầng nào cũng thử tối đa 3 lần. Vì sao nên chỉ retry ở một tầng?
- [ ] Retry ở nhiều tầng làm mỗi lần thử dùng chung một Idempotency-Key
- [ ] Framework chỉ cho đăng ký một chính sách retry trong mỗi hệ thống
- [x] Số lời gọi nhân lên theo tầng và đè dịch vụ đang yếu
- [ ] Tầng ngoài không nhận được mã lỗi nào khi tầng trong đã từng thử lại rồi
> Ba tầng mỗi tầng 3 lần cho ra 27 lời gọi ở tầng cuối.

## Trước khi thêm cache cho một endpoint, câu hỏi đầu tiên nên là gì?
- [x] Có số đo cho thấy chỗ chậm mà cache giải quyết được không
- [ ] Nên chọn thư viện Redis nào có nhiều sao nhất trên trang chia sẻ mã
- [ ] Đặt TTL bao nhiêu giờ thì tỉ lệ hit đạt mức cao nhất có thể được
- [ ] Có thể cache mọi bảng trong database để khỏi phải chọn endpoint không
> Cache thêm độ phức tạp và dữ liệu cũ, chỉ đáng khi đo thấy cần.

## `SET k v NX` khi `k` đã tồn tại. Kết quả?
- [x] Không ghi và giữ giá trị cũ
- [ ] Ghi đè luôn bằng giá trị mới
- [ ] Xóa key rồi báo lỗi
- [ ] Nối thêm vào giá trị cũ
> NX là chỉ ghi khi chưa có.

## Vì sao TTL vẫn cần khi đã xóa cache lúc ghi?
- [x] Phòng lần xóa bị lỗi hoặc bị sót
- [ ] Để database biết key hết hạn
- [ ] Để tăng tỉ lệ hit của cache
- [ ] Redis bắt buộc mọi key có hạn
> Lưới an toàn.

## Retry 3 lần cho lỗi mạng khi dịch vụ sập hẳn. Lưu lượng tới nó?
- [ ] Giảm còn một phần ba
- [x] Tăng gấp nhiều lần
- [ ] Giữ nguyên như cũ
- [ ] Giảm dần về 0
> Cần cầu dao và ngân sách retry.

## Fallback khi dịch vụ gợi ý sập?
- [x] Trả trang không có phần gợi ý
- [ ] Thử lại không giới hạn số lần
- [ ] Chờ tới khi dịch vụ sống lại
- [ ] Trả 500 cho cả trang chính
> Tính năng phụ không nên kéo sập tính năng chính.

## Rate limit nên trả lời ở đâu để rẻ nhất?
- [x] Sớm, trước khi làm việc tốn kém
- [ ] Sau khi đã truy vấn database
- [ ] Trong khối `finally` của endpoint
- [ ] Sau khi dựng xong response
> Từ chối phải rẻ.

## Cache kết quả kiểm quyền 1 giờ. Rủi ro?
- [ ] Người dùng bị đăng xuất liên tục
- [x] Quyền đã thu hồi vẫn còn dùng được
- [ ] Database bị đọc nhiều hơn trước
- [ ] Redis không lưu được kết quả kiểu bool
> Dữ liệu quyết định bảo mật cần hạn rất ngắn hoặc xóa chủ động.

## Hai request: đọc miss lấy bản cũ, ghi và xóa cache, rồi request đọc ghi cache. Kết quả?
- [ ] Cache giữ bản mới vì xóa sau
- [ ] Redis từ chối lần ghi muộn
- [ ] Database bị ghi đè bản cũ
- [x] Cache giữ bản cũ tới khi hết TTL
> Cửa sổ hiếm nhưng có thật của cache-aside.

## Đo cache bằng một key duy nhất gọi lặp. Vì sao sai lệch?
- [ ] Một key không đo được độ trễ
- [ ] TTL bị kéo dài sau mỗi lần đọc
- [ ] Redis giới hạn số lần đọc một key
- [x] Hit gần 100%, khác truy cập thật
> Phân bố key quyết định tỉ lệ hit.
