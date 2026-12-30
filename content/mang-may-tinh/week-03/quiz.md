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
