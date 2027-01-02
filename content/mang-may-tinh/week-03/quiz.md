---
title: Test tuần 3: DNS, TLS và HTTP
---

## "DNS cần 48 giờ để lan truyền" thực chất là gì?
- [x] Các bản cache cũ hết hạn dần theo TTL
- [ ] Root server đẩy bản mới tới các nước
- [ ] Nhà đăng ký duyệt thay đổi trong 48 giờ
- [ ] Authoritative chờ 48 giờ rồi mới trả bản mới
> Hạ TTL trước khi đổi để rút ngắn thời gian này.

## CNAME không đặt được ở đâu?
- [x] Ở tên gốc của vùng, ví dụ cathub.vn
- [ ] Ở tên miền con như `www`
- [ ] Trỏ tới tên của nhà cung cấp khác
- [ ] Trong vùng có bật DNSSEC
> Tên gốc phải có SOA và NS, mà CNAME không đi cùng bản ghi khác.

## Trình duyệt vào được nhưng curl báo unable to get local issuer certificate. Nghi gì?
- [x] Server không gửi chứng chỉ trung gian
- [ ] Chứng chỉ server đã hết hạn
- [ ] Tên miền không khớp chứng chỉ
- [ ] curl không gửi SNI khi nối
> Trình duyệt có thể tự tìm mắt xích thiếu, curl thì không.

## Forward secrecy đảm bảo điều gì?
- [x] Lộ khóa riêng sau này không giải mã được lưu lượng cũ
- [ ] Server không cần giữ khóa riêng
- [ ] Chứng chỉ tự được thay khi lộ khóa
- [ ] Kẻ lấy được khóa riêng cũng không giả được server
> Khóa trao đổi được tạo mới cho mỗi phiên và bị xóa.

## Thời gian chờ rảnh của ứng dụng so với load balancer nên thế nào?
- [x] Ứng dụng dài hơn load balancer
- [ ] Ứng dụng ngắn hơn load balancer
- [ ] Hai bên bằng đúng nhau
- [ ] Không liên quan vì mỗi bên tự quản
> Nếu ứng dụng đóng trước sẽ sinh 502 rải rác.

## 504 từ proxy nghĩa là gì?
- [x] Upstream không trả lời kịp thời gian
- [ ] Upstream từ chối hoặc đóng kết nối
- [ ] Proxy đang hết kết nối cho phép
- [ ] Client gửi request quá chậm
> Tìm chỗ chậm; 502 mới là cắt kết nối hoặc trả lời sai. Upstream đóng kết nối thường ra 502.

## gRPC qua load balancer L4 dễ gặp vấn đề gì?
- [x] Mọi request dồn vào một server vì dùng một kết nối dài
- [ ] Mất header khi đi qua L4 nên request lỗi
- [ ] L4 không chuyển được HTTP/2 nên phải hạ về HTTP/1.1
- [ ] L4 cắt mỗi stream sang một server khác
> Cần chia tải ở tầng 7 hoặc ở client.

## Đẩy tiến độ một chiều từ server cho trình duyệt, lựa chọn gọn nhất?
- [x] SSE
- [ ] WebSocket
- [ ] Polling mỗi 100 ms
- [ ] gRPC-Web hai chiều
> SSE là HTTP thường và tự nối lại.

## Máy chủ nào đi hỏi root, `.vn` rồi máy chủ của tên miền thay cho bạn?
- [x] Recursive resolver
- [ ] Authoritative server
- [ ] Máy chủ TLD
- [ ] Stub resolver trên máy bạn

> Stub chỉ hỏi resolver.

## Muốn chuyển 10% người dùng sang bản mới bằng DNS. Dùng gì và hạn chế?
- [x] Theo trọng số, đổi chậm do cache
- [ ] Theo độ trễ, và chia chính xác từng request
- [ ] Failover, chỉ đổi khi máy cũ hỏng
- [ ] Round robin, chia đúng 10% ngay lập tức

> Tỉ lệ thực tế chỉ xấp xỉ.

## `*.cathub.vn` có dùng được cho `cathub.vn` không?
- [x] Không, phải thêm tên gốc vào SAN
- [ ] Có, wildcard bao cả tên gốc
- [ ] Có, nếu cả hai trỏ cùng IP
- [ ] Không, phải dùng chứng chỉ EV

> Wildcard chỉ khớp một nhãn.

## Máy ảo đồng hồ sai lệch nhiều năm, gọi HTTPS sẽ thế nào?
- [x] Chứng chỉ bị coi là hết hạn hoặc chưa hiệu lực
- [ ] Vẫn bình thường vì TLS không xét giờ
- [ ] Kết nối được nhưng không mã hóa
- [ ] Bị từ chối vì khóa phiên sinh theo giờ

> Kiểm tra hạn dựa vào giờ của máy.

## DoH bảo vệ đoạn nào?
- [x] Từ máy bạn tới resolver
- [ ] Từ resolver tới máy chủ gốc
- [ ] Từ máy bạn tới web server
- [ ] Toàn bộ đường đi, kể cả IP đích

> Không thay cho TLS tới trang.

## Proxy và server hiểu khác nhau về độ dài thân request dẫn tới?
- [x] Request smuggling
- [ ] Subdomain takeover
- [ ] Cache poisoning của DNS
- [ ] SYN flood

> Từ chối request có cả hai header độ dài.

## 502 rải rác lúc ít tải, ứng dụng Node.js đứng sau ALB. Sửa?
- [x] Tăng thời gian rảnh của Node quá 60 giây
- [ ] Giảm thời gian rảnh của Node còn 1 giây
- [ ] Tăng thời gian chờ upstream của ALB
- [ ] Thêm bản sao Node để chia tải

> Ứng dụng phải đóng sau load balancer.

## HTTP/2 làm mẹo chia ảnh ra nhiều tên miền thành?
- [x] Có hại vì tốn thêm kết nối
- [ ] Cần thiết hơn vì một kết nối quá chậm
- [ ] Không ảnh hưởng gì tới hiệu năng
- [ ] Bắt buộc để multiplexing hoạt động

> Một kết nối đã chạy song song được.

## WebSocket không bị CORS chặn nên phải làm gì?
- [x] Server tự kiểm tra `Origin`
- [ ] Bật header CORS cho endpoint
- [ ] Chỉ cho phép `wss`
- [ ] Kiểm `User-Agent` của client

> Chống cross-site WebSocket hijacking.

## Deploy xong, hàng nghìn client nối lại cùng lúc làm server sập. Chữa?
- [x] Chờ ngẫu nhiên, tăng dần trước khi nối
- [ ] Tăng timeout bắt tay của server
- [ ] Cho client nối lại ngay, không chờ
- [ ] Đặt cùng một khoảng chờ cố định cho mọi client

> Tránh đàn gia súc chạy cùng lúc.

## Kẻ tấn công biết IP máy gốc sau CDN thì sao?
- [x] Đi vòng qua CDN và WAF
- [ ] Đọc được khóa riêng của chứng chỉ
- [ ] Đổi được bản ghi DNS của tên miền
- [ ] Xóa được cache đang nằm trên CDN

> Chỉ cho dải IP của CDN vào gốc.

## Trước khi chuyển máy chủ, TTL đang 1 ngày. Hạ TTL khi nào?
- [x] Ít nhất 1 ngày trước khi đổi
- [ ] Ngay lúc đổi máy chủ
- [ ] Một giờ trước khi đổi
- [ ] Sau khi đổi một ngày

> Bản cache cũ phải hết hạn trước.

## Đổi bản ghi DNS xong tắt ngay máy cũ. Vì sao vẫn có người lỗi sau khi TTL đã hết?
- [x] Có client và ứng dụng giữ IP cũ lâu hơn TTL
- [ ] Máy chủ gốc còn trả IP cũ thêm một ngày
- [ ] Trình duyệt bắt buộc cache DNS đúng 48 giờ
- [ ] TTL chỉ bắt đầu đếm khi máy cũ đã tắt
> Kết nối đang dùng lại và một số runtime không hỏi lại DNS. Nên theo dõi lưu lượng rồi mới tắt.

## HTTPS tới IP đúng nhưng server trả chứng chỉ của trang khác. Thiếu gì trong request?
- [x] SNI mang tên miền cần vào
- [ ] Header `X-Forwarded-For`
- [ ] Bản ghi CAA cho tên miền
- [ ] ALPN chọn đúng phiên bản
> Nhiều trang chung IP dựa vào SNI để chọn chứng chỉ, trước khi có header HTTP nào.

## Server trả 504 đúng 2 giây, trong khi việc cần 5 giây. Hướng sửa hợp lý nhất?
- [x] Trả 202 rồi xử lý nền và cho hỏi tiến độ
- [ ] Đổi mã 504 thành 200 kèm thông báo chờ
- [ ] Tăng số máy proxy đứng phía trước ứng dụng
- [ ] Bật HTTP/2 giữa trình duyệt và proxy
> Việc dài không nên giữ request. Thêm proxy không làm việc đó nhanh hơn.

## Host upstream bị tắt hẳn thì request treo lâu, còn tiến trình tắt thì 502 ngay. Vì sao?
- [x] Không máy nào gửi RST khi host đã biến mất
- [ ] nginx chỉ phát hiện lỗi tiến trình, không phát hiện host
- [ ] Tiến trình tắt để lại cache còn host thì không
- [ ] Host tắt làm DNS trả lỗi sau một vòng TTL
> Cổng đóng trên máy còn sống trả RST. Máy chết thì SYN rơi vào im lặng tới hết `proxy_connect_timeout`.

## `dig +trace` hỏi lần lượt root, `.com` rồi máy chủ của tên miền. Mỗi bước đầu trả gì?
- [x] Danh sách máy chủ phụ trách cấp kế tiếp
- [ ] Địa chỉ IP cuối cùng của tên được hỏi
- [ ] Bản cache mà resolver của bạn đang giữ
- [ ] Chứng chỉ chứng minh quyền sở hữu tên
> Root và TLD chỉ chuyển tiếp quyền bằng bản ghi NS; câu trả lời gốc ở máy chủ của tên miền.

## Trang HTTPS gọi `ws://` tới server của mình bị trình duyệt chặn. Sửa?
- [x] Phục vụ WebSocket qua `wss://`
- [ ] Thêm header CORS ở bước bắt tay
- [ ] Đổi sang cổng 80 cho server
- [ ] Bật nhịp tim cho kết nối đó
> Trang bảo mật không được mở kênh không mã hóa. WebSocket không dùng CORS.

## Bật HSTS `includeSubDomains` khi một tên miền con nội bộ chỉ có HTTP. Hậu quả?
- [x] Người đã ghé trang chính không vào được tên đó
- [ ] Tên miền con tự được cấp chứng chỉ miễn phí
- [ ] Chỉ tên miền chính bị buộc dùng HTTPS thôi
- [ ] Trình duyệt cảnh báo nhưng cho bỏ qua dễ dàng
> Trình duyệt tự đổi sang HTTPS và không cho bỏ qua lỗi chứng chỉ.

## Gọi gRPC qua L4 chỉ một server bận. Vì sao thêm server không giúp?
- [x] Kết nối dài đã gắn với một server từ đầu
- [ ] L4 chỉ cho phép khai báo tối đa hai server
- [ ] HTTP/2 cấm nhiều server cùng một tên miền
- [ ] Protobuf buộc các request về cùng một máy
> L4 chia theo kết nối, không theo request bên trong.

## Đổi nhà cung cấp DNS: thứ tự an toàn nhất?
- [x] Dựng đủ bản ghi ở nơi mới rồi mới đổi NS
- [ ] Đổi NS trước rồi tạo dần các bản ghi sau
- [ ] Xóa vùng cũ trước để khỏi trả lời trùng
- [ ] Tăng TTL thật cao ngay trước khi đổi NS
> Trong lúc chuyển, cả hai nơi đều có thể được hỏi nên phải trả giống nhau.

## TLS xác thực server nhưng server muốn biết service nào đang gọi. Dùng?
- [x] mTLS với chứng chỉ phía client
- [ ] SNI mang theo tên của service đang gọi
- [ ] ALPN khai báo mã của client
- [ ] HSTS kèm danh sách cho phép
> SNI và ALPN do client tự khai, không chứng minh danh tính.

## Response tải tệp bị cụt mà không lỗi nào. Nghi gì đầu tiên?
- [x] `Content-Length` nhỏ hơn thân thật
- [ ] Bản ghi DNS trỏ sang nhầm máy chủ
- [ ] Chứng chỉ thiếu chuỗi trung gian
- [ ] Server không hỗ trợ giao thức HTTP/2
> Client đọc đủ số byte đã khai rồi coi là xong.

## SSE qua proxy có `proxy_read_timeout` 60 giây, sự kiện đến mỗi 5 phút. Sửa gọn nhất?
- [x] Gửi dòng chú thích giữ nhịp dưới 60 giây
- [ ] Chuyển sang gửi mỗi sự kiện thành một email cho người dùng
- [ ] Bật gom đệm để proxy giữ hộ sự kiện
- [ ] Đóng kết nối ngay sau khi mở nó ra
> Dòng bắt đầu bằng `:` bị client bỏ qua nhưng giữ kết nối sống.

## `dig` ra `NXDOMAIN` ngay sau khi bạn vừa tạo bản ghi, máy chủ gốc đã trả đúng. Vì sao?
- [x] Kết quả "không tồn tại" cũ còn trong cache
- [ ] Bản ghi mới tạo chỉ có hiệu lực từ lúc nửa đêm theo giờ UTC
- [ ] DNSSEC bắt buộc chờ một ngày mới ký
- [ ] `dig` luôn đọc `/etc/hosts` trước DNS
> Negative cache sống theo giá trị trong SOA.

## Điều gì ở HTTP/3 giúp khi điện thoại chuyển từ Wi-Fi sang 4G?
- [x] Kết nối QUIC nhận diện bằng mã, không bằng IP
- [ ] Server tự dò ra địa chỉ mới của điện thoại rồi gọi ngược
- [ ] TCP được giữ nguyên qua hai mạng khác nhau
- [ ] DNS trả ngay một bản ghi mới cho điện thoại
> Connection ID cho phép di chuyển kết nối mà không bắt tay lại từ đầu.

## Vì sao ghim chứng chỉ trong app di động là rủi ro khi gia hạn?
- [x] App cũ từ chối chứng chỉ mới hợp lệ
- [ ] Chứng chỉ ghim không bao giờ hết hạn
- [ ] Server không thể cấp thêm chứng chỉ nào
- [ ] App bỏ qua mọi lỗi chứng chỉ khác nữa
> Đổi khóa mà chưa cập nhật app thì người dùng bị khóa ngoài; cần ghim khóa dự phòng.

## Một tên miền phục vụ web và API khác origin. Trình duyệt gửi `OPTIONS` trước `PUT` để làm gì?
- [x] Hỏi server có cho phép request chéo nguồn không
- [ ] Đo độ trễ của đường truyền trước khi gửi dữ liệu thật đi
- [ ] Mở sẵn một kết nối TCP dự phòng thứ hai
- [ ] Kiểm chứng chỉ của API còn hạn hay không
> Đó là preflight của CORS. Thiếu header cho phép thì trình duyệt không gửi `PUT`.
