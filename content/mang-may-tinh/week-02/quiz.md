---
title: Test tuần 2: TCP, UDP và lập trình socket
---

## Một kết nối TCP được nhận diện bằng gì?
- [x] IP nguồn, cổng nguồn, IP đích, cổng đích
- [ ] IP đích và cổng đích
- [ ] Địa chỉ MAC hai đầu và số cổng đích
- [ ] IP nguồn, IP đích và số thứ tự ban đầu
> Vì vậy một cổng 443 phục vụ được rất nhiều kết nối.

## CLOSE_WAIT tăng mãi trên server cho biết điều gì?
- [x] Ứng dụng quên đóng socket sau khi bên kia đã đóng
- [ ] Client mở quá nhiều kết nối rồi bỏ ngang
- [ ] Server đã đóng nhưng còn chờ gói đến muộn
- [ ] Mạng đang mất gói FIN từ phía client
> Chỉ sửa được trong mã, ví dụ thêm using.

## Connection refused khác timed out ở điểm nào?
- [x] Refused có phản hồi từ máy đích, timed out thì không ai trả lời
- [ ] Refused là tường lửa bỏ gói, timed out là cổng đóng
- [ ] Refused xảy ra sau bắt tay, timed out xảy ra trước
- [ ] Refused do DNS phân giải sai, timed out do ứng dụng xử lý chậm
> Timeout thường do tường lửa vứt gói hoặc thiếu đường đi.

## Phản hồi nhỏ tới người dùng ở xa chậm chủ yếu do gì?
- [x] Số vòng đi về
- [ ] Băng thông của người dùng
- [ ] CPU của server
- [ ] Kích thước MTU
> Bắt tay và slow start đều tính theo RTT.

## Cửa sổ 64 KB, RTT 100 ms thì thông lượng tối đa khoảng bao nhiêu?
- [x] 5 Mbps
- [ ] 640 Mbps
- [ ] 64 Mbps
- [ ] 500 Kbps
> 65.536 × 8 / 0,1 ≈ 5,2 triệu bit mỗi giây. 64 KB mỗi 100 ms là 640 KB/s, khoảng 5 Mbps.

## QUIC khắc phục hạn chế nào của HTTP/2 trên TCP?
- [x] Mất một gói làm mọi luồng phải chờ
- [ ] Không nén được header giữa các request
- [ ] Mỗi request phải mở một kết nối riêng
- [ ] Server không gửi được nhiều phản hồi cùng lúc
> Mỗi luồng QUIC có thứ tự riêng.

## stream.ReadAsync trả về 0 nghĩa là gì?
- [x] Bên kia đã đóng chiều gửi
- [ ] Chưa có dữ liệu, hãy thử đọc lại
- [ ] Bộ đệm đọc đã đầy
- [ ] Kết nối bị RST cắt ngang
> Không kiểm tra sẽ tạo vòng lặp vô hạn.

## Vì sao phải giới hạn độ dài khung đọc từ mạng?
- [x] Để kẻ xấu không khiến server cấp phát bộ nhớ khổng lồ
- [ ] Vì TCP không truyền được khung quá 64 KB
- [ ] Để mỗi khung nằm vừa trong một gói IP
- [ ] Để thứ tự byte không bị đảo khi khung quá dài
> Đừng bao giờ tin một con số do bên ngoài gửi tới.

## Client và server, mỗi bên phải chứng minh gì trong bắt tay ba bước?
- [x] Gửi được và nhận được
- [ ] Có chứng chỉ TLS hợp lệ
- [ ] Có cùng kích thước cửa sổ
- [ ] Nằm cùng một mạng

> Và thống nhất số thứ tự đầu.

## Proxy đóng kết nối rảnh sau 60 giây, client vẫn dùng lại nó và gặp "reset". Sửa?
- [x] Đặt thời gian rảnh phía client ngắn hơn
- [ ] Đặt thời gian rảnh phía client dài hơn
- [ ] Tắt tái sử dụng, mỗi request một kết nối
- [ ] Tăng thời gian chờ phản hồi của client

> Bên gọi nên bỏ kết nối trước khi bên kia đóng.

## Bên gửi nhận ba ACK cùng số 3.001. Đoạn nào có khả năng mất?
- [x] Đoạn bắt đầu từ byte 3.001
- [ ] Đoạn kết thúc ở byte 3.000
- [ ] Đoạn bắt đầu từ byte 3.002
- [ ] Ba đoạn cuối cùng đã gửi

> ACK là byte đang chờ.

## `timed out` khi nối tới database ở VPC khác. Nghi gì trước?
- [x] Tường lửa hoặc thiếu đường đi
- [ ] Ứng dụng database chưa nghe cổng
- [ ] Sai mật khẩu database
- [ ] Database hết kết nối trong pool

> Không ai trả lời SYN.

## Một request "XIN" gửi qua UDP tới nơi thì người nhận đọc được gì?
- [x] Trọn datagram hoặc không gì cả
- [ ] Đúng một chữ, phần còn lại ở lần đọc sau
- [ ] Trọn chuỗi, nhưng có thể dính với gói kế
- [ ] Một phần ngẫu nhiên nếu mạng đang nghẽn

> UDP giữ ranh giới, không đảm bảo tới.

## CUBIC và BBR khác nhau chủ yếu ở cách nào?
- [x] Cách đoán mạng đang chịu được bao nhiêu
- [ ] Cách mã hóa dữ liệu trên đường truyền
- [ ] Số bước trong bắt tay khi mở kết nối
- [ ] Cách đánh số thứ tự từng byte

> Đó là kiểm soát tắc nghẽn.

## Game gửi vị trí 60 lần mỗi giây. Một gói mất thì nên?
- [x] Bỏ qua, gói sau mới hơn
- [ ] Gửi lại gói đó trước khi gửi gói mới
- [ ] Dừng gửi cho tới khi có ACK
- [ ] Chuyển sang TCP cho các gói sau

> Dữ liệu cũ vô giá trị.

## 0-RTT an toàn hơn cho loại request nào?
- [x] GET không thay đổi dữ liệu
- [ ] POST tạo đơn hàng mới
- [ ] POST đăng nhập có mật khẩu
- [ ] Lệnh chuyển tiền có chữ ký

> Gói đầu có thể bị phát lại.

## Ứng dụng tăng số CLOSE_WAIT sau mỗi lần gọi API ngoài. Sửa ở đâu?
- [x] Đóng hoặc dispose phản hồi trong mã
- [ ] Tăng giới hạn file descriptor
- [ ] Giảm `tcp_fin_timeout` của kernel
- [ ] Đặt tường lửa chiều ra chặt hơn

> Lỗi trong mã, không tham số nào chữa được.

## Đường 1 Gbps, RTT 100 ms. Cần bao nhiêu dữ liệu "đang bay" để dùng hết?
- [x] Khoảng 12,5 MB
- [ ] Khoảng 1,25 MB
- [ ] Khoảng 100 MB
- [ ] Khoảng 125 MB

> Băng thông nhân RTT.

## `bind` báo "Address already in use" khi khởi động lại dịch vụ. Lệnh nào giúp?
- [x] `ss -ltnp`
- [ ] `ping localhost`
- [ ] `traceroute`
- [ ] `dig`

> Xem tiến trình nào giữ cổng.

## Đang gọi video, ai đó tải file lớn trên cùng mạng nhà làm trễ tăng hàng giây. Nguyên nhân?
- [x] Bộ đệm quá lớn ở router
- [ ] Game và video gọi dùng chung cổng
- [ ] DNS của nhà mạng phản hồi chậm
- [ ] Router đổi IP giữa chừng

> Bufferbloat.
