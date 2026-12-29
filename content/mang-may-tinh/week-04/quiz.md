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
