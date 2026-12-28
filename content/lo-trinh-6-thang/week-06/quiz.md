---
title: Test tuần 6: Caching, Redis và tối ưu API
---

## Lệnh Redis nào đặt key kèm thời hạn?
- [x] SET key value EX 60
- [ ] PUT key 60
- [ ] SETTTL value
- [ ] GET key EX 60
> EX đặt TTL theo giây.

## Trong cache-aside, khi cache miss thì ai đọc DB?
- [x] Ứng dụng đọc DB rồi ghi vào cache
- [ ] Redis tự đọc DB
- [ ] DB đẩy sang Redis
- [ ] Client trình duyệt
> Ứng dụng điều phối cả hai.

## Sau khi cập nhật DB, cách invalidation phổ biến là?
- [x] Xóa key cache liên quan
- [ ] Chờ mãi
- [ ] Tắt Redis
- [ ] Tăng pool DB
> Lần đọc sau sẽ nạp dữ liệu mới.

## Cache stampede là gì?
- [x] Key hết hạn, nhiều request cùng đổ vào DB
- [ ] Redis hết RAM
- [ ] Cache trả sai kiểu
- [ ] Key bị trùng tên
> Chống bằng lock, TTL lệch ngẫu nhiên hoặc làm mới sớm.

## Thêm jitter vào TTL để làm gì?
- [x] Tránh nhiều key hết hạn cùng lúc
- [ ] Mã hóa dữ liệu
- [ ] Giảm kích thước value
- [ ] Tăng tốc mạng
> Rải đều thời điểm hết hạn.

## Vượt rate limit nên trả mã nào?
- [x] 429 Too Many Requests
- [ ] 401
- [ ] 500
- [ ] 302
> Có thể kèm header Retry-After.

## Retry an toàn cần điều kiện gì?
- [x] Thao tác idempotent, có giới hạn và backoff
- [ ] Retry vô hạn ngay lập tức
- [ ] Chỉ retry lỗi 400
- [ ] Không đặt timeout
> Retry bừa làm sự cố nặng thêm.

## Vì sao mọi lời gọi mạng cần timeout?
- [x] Tránh tài nguyên bị giữ vô hạn khi bên kia treo
- [ ] Để log đẹp hơn
- [ ] Bắt buộc của C#
- [ ] Để tăng cache hit
> Chờ vô hạn dẫn tới lỗi dây chuyền.

## Lệnh nào đặt key trong Redis kèm thời hạn 60 giây?
- [x] SET k v EX 60
- [ ] GET k 60
- [ ] INCR k 60
- [ ] SADD k 60
> EX đặt TTL tính bằng giây.

## Kiểu dữ liệu Redis nào phù hợp cho bảng xếp hạng theo điểm?
- [x] Sorted set
- [ ] String
- [ ] List
- [ ] Hash
> ZADD lưu phần tử kèm điểm và giữ thứ tự.

## Vì sao không dùng KEYS * trên production?
- [x] Quét toàn bộ key và chặn Redis
- [ ] Xóa hết key sau khi liệt kê
- [ ] Chỉ chạy được khi bật persistence
- [ ] Làm mất TTL của các key
> Dùng SCAN để duyệt từng phần.

## Redis bị lỗi trong lúc API đọc cache thì nên làm gì?
- [x] Bắt lỗi, ghi log và đọc từ DB
- [ ] Trả 500 cho mọi request đọc
- [ ] Retry vô hạn tới khi Redis sống
- [ ] Trả dữ liệu rỗng như thể không có
> Cache là tăng tốc, không được là điểm chết.

## Negative caching là gì?
- [x] Cache ngắn hạn cả kết quả không tồn tại
- [ ] Xóa cache khi dữ liệu bị sai
- [ ] Cache các phản hồi lỗi 500 vĩnh viễn
- [ ] Tắt cache với key ít được đọc
> Tránh dội DB vì cùng một id không tồn tại.

## Khi ghi dữ liệu trong cache-aside, thứ tự thường được khuyên là gì?
- [x] Cập nhật DB trước rồi xóa cache
- [ ] Xóa cache trước rồi mới cập nhật DB
- [ ] Chỉ cập nhật cache, bỏ qua DB
- [ ] Đợi TTL hết rồi mới cập nhật DB
> Xóa trước dễ để request khác nạp lại bản cũ.

## Vì sao vẫn nên đặt TTL dù đã xóa key khi ghi?
- [x] Làm lưới an toàn khi xóa bị lỡ hoặc đua
- [ ] Vì Redis không cho key thiếu TTL
- [ ] Để tăng tốc lệnh đọc của Redis
- [ ] Để database tự đồng bộ với cache
> TTL giới hạn thời gian dữ liệu sai tồn tại.

## Version key giúp gì cho cache danh sách?
- [x] Đổi version là bỏ qua loạt key cũ
- [ ] Tự sắp xếp lại phần tử trong list
- [ ] Nén danh sách trước khi lưu
- [ ] Đảm bảo hit ratio luôn đạt 100%
> Khỏi phải tìm và xóa từng key danh sách.

## Cache stampede xảy ra khi nào?
- [x] Key nóng hết hạn và nhiều request cùng miss
- [ ] Redis đầy bộ nhớ nên từ chối mọi lệnh ghi key mới vào cache
- [ ] Nhiều key lạ chưa từng được đọc
- [ ] Client đọc một key quá lớn
> Tất cả cùng đổ vào DB.

## Jitter cho TTL nghĩa là gì?
- [x] Cộng thêm khoảng ngẫu nhiên vào TTL
- [ ] Đặt TTL bằng nhau cho mọi key
- [ ] Tăng TTL mỗi lần key bị đọc
- [ ] Bỏ TTL với các key nóng
> Tránh nhiều key hết hạn cùng lúc.

## Single-flight làm gì?
- [x] Chỉ một request nạp lại, số còn lại chờ
- [ ] Mỗi request tự nạp một bản riêng
- [ ] Từ chối mọi request khi cache miss
- [ ] Chạy truy vấn trên hai database
> Giảm tải DB khi key nóng hết hạn.

## Vượt giới hạn rate limit nên trả mã nào?
- [x] 429 kèm Retry-After
- [ ] 500 kèm stack trace
- [ ] 401 kèm Location
- [ ] 204 không có body
> 429 Too Many Requests là lỗi phía client.

## Thuật toán nào cho phép bùng nổ ngắn nhưng giữ tốc độ trung bình?
- [x] Token bucket
- [ ] Fixed window
- [ ] Round robin
- [ ] Binary search
> Token tích lũy được dùng cho đợt request dồn.

## Nhược điểm của fixed window là gì?
- [x] Có thể dồn gấp đôi quanh ranh giới cửa sổ
- [ ] Không đếm được request theo user
- [ ] Phải lưu thời điểm của từng request
- [ ] Không trả được header Retry-After
> Cuối cửa sổ này và đầu cửa sổ sau đều được phép.

## API chạy nhiều instance thì bộ đếm rate limit nên đặt ở đâu?
- [x] Kho chung như Redis
- [ ] RAM riêng từng instance
- [ ] Cookie của trình duyệt
- [ ] File log trên đĩa
> Đếm riêng thì giới hạn thực bị nhân theo số instance.

## Lỗi nào đáng retry?
- [x] 503 tạm thời
- [ ] 400 dữ liệu sai
- [ ] 404 không tồn tại
- [ ] 409 xung đột nghiệp vụ
> Chỉ lỗi thoáng qua mới có cơ hội thành công khi thử lại.

## Exponential backoff là gì?
- [x] Thời gian chờ tăng dần theo cấp số nhân
- [ ] Retry ngay lập tức nhiều lần liên tiếp mà không hề chờ
- [ ] Chờ cố định một giây mỗi lần
- [ ] Giảm dần thời gian chờ mỗi lần
> Cho phía bị gọi thời gian hồi phục.

## Ba tầng đều retry 3 lần (mỗi tầng tối đa 3 lần gọi) thì tầng cuối có thể nhận bao nhiêu lần gọi?
- [x] 27
- [ ] 9
- [ ] 3
- [ ] 6
> Retry nhân nhau qua các tầng: 3 x 3 x 3.

## Hit ratio thấp cho thấy điều gì?
- [x] Cache tốn công mà ít mang lại lợi ích
- [ ] Database đang bị hỏng index nên cache không nạp được dữ liệu
- [ ] TTL đang được đặt hoàn hảo
- [ ] Redis đang hết kết nối mạng
> Xem lại key, TTL hoặc bỏ cache.

## Timeout của cuộc gọi ra ngoài nên đặt thế nào so với timeout của người gọi mình?
- [x] Nhỏ hơn
- [ ] Lớn hơn nhiều
- [ ] Vô hạn
- [ ] Bằng không
> Để còn thời gian xử lý lỗi và trả lời trước khi bị bỏ.
