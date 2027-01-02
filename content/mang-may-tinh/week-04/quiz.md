---
title: Test tuần 4: Mạng trong hệ thống thật
---

## Load balancer least connections gặp vấn đề gì với máy lỗi nhanh?
- [x] Máy đó luôn rảnh nên hút nhiều request và trả lỗi hàng loạt
- [ ] Máy đó giữ nhiều kết nối nhất nên các máy khác phải gánh toàn bộ tải
- [ ] Máy đó bị loại ngay nên cụm thiếu máy để phục vụ
- [ ] Request bị chia đều nên lỗi trải ra mọi người dùng như nhau
> Cần tự loại máy có tỉ lệ lỗi cao.

## Thêm một máy vào cụm 4 máy dùng hash % N thì khoảng bao nhiêu khóa đổi chỗ?
- [x] 80%
- [ ] 25%
- [ ] 20%
- [ ] 50%
> Consistent hashing chỉ đổi khoảng 20%. Chỉ khóa có `hash % 4` bằng `hash % 5` mới ở yên, khoảng 20%.

## NACL khác security group ở điểm nào?
- [x] Không nhớ trạng thái nên phải mở cả chiều về
- [ ] Chỉ có luật cho phép, không có luật từ chối
- [ ] Gắn vào từng máy thay vì subnet
- [ ] Nhớ trạng thái nên chỉ cần mở chiều vào
> Quên dải cổng tạm ở chiều ra là lỗi kinh điển.

## Vì sao nên giới hạn cả chiều ra của máy chủ?
- [x] Máy bị chiếm khó tải mã độc và gửi dữ liệu ra ngoài
- [ ] Để giảm lượng request đi vào từ Internet
- [ ] Để kẻ ngoài không dò được cổng đang mở trên máy
- [ ] Để chống SYN flood làm đầy hàng đợi kết nối
> Nó cũng hạn chế tác hại của SSRF.

## Trong container, localhost trỏ tới đâu?
- [x] Chính container đó
- [ ] Máy chủ vật lý đang chạy Docker
- [ ] Gateway của mạng bridge
- [ ] Container database trong cùng Compose
> Gọi container khác bằng tên service và cổng bên trong.

## Service Kubernetes không có endpoint nào. Nghi gì trước?
- [x] Selector không khớp nhãn hoặc pod chưa Ready
- [ ] Service chưa mở NodePort ra ngoài
- [ ] CoreDNS chưa tạo bản ghi cho Service
- [ ] Ingress controller chưa được cài trong cụm
> Chỉ pod khớp nhãn và sẵn sàng mới được đưa vào.

## Trang có 50 truy vấn tuần tự, ứng dụng và database cách nhau 40 ms. Riêng mạng mất bao lâu?
- [x] 2 giây
- [ ] 40 ms
- [ ] 200 ms
- [ ] 4 giây
> 50 × 40 ms; đặt cùng AZ hoặc gộp truy vấn.

## Nâng băng thông từ 100 Mbps lên 1 Gbps giúp gì cho request 2 KB tới server cách 200 ms?
- [x] Gần như không giúp gì
- [ ] Nhanh hơn khoảng mười lần
- [ ] Giảm được một nửa thời gian
- [ ] Bỏ được thời gian bắt tay TLS
> Request nhỏ bị quyết định bởi độ trễ, không phải băng thông.

## Cần chuyển theo giao thức TCP bất kỳ với độ trễ thấp nhất. Chọn?
- [x] Load balancer L4
- [ ] Load balancer L7
- [ ] API gateway
- [ ] DNS round robin

> Không cần hiểu nội dung.

## Máy lỗi trả về trong 1 ms hút hết request dưới least connections. Phòng?
- [x] Tự loại máy có tỉ lệ lỗi cao
- [ ] Đổi sang round robin có trọng số tĩnh
- [ ] Tăng thời gian chờ của request
- [ ] Bật sticky session theo cookie

> Outlier detection.

## Phát hành trên Kubernetes luôn có vài 502. Thêm gì?
- [x] `preStop` chờ vài giây rồi mới tắt
- [ ] `terminationGracePeriodSeconds` bằng 0
- [ ] Liveness probe kiểm tra database
- [ ] Tăng `replicas` lên gấp đôi

> Chờ load balancer cập nhật danh sách. Pod tắt trước khi mọi nơi kịp bỏ nó khỏi danh sách.

## Trên security group, nên khai nguồn của database thế nào?
- [x] Security group của ứng dụng
- [ ] Dải IP của toàn VPC
- [ ] IP công khai của load balancer
- [ ] `0.0.0.0/0` và cổng lạ

> Máy thêm bớt mà luật không đổi.

## Trong mạng nội bộ, chọn REJECT thay DROP được gì?
- [x] Phía gọi biết lỗi ngay, dễ gỡ
- [ ] Giấu được cổng khỏi máy quét
- [ ] Máy gửi đỡ tốn băng thông vì không nhận trả lời
- [ ] Kết nối được giữ để thử lại sau

> DROP khiến phía gọi chờ hết giờ.

## Zero trust thay đổi giả định nào?
- [x] Ở trong mạng không còn mặc nhiên được tin
- [ ] Mã hóa không còn cần trong nội bộ
- [ ] VPN đủ để cấp mọi quyền
- [ ] Tường lửa biên là lớp duy nhất cần giữ

> Mỗi yêu cầu phải chứng minh.

## `-p 127.0.0.1:5432:5432` có tác dụng gì?
- [x] Chỉ máy chủ đó gọi được cổng
- [ ] Container chỉ gọi được chính nó
- [ ] Cổng mở cho mọi máy trong mạng LAN
- [ ] Database chỉ nhận kết nối không cần mật khẩu

> Không mở ra mạng ngoài.

## Client cần tự chọn pod để cân tải gRPC. Dùng loại Service nào?
- [x] Headless
- [ ] ClusterIP
- [ ] NodePort
- [ ] LoadBalancer

> DNS trả thẳng IP các pod.

## Siết egress xong pod không gọi được tên nào. Mở gì?
- [x] DNS, cổng 53 cả UDP lẫn TCP
- [ ] HTTPS, cổng 443 TCP
- [ ] ICMP tới node
- [ ] Cổng tạm chiều vào

> Không phân giải được thì mọi thứ hỏng.

## Cửa sổ 64 KB, RTT 100 ms. Tốc độ tối đa một kết nối khoảng?
- [x] 5 Mbps
- [ ] 640 Mbps
- [ ] 64 Mbps
- [ ] 500 Kbps

> 65.536 byte chia 0,1 giây, nhân 8.

## 20 dịch vụ gọi song song, mỗi cái chậm với xác suất 1%. Request chậm khoảng?
- [x] 18%
- [ ] 1%
- [ ] 5%
- [ ] 20%

> 1 − 0,99 mũ 20. Một trừ 0,99 mũ 20 là khoảng 18%, không cộng thẳng thành 20%.

## HTTPS lần đầu, RTT 100 ms, TLS 1.2 thay vì 1.3. Chậm thêm khoảng?
- [x] 100 ms
- [ ] 50 ms
- [ ] 200 ms
- [ ] 1 ms

> Thêm một vòng đi về.

## Load balancer L7 kết thúc TLS. Ứng dụng muốn biết IP thật của khách thì dựa vào đâu?
- [x] `X-Forwarded-For` do load balancer thêm
- [ ] Địa chỉ nguồn của kết nối TCP nhận được
- [ ] Trường SNI trong bắt tay với load balancer
- [ ] Bản ghi PTR của load balancer trong DNS
> Kết nối TCP tới ứng dụng là từ load balancer. Chỉ tin phần do proxy của mình thêm.

## Health check gọi database. Database chậm 10 giây. Điều gì dễ xảy ra?
- [x] Mọi máy bị loại cùng lúc, dịch vụ chết hẳn
- [ ] Chỉ máy chậm nhất bị loại, còn lại vẫn chạy
- [ ] Load balancer tự chuyển sang database dự phòng
- [ ] Request được xếp hàng chờ database hồi lại
> Phụ thuộc chung làm mọi máy cùng trượt. Kiểm phụ thuộc nên tách khỏi quyết định loại máy.

## Muốn chặn hẳn một dải IP phá ở cấp subnet trên AWS. Dùng gì?
- [x] NACL, vì có luật từ chối
- [ ] Security group, thêm luật deny
- [ ] Route table, xóa đường về dải đó
- [ ] Internet gateway, lọc theo nguồn
> Security group chỉ có luật cho phép.

## Vì sao không nên mở cổng Redis ra `0.0.0.0` dù đã đặt mật khẩu?
- [x] Bị dò và khai thác lỗ hổng từ cả Internet
- [ ] Redis không kiểm mật khẩu với kết nối ngoài
- [ ] Mật khẩu làm Redis chậm khi có nhiều người thử
- [ ] Cổng mở khiến Redis ngừng phục vụ nội bộ
> Mật khẩu là một lớp; thu hẹp nguồn được phép mới giảm bề mặt tấn công.

## Hai mạng Compose `front` và `back`. nginx chỉ ở `front`, database chỉ ở `back`. nginx gọi database được không?
- [x] Không, vì không có mạng chung
- [ ] Được, qua cổng nội bộ của database
- [ ] Được, nếu API nằm ở cả hai mạng
- [ ] Không, trừ khi database map cổng 5432
> Thuộc cả hai mạng không biến API thành router. Đó chính là mục đích cách ly.

## Request p50 ổn, p99 tệ, mỗi request gọi 20 lần tới cache. Vì sao đuôi xấu lộ rõ?
- [x] Nhiều lời gọi thì dễ trúng ít nhất một lần chậm
- [ ] Cache tự chậm dần theo số lần bị gọi tới trong một request
- [ ] Hai mươi lời gọi chia nhỏ băng thông của máy
- [ ] p99 được tính bằng tổng của 20 lần p50
> Đây là khuếch đại đuôi. Gộp lời gọi giảm số lần "bốc thăm".

## NAT Gateway nằm ở một AZ, máy ở AZ khác cũng đi qua nó. Rủi ro chính?
- [x] AZ đó hỏng thì máy AZ khác mất đường ra
- [ ] Máy AZ khác bị lộ IP riêng ra Internet
- [ ] NAT không nhận kết nối từ AZ khác gửi tới
- [ ] Phản hồi về sẽ đi nhầm sang AZ còn lại
> NAT Gateway gắn với một AZ. Mỗi AZ một cái còn tránh phí truyền liên AZ.

## Vì sao dùng gateway endpoint cho S3 vừa rẻ vừa kín hơn?
- [x] Lưu lượng không đi qua NAT hay Internet
- [ ] S3 được sao chép một bản vào trong VPC
- [ ] Dữ liệu không cần mã hóa khi truyền đi
- [ ] IAM được bỏ qua vì đã ở mạng nội bộ
> Đường đi nằm trong mạng AWS và không tính phí NAT. Quyền IAM vẫn kiểm như thường.

## Rolling update: thứ tự nào tránh rớt request?
- [x] Ngừng nhận mới, chờ xong việc dở, rồi tắt
- [ ] Tắt ngay tiến trình cũ, để client tự gửi lại mọi thứ
- [ ] Tắt trước, rồi mới báo load balancer rút
- [ ] Bật bản mới trên cùng cổng của bản cũ
> Cần cả tín hiệu readiness lẫn xử lý SIGTERM có thời gian chờ.

## Security group cho vào 5432 từ nhóm của app. Thêm một máy app mới thì luật cần sửa gì?
- [x] Không, máy mới chỉ cần gắn nhóm đó
- [ ] Thêm IP của máy mới vào luật vào
- [ ] Mở dải IP của cả VPC cho chắc chắn
- [ ] Tạo thêm một security group cho DB
> Nguồn là nhóm nên thành viên mới tự được phép.

## Pod A gọi Service của pod B được, gọi thẳng IP pod B cũng được, gọi bằng tên thì không. Nghi?
- [x] DNS của cụm hoặc luật chặn cổng 53
- [ ] Readiness probe của pod B đang thất bại
- [ ] Service chọn sai nhãn của pod B
- [ ] Ứng dụng B chỉ nghe ở loopback
> Đường mạng tốt, chỉ bước phân giải tên hỏng.

## Đo thấy `time_connect` 200 ms tới API. Tăng CPU server giúp được bao nhiêu cho phần này?
- [x] Hầu như không, đó là khoảng cách mạng
- [ ] Giảm một nửa vì bắt tay tốn nhiều CPU
- [ ] Giảm hết vì kernel xử lý SYN nhanh hơn
- [ ] Phụ thuộc vào số kết nối đang mở sẵn
> Bắt tay TCP gần như chỉ tốn một vòng mạng. Cần đặt gần người dùng hơn hoặc dùng lại kết nối.

## Máy ứng dụng không cần gọi ra Internet. Vì sao vẫn nên chặn chiều ra?
- [x] Mã độc khó tải thêm và gửi dữ liệu đi
- [ ] Request vào sẽ được xử lý nhanh hơn
- [ ] Chiều về của request vào bị chặn theo
- [ ] DNS nội bộ sẽ không còn cần dùng tới
> Với tường lửa có trạng thái, chiều về của kết nối vào vẫn đi được.

## Sticky session làm tải lệch sau khi thêm máy mới. Vì sao?
- [x] Người dùng cũ vẫn bám vào máy cũ
- [ ] Máy mới không được health check
- [ ] Cookie làm request lớn gấp đôi
- [ ] Load balancer chuyển sang chạy L4
> Chỉ phiên mới tới máy mới. Đưa trạng thái ra ngoài thì khỏi cần dính.

## Trong cụm, client gRPC dùng ClusterIP bị lệch tải. Hướng sửa?
- [x] Headless Service và cân tải phía client
- [ ] Khai thêm nhiều cổng trong cùng một Service
- [ ] Đổi sang NodePort để mở thêm đường
- [ ] Giảm số pod server xuống còn một
> ClusterIP chỉ chọn pod lúc mở kết nối. Service mesh là cách khác.

## Giữa hai AZ, ứng dụng gọi database 100 lần tuần tự mỗi request, mỗi vòng 1 ms. Cách sửa đúng gốc?
- [x] Gộp truy vấn để bớt số vòng đi về
- [ ] Nâng băng thông giữa hai vùng sẵn có
- [ ] Thêm bản ứng dụng để chia tải ra
- [ ] Tăng kích thước pool kết nối database
> 100 ms là do số lượt, không phải do dung lượng.
