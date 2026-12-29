---
title: Test tuần 4: Hệ điều hành, mạng, cache và bảo mật
---

## count++ từ nhiều luồng ra kết quả sai vì sao?
- [x] Nó gồm đọc, cộng, ghi nên các luồng chen vào giữa được
- [ ] Các luồng đọc giá trị cũ trong cache CPU vì thiếu `volatile`
- [ ] Trình biên dịch đảo thứ tự các phép cộng giữa các luồng
- [ ] Kiểu `int` ghi làm hai nửa nên các luồng thấy số dở dang
> Ghi `int` là nguyên tử, và thêm `volatile` vẫn sai vì ba bước vẫn rời nhau. Dùng `Interlocked.Increment` hoặc `lock`.

## Ứng dụng chạy 3 máy, dùng lock của C# để tránh gửi email trùng. Kết quả?
- [x] Không hiệu quả vì lock chỉ có tác dụng trong một tiến trình
- [ ] Hiệu quả nếu đối tượng khóa là `static readonly` trong ứng dụng
- [ ] Hiệu quả nhưng chậm, vì ba máy phải chờ nhau giữ khóa
- [ ] Không hiệu quả vì `lock` không dùng được với việc gửi email
> Cần khóa ở nơi dùng chung như database hoặc Redis. `static` cũng chỉ dùng chung trong một tiến trình.

## CORS là cơ chế do ai thực thi?
- [x] Trình duyệt
- [ ] Máy chủ API
- [ ] Proxy ngược
- [ ] Máy chủ DNS
> Máy chủ chỉ gửi header cho phép, trình duyệt mới là bên chặn. curl và lời gọi giữa các server không bị ảnh hưởng.

## HTTP/3 chạy trên giao thức nào?
- [x] QUIC, dựa trên UDP
- [ ] TCP với TLS 1.3
- [ ] SCTP, dựa trên IP
- [ ] TCP với nhiều kết nối
> QUIC tự lo từng luồng riêng, nhờ vậy mất một gói không chặn các luồng khác như HTTP/2 trên TCP.

## Trong cache-aside, khi cập nhật dữ liệu nên làm gì với cache?
- [x] Ghi database rồi xóa khóa trong cache
- [ ] Xóa khóa trong cache rồi ghi database
- [ ] Ghi vào cache, cache tự ghi xuống database
- [ ] Ghi database rồi ghi đè giá trị mới vào cache
> Lần đọc sau sẽ nạp lại; TTL là lưới an toàn. Xóa trước thì lần đọc chen giữa nạp lại giá trị cũ; để cache tự ghi là write-through.

## Transactional outbox giải quyết vấn đề gì?
- [x] Lưu database thành công nhưng gửi thông điệp thất bại
- [ ] Bên nhận xử lý trùng khi thông điệp được giao hai lần
- [ ] Thông điệp tới bên nhận không theo đúng thứ tự gửi
- [ ] Bên nhận xử lý chậm hơn bên gửi nên hàng đợi dài
> Thông điệp được ghi cùng transaction rồi gửi sau. Outbox vẫn có thể gửi trùng, nên bên nhận phải idempotent.

## Vì sao không dùng SHA-256 trần để băm mật khẩu?
- [x] Quá nhanh nên kẻ tấn công thử được rất nhiều mật khẩu
- [ ] Hai mật khẩu khác nhau dễ cho ra cùng một mã băm
- [ ] Ai biết thuật toán đều giải ngược được mã băm
- [ ] Kết quả cố định 256 bit nên lộ độ dài mật khẩu
> Cần thuật toán chậm có chủ đích và salt riêng cho từng người. Không ai phải giải ngược hay tìm va chạm, chỉ cần đoán nhanh.

## Đổi id trên URL và xem được đơn hàng của người khác là lỗi gì?
- [x] IDOR, thiếu kiểm tra quyền sở hữu
- [ ] CSRF, thiếu token chống giả mạo
- [ ] Mass assignment, nhận thừa trường
- [ ] Broken authentication, phiên bị lộ
> Đăng nhập chưa đủ; phải kiểm tra tài nguyên thuộc về ai. Phiên ở đây hoàn toàn hợp lệ.

## Muốn giới hạn 10 việc gọi API chạy cùng lúc trong mã async. Dùng?
- [x] `SemaphoreSlim`
- [ ] `lock` với bộ đếm
- [ ] `Parallel.ForEach`
- [ ] `ReaderWriterLockSlim`
> `SemaphoreSlim` có `WaitAsync`. `lock` không chứa được `await`; `Parallel.ForEach` không chờ mã async, bản dùng được là `Parallel.ForEachAsync`.

## Phá điều kiện nào dễ nhất trong thực tế để tránh deadlock?
- [x] Chờ vòng, bằng thứ tự khóa
- [ ] Loại trừ lẫn nhau, bằng khóa đọc
- [ ] Giữ và chờ, bằng cách xin khóa dần
- [ ] Không giành lại, bằng cách tăng timeout
> Khóa theo một thứ tự cố định là đủ. Xin khóa dần chính là giữ và chờ, còn tăng timeout chỉ khiến kẹt lâu hơn.

## Chỉ cần tăng một bộ đếm dùng chung. Gọn nhất?
- [x] `Interlocked.Increment`
- [ ] `lock` quanh `count++`
- [ ] Biến `volatile` với `count++`
- [ ] `ConcurrentBag` rồi đếm
> Một phép nguyên tử. `lock` cũng đúng nhưng nặng hơn; `volatile` thì vẫn sai.

## Request treo, `curl` cho thấy `time_connect` lớn. Nghi phần nào?
- [x] Mạng hoặc máy chủ chưa nhận kết nối
- [ ] Tra DNS lâu trước khi có địa chỉ
- [ ] Ứng dụng xử lý lâu trước byte đầu
- [ ] Bắt tay TLS lâu vì chuỗi chứng chỉ
> `time_connect` là mốc bắt tay TCP xong. DNS xem ở `time_namelookup`, TLS ở `time_appconnect`, ứng dụng ở `time_starttransfer`; nhớ trừ mốc trước.

## HTTP/2 cải thiện gì so với HTTP/1.1?
- [x] Nhiều request trên một kết nối
- [ ] Bắt tay kết nối ngắn hơn một vòng
- [ ] Mất gói không chặn luồng khác
- [ ] Kết nối giữ được khi đổi mạng
> HTTP/2 vẫn chạy trên TCP nên mất gói vẫn chặn mọi luồng. Ba lợi ích kia thuộc về HTTP/3 với QUIC.

## Số dư dùng để quyết định trừ tiền có nên đọc từ cache?
- [x] Không, cần đúng tuyệt đối
- [ ] Có, nếu xóa cache sau mỗi lần ghi
- [ ] Có, nếu TTL chỉ vài giây
- [ ] Không, vì cache chậm hơn database
> Cache nhanh hơn, nhưng luôn có khoảng trễ dù ngắn. Trừ tiền thì đọc từ nguồn trong transaction.

## Người dùng hỏi mãi id không tồn tại làm database tải cao. Sửa?
- [x] Cache cả kết quả không có
- [ ] Khóa để chỉ một request được nạp
- [ ] Cộng ngẫu nhiên vào TTL
- [ ] Nạp sẵn dữ liệu nóng lúc khởi động
> Đó là cache penetration. Khóa và TTL ngẫu nhiên chữa khóa nóng hết hạn và nhiều khóa cùng hết hạn, còn ở đây không có gì để lưu.

## Nhiều khóa hết hạn cùng một lúc. Cách phòng?
- [x] Cộng ngẫu nhiên vào TTL
- [ ] Lưu cả kết quả rỗng
- [ ] Tăng TTL lên gấp đôi
- [ ] Xóa khóa khi ghi
> Rải thời điểm hết hạn. TTL dài gấp đôi thì chúng vẫn hết hạn cùng lúc, chỉ muộn hơn.

## Thử lại nhiều client cùng lúc nên thêm gì ngoài chờ lâu dần?
- [x] Phần trễ ngẫu nhiên
- [ ] Hệ số nhân lớn hơn
- [ ] Idempotency key
- [ ] Giới hạn số lần thử
> Không có phần ngẫu nhiên thì mọi client vẫn chờ cùng một dãy thời gian. Khóa idempotency và giới hạn lần thử cần có, nhưng không phá được cùng nhịp.

## Thông điệp lỗi mãi làm tắc hàng đợi. Xử lý?
- [x] Đưa vào dead-letter queue
- [ ] Trả về cuối hàng đợi
- [ ] Tăng thời gian khóa thông điệp
- [ ] Xác nhận rồi ghi log
> Kèm cảnh báo và cách xử lại. Trả về cuối hàng thì nó quay lại mãi; chỉ ghi log thì mất thông điệp gốc.

## Cần nhiều nhóm đọc lại cùng luồng sự kiện đã xử lý. Hợp hơn?
- [x] Kafka
- [ ] RabbitMQ với nhiều queue
- [ ] Redis Pub/Sub
- [ ] Amazon SQS FIFO
> Kafka là nhật ký giữ theo thời hạn nên đọc lại được. Hàng đợi thường xóa thông điệp sau khi xử lý; Pub/Sub không lưu gì.

## OpenID Connect thêm gì so với OAuth 2.0?
- [x] Xác thực danh tính người dùng
- [ ] Cấp quyền gọi API thay người dùng
- [ ] Làm mới token khi hết hạn
- [ ] Giới hạn quyền bằng scope
> Nó thêm ID token cho biết người dùng là ai. Ba điều kia đã có sẵn trong OAuth 2.0.

## `ConcurrentDictionary`: `if (!d.ContainsKey(k)) d[k] = Create();` với nhiều luồng. Vấn đề?
- [x] Hai luồng có thể cùng tạo và ghi đè nhau
- [ ] `ContainsKey` không an toàn đa luồng
- [ ] Từ điển ném lỗi khi khóa đã tồn tại
- [ ] Không vấn đề gì, vì từ điển tự khóa
> Từng thao tác an toàn nhưng **chuỗi** hai thao tác thì không. Dùng `GetOrAdd`; hàm tạo vẫn có thể chạy hơn một lần.

## Ứng dụng nhiều máy dùng khóa Redis có hạn 10 giây, việc kéo dài 15 giây. Chuyện gì có thể xảy ra?
- [x] Máy thứ hai lấy được khóa khi việc chưa xong
- [ ] Redis tự gia hạn cho tới khi việc xong
- [ ] Máy đầu bị dừng ngay ở giây thứ 10
- [ ] Khóa giữ mãi vì chủ chưa trả lại
> Hết hạn là khóa tự mất, máy đầu không hề biết. Cần gia hạn định kỳ, và nơi ghi nên kiểm tra số thứ tự khóa (fencing token).

## Ứng dụng chạy sau reverse proxy, log thấy mọi request đến từ cùng một IP. Sửa thế nào?
- [x] Đọc `X-Forwarded-For` từ proxy tin cậy
- [ ] Đọc `X-Forwarded-For` từ bất kỳ ai gửi
- [ ] Tắt keep-alive giữa proxy và ứng dụng
- [ ] Yêu cầu trình duyệt gửi IP trong thân
> Header này ai cũng tự đặt được, nên chỉ tin khi request đến từ proxy của mình. ASP.NET Core có `UseForwardedHeaders`.

## Phản hồi chứa dữ liệu riêng đi qua CDN. Header nào ngăn CDN lưu lại?
- [x] `Cache-Control: private, no-store`
- [ ] `Cache-Control: public, max-age=0`
- [ ] `Content-Type: application/json`
- [ ] `Strict-Transport-Security: max-age=1`
> `private` cấm cache dùng chung, `no-store` cấm lưu hẳn. `public` cho phép CDN giữ bản sao, dù phải hỏi lại trước khi dùng.

## Tiến trình outbox gửi thông điệp xong thì sập trước khi đánh dấu "đã gửi". Kết quả?
- [x] Thông điệp được gửi thêm lần nữa
- [ ] Thông điệp bị mất vĩnh viễn
- [ ] Transaction của đơn hàng bị hủy
- [ ] Thông điệp kẹt lại, không gửi nữa
> Khởi động lại, nó thấy dòng chưa đánh dấu nên gửi tiếp. Outbox bảo đảm không mất, không bảo đảm không trùng.

## Hàng đợi dồn ứ, tăng consumer từ 4 lên 20 mà tốc độ không tăng. Nghi điều gì trước?
- [x] Điểm nghẽn nằm ở database phía sau
- [ ] Bên gửi đang gửi quá chậm
- [ ] Thông điệp quá nhỏ để chia đều
- [ ] Hàng đợi chỉ cho một bên đọc
> Thêm người làm không ích gì khi tất cả chờ cùng một chỗ, có khi còn chậm thêm vì tranh khóa. Đo thời gian từng bước trước khi thêm máy.

## Người dùng tải lên tệp `../../app/config.json`. Phòng thế nào là chắc nhất?
- [x] Tự sinh tên tệp mới ở server
- [ ] Xóa chuỗi `../` một lần trong tên
- [ ] Chỉ kiểm tra đuôi tệp ở trình duyệt
- [ ] Giới hạn dung lượng của mỗi tệp
> Xóa một lần thì `....//` lại thành `../`. Tên gốc chỉ nên lưu trong database để hiển thị.

## JWT của ứng dụng A được gửi sang API của ứng dụng B, cùng nơi cấp. B phải kiểm tra gì để từ chối?
- [x] `aud` có phải là B không
- [ ] `exp` đã quá hạn chưa
- [ ] `iss` có đúng nơi cấp không
- [ ] Chữ ký có hợp lệ không
> Token vẫn còn hạn, đúng nơi cấp và chữ ký hợp lệ. Chỉ `aud` cho biết nó được cấp để dùng ở đâu.
