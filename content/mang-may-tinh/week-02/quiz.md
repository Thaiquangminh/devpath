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

## Server `backlog` nhỏ và ứng dụng bận. Client thấy gì, dễ nhầm với gì?
- [x] Hết giờ, giống hệt bị tường lửa vứt gói
- [ ] Refused, giống hệt khi ứng dụng chưa chạy
- [ ] Reset, giống hệt khi load balancer hết giờ
- [ ] Lỗi DNS, giống hệt khi sai tên máy chủ
> Linux mặc định bỏ SYN khi hàng đầy. Nhìn `ss -ltn` phía server để phân biệt.

## Dải cổng tạm chỉ còn vài cổng, kết nối mới lỗi tức thì. Gói SYN có rời máy không?
- [x] Không, kernel không còn cổng để gán cho kết nối
- [ ] Có, nhưng server từ chối vì trùng cổng nguồn
- [ ] Có, nhưng router ở giữa vứt gói do bảng NAT đã bị đầy
- [ ] Không, vì DNS ngừng trả lời khi hết cổng
> Lỗi xảy ra ngay tại máy gọi. Server không hề thấy request đó.

## `TIME_WAIT` giữ cổng khoảng 60 giây. Cách chữa gốc cạn cổng là gì?
- [x] Dùng lại kết nối thay vì mở mới cho mỗi request
- [ ] Tắt hẳn trạng thái `TIME_WAIT` trong kernel
- [ ] Tăng số file descriptor tối đa của tiến trình phía server
- [ ] Đặt `backlog` của server lớn hơn thật nhiều
> Ít kết nối mới thì ít `TIME_WAIT`. Hai tham số còn lại là của phía nhận, không sinh thêm cổng nguồn.

## Kết nối đang truyền, rút dây mạng máy đối diện. Bên đang chỉ đọc biết bằng cách nào?
- [x] Chỉ khi có hạn chờ hoặc gói keepalive không được đáp
- [ ] Ngay lập tức, vì kernel nhận được gói FIN do máy bên kia gửi sang
- [ ] Ngay lập tức, vì switch gửi RST thay cho máy đó
- [ ] Sau 60 giây, vì kết nối tự chuyển sang TIME_WAIT
> Máy mất mạng không gửi được gì. Không gửi và không có hạn chờ thì kết nối nằm `ESTABLISHED` mãi.

## Trễ 100 ms, ba request tới cùng máy: gọi riêng mỗi lần 0,2 s, gọi chung thì lần sau 0,1 s. Tiết kiệm được gì?
- [x] Một vòng bắt tay TCP cho mỗi request sau
- [ ] Một vòng gửi request và nhận phản hồi
- [ ] Thời gian server xử lý từng request đó
- [ ] Một lượt hỏi DNS và một lượt hỏi ARP
> Vòng request–phản hồi vẫn cần. Chỉ phần mở kết nối được bỏ.

## Mạng mất gói, giao thức tự viết trên UDP gửi lại ngay liên tục. Rủi ro?
- [x] Làm tắc nghẽn nặng thêm vì không tự giảm tốc
- [ ] Gói gửi lại bị router loại do trùng nội dung
- [ ] UDP chặn gửi khi phát hiện gói đã từng gửi
- [ ] Người nhận bị đóng cổng sau vài gói trùng
> UDP không có kiểm soát tắc nghẽn nên ứng dụng phải tự giãn cách. Router không lọc gói trùng.

## Trang có 40 file nhỏ, người dùng ở xa, mạng mất gói. Vì sao HTTP/3 giúp?
- [x] Mất gói của luồng nào chỉ luồng đó phải chờ
- [ ] File được nén mạnh hơn nhờ chạy trên UDP
- [ ] Không còn phải gửi lại các gói đã bị mất
- [ ] Băng thông đường truyền được tăng lên gấp đôi
> QUIC có thứ tự riêng từng luồng. Gói mất vẫn được gửi lại, chỉ không chặn luồng khác.

## Server đóng socket khi còn dữ liệu client gửi chưa đọc. Client có thể thấy gì?
- [x] Connection reset, phản hồi có thể bị mất
- [ ] Đóng êm bằng FIN, nhận đủ mọi dữ liệu
- [ ] Connection refused ở request đang gửi dở
- [ ] Hết giờ vì server không gửi gì về nữa
> Kernel gửi RST trong trường hợp này. Muốn êm thì tắt chiều gửi, đọc nốt rồi mới đóng.

## Cần thứ tự và tin cậy, dữ liệu là từng tin nhắn. Trên TCP phải thêm gì?
- [x] Cách đánh dấu ranh giới tin
- [ ] Số thứ tự để sắp lại byte
- [ ] Cơ chế gửi lại khi mất gói
- [ ] Checksum cho mỗi gói IP
> TCP lo byte; ranh giới là việc của ứng dụng.

## Kết nối mới tới máy xa tốn gì trước khi có byte dữ liệu (TCP + TLS 1.3)?
- [x] Khoảng 2 RTT
- [ ] Khoảng 0,5 RTT
- [ ] Khoảng 6 RTT
- [ ] Không tốn RTT nào
> 1 cho TCP, 1 cho TLS, chưa tính request.

## `RST` khác `FIN` thế nào?
- [x] Cắt ngay, dữ liệu dở có thể mất
- [ ] Đóng nhẹ nhàng, gửi hết dữ liệu
- [ ] Chỉ đóng chiều nhận của kết nối
- [ ] Chỉ dùng trong giao thức UDP
> FIN báo hết dữ liệu; RST hủy.

## Keep-alive của TCP mặc định trên Linux bắt đầu dò sau khoảng?
- [x] Hai giờ
- [ ] Hai giây
- [ ] Hai phút
- [ ] Hai ngày
> Quá dài so với NAT, nên chỉnh hoặc nhịp tim ở ứng dụng.

## Ứng dụng ghi 100 byte thành công nghĩa là gì?
- [x] Dữ liệu đã vào bộ đệm gửi
- [ ] Bên kia đã đọc xong dữ liệu
- [ ] Gói đã tới router đầu tiên
- [ ] Bên kia đã gửi ACK về
> Muốn biết đã xử lý phải có phản hồi ở tầng ứng dụng.

## Dịch vụ thoại mất 2% gói. Gửi lại gói cũ có ích không?
- [x] Thường không, gói tới đã quá muộn
- [ ] Có, vì tai người chờ được lâu
- [ ] Có, vì UDP tự gửi lại cho bạn
- [ ] Không, vì UDP không cho gửi lại
> Thời gian thực ưu tiên mới hơn đủ.

## Số cổng được dùng để làm gì?
- [x] Đưa dữ liệu tới đúng tiến trình
- [ ] Chọn đường đi giữa các router
- [ ] Tìm địa chỉ MAC của máy đích
- [ ] Mã hóa nội dung gói tin
> IP tới máy, cổng tới chương trình.

## Backoff khi gửi lại trên UDP nên kèm gì?
- [x] Trần số lần và độ ngẫu nhiên
- [ ] Khoảng chờ cố định một mili giây
- [ ] Gửi tới nhiều cổng cùng lúc
- [ ] Tăng kích thước gói mỗi lần
> Tránh dồn đồng loạt và thử mãi.
