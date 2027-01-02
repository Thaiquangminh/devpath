---
title: Test tuần 5: Chẩn đoán sự cố mạng
---

## nc tới cổng 443 thành công cho phép kết luận gì?
- [x] Đường đi và cổng ổn, tìm tiếp ở TLS và ứng dụng
- [ ] Toàn bộ dịch vụ đang hoạt động bình thường
- [ ] Chứng chỉ của server còn hạn và khớp tên
- [ ] DNS công khai đã đúng cho mọi người dùng
> Một lệnh loại bỏ nửa số khả năng.

## Vì sao dig đúng mà ứng dụng vẫn đi sai IP?
- [x] dig không đọc /etc/hosts và không dùng cache của ứng dụng
- [ ] dig luôn hỏi máy chủ root thay vì resolver nội bộ
- [ ] Ứng dụng bỏ qua DNS và tự đoán địa chỉ
- [ ] dig chỉ tra bản ghi IPv6, ứng dụng dùng IPv4
> Dùng getent hosts để thấy đúng thứ hệ thống thấy.

## Gói tin cho thấy GET được ACK ngay, 3 giây sau mới có dữ liệu. Kết luận?
- [x] Mạng ổn, ứng dụng ở server chậm
- [ ] Mạng mất gói nên dữ liệu đến chậm
- [ ] Client đọc chậm làm server ngừng gửi
- [ ] Request chưa tới được server
> Hệ điều hành đã nhận và xác nhận, ứng dụng chưa trả lời.

## Thấy nhiều SYN lặp lại mà không có SYN-ACK nghĩa là gì?
- [x] Gói bị vứt ở đâu đó, ví dụ tường lửa hoặc định tuyến
- [ ] Ứng dụng phía server nhận kết nối nhưng đang xử lý rất chậm
- [ ] Server đóng cổng nên từ chối kết nối
- [ ] Chứng chỉ TLS của server không hợp lệ
> Cổng không ai nghe thì có RST trả về ngay.

## Lỗi đều đặn khoảng 25% số request, hệ thống 4 máy. Nghi gì?
- [x] Một máy trong cụm hỏng
- [ ] Database chậm với mọi truy vấn
- [ ] Chứng chỉ hết hạn trên load balancer
- [ ] DNS trả sai địa chỉ cho mọi người
> Gọi thẳng từng máy để xác nhận.

## Mọi client cùng hỏng đúng một thời điểm, không ai phát hành gì. Nghi gì trước?
- [x] Chứng chỉ hoặc tên miền hết hạn
- [ ] Một máy trong cụm vừa hỏng
- [ ] Cáp mạng của một khách bị lỗi
- [ ] Rò rỉ bộ nhớ tăng dần
> Đặt cảnh báo độc lập trước hạn 21 ngày.

## Quy tắc đặt timeout qua nhiều tầng?
- [x] Tầng ngoài dài hơn tầng trong
- [ ] Tầng trong dài hơn tầng ngoài
- [ ] Mọi tầng đặt bằng nhau
- [ ] Chỉ tầng ngoài cùng cần timeout
> Tầng trong báo lỗi trước để tầng ngoài còn kịp xử lý.

## File pcap cần xử lý thế nào?
- [x] Như dữ liệu mật, xóa khi dùng xong
- [ ] Công khai được vì chỉ chứa header
- [ ] Commit vào repo để cả đội tra cứu
- [ ] Giữ vĩnh viễn làm bằng chứng
> Nó có thể chứa cookie, dữ liệu cá nhân và mật khẩu.

## `No route to host` khi gọi máy cùng subnet. Kiểm gì?
- [x] `ip neigh` và tường lửa máy đích
- [ ] Bảng định tuyến mặc định và BGP
- [ ] Bản ghi DNS công khai của máy đích
- [ ] NAT Gateway và địa chỉ IP công khai

> ARP thất bại hoặc bị REJECT. Cùng subnet thì không đi qua gateway.

## Server báo `Too many open files`, số kết nối tăng mãi. Sửa gốc?
- [x] Tìm chỗ không đóng kết nối
- [ ] Tăng giới hạn file descriptor thật cao
- [ ] Khởi động lại dịch vụ theo lịch
- [ ] Thêm một máy để chia kết nối

> Nâng giới hạn chỉ hoãn.

## Muốn biết địa chỉ mà ứng dụng trên macOS thật sự dùng. Lệnh?
- [x] `dscacheutil -q host -a name`
- [ ] `dig name`
- [ ] `nslookup name`
- [ ] `scutil --dns | grep name`

> `dig` không đọc `/etc/hosts`.

## Lọc Wireshark tìm ClientHello để xem SNI?
- [x] `tls.handshake.type == 1`
- [ ] `tls.handshake.type == 2`
- [ ] `tcp.flags.syn == 1`
- [ ] `http.host == "name"`

> Loại 1 là ClientHello. Type 2 là ServerHello, không mang SNI do client gửi.

## Gói 1.448 byte bị gửi lại mãi, gói nhỏ thì qua. Nghĩ tới?
- [x] MTU
- [ ] Cửa sổ nhận
- [ ] DNS
- [ ] Nagle

> Chỉ gói đầy bị chặn.

## Server ACK ngay nhưng 5 giây sau mới gửi dữ liệu. Sửa ở đâu?
- [x] Ứng dụng hoặc database phía sau
- [ ] Đường truyền giữa client và server
- [ ] Bộ đệm TCP phía client
- [ ] DNS resolver

> Mạng đã giao tới nơi.

## Mọi dịch vụ lỗi cùng lúc, log đầy lỗi phân giải tên. Nghi?
- [x] DNS
- [ ] Một máy ứng dụng
- [ ] NAT timeout
- [ ] Cáp quang

> "It's always DNS".

## Cấu hình hợp lệ mà làm sập hệ thống. Phòng bằng?
- [x] Phát hành cấu hình dần dần
- [ ] Phát hành cho mọi máy cùng một lúc
- [ ] Chỉ kiểm cú pháp trước khi đẩy
- [ ] Đổi cấu hình bằng tay trên từng máy vào ban đêm

> Như sự cố Fastly.

## Tầng ngoài thử lại 3 lần gọi tầng trong timeout 2 giây. Timeout ngoài nên?
- [x] Lớn hơn 6 giây
- [ ] Đúng 2 giây
- [ ] Nhỏ hơn 2 giây
- [ ] Bằng 4 giây

> Phải dài hơn tổng các lần thử.

## `tcpdump` lọc gói bị cúp dùng biểu thức nào?
- [x] `tcp[tcpflags] & (tcp-rst) != 0`
- [ ] `tcp port rst`
- [ ] `tcp[tcpflags] & (tcp-syn) != 0`
- [ ] `tcp[tcpflags] & (tcp-fin) != 0`

> Cờ RST.

## Vì sao runbook cần ghi "kết quả đúng trông thế nào"?
- [x] Người trực biết khi nào rẽ sang bước khác
- [ ] Để runbook dài và đầy đủ hơn
- [ ] Để hệ thống giám sát tự động đọc và chạy được
- [ ] Để ghi công người đã viết lệnh

> Runbook cho người khác lúc 3 giờ sáng.

## Lỗi bắt đầu đúng lúc phát hành. Việc đầu tiên hợp lý?
- [x] Quay lui bản vừa phát hành
- [ ] Gỡ lỗi trực tiếp cho tới khi tìm ra dòng code sai
- [ ] Thêm máy để giảm tỉ lệ lỗi
- [ ] Khởi động lại mọi dịch vụ phụ thuộc

> Giảm thiệt hại trước, tìm nguyên nhân sau.

## Người dùng báo "web chậm". Câu hỏi đầu nào thu hẹp nhanh nhất?
- [x] Chậm với ai, từ lúc nào, ở thao tác nào?
- [ ] Máy chủ đang dùng hệ điều hành phiên bản nào?
- [ ] Lần gần nhất khởi động lại máy là khi nào?
- [ ] Trình duyệt của người dùng đang cài gì thêm?
> Phạm vi và thời điểm quyết định nên soi tầng nào và đối chiếu với thay đổi nào.

## `dns` 2,0 s, `tcp` 2,01 s, `tls` 2,03 s, `byte đầu` 2,05 s. Sửa ở đâu?
- [x] Phân giải tên đang mất khoảng 2 giây
- [ ] Bắt tay TCP đang mất khoảng 2 giây
- [ ] Server xử lý request mất khoảng 2 giây
- [ ] Bắt tay TLS đang mất khoảng 2 giây
> Các số tính từ đầu; chỉ đoạn DNS lớn, các bước sau chênh vài chục ms.

## Vì sao runbook nên ghi lệnh chỉ đọc trước, lệnh thay đổi sau?
- [x] Thu bằng chứng trước khi làm trạng thái đổi
- [ ] Lệnh chỉ đọc thường tự nó đã sửa được phần lớn lỗi
- [ ] Lệnh thay đổi không chạy được lúc sự cố
- [ ] Để người trực khỏi cần quyền quản trị
> Khởi động lại sớm xóa mất dấu vết cần để tìm nguyên nhân.

## Cùng một request, từ máy trong VPC thì được, từ văn phòng thì timeout. Nghĩ tới gì trước?
- [x] Luật tường lửa hoặc đường đi từ dải văn phòng
- [ ] Ứng dụng phía sau đang bị sập hoàn toàn
- [ ] Chứng chỉ TLS của server đã hết hạn
- [ ] Database phía sau không còn nhận thêm được kết nối mới nào
> Trong VPC vẫn được nên ứng dụng, chứng chỉ và database ổn.

## Sau sự cố, ghi "nguyên nhân: mạng chập chờn" rồi đóng. Vì sao chưa đủ?
- [x] Không nêu cơ chế nên không biết sửa hay phòng gì
- [ ] Không nêu tên người trực ca hôm đó để còn hỏi lại về sau
- [ ] Không kèm toàn bộ tệp pcap vào báo cáo
- [ ] Không ghi phiên bản hệ điều hành các máy
> Kết luận phải cho ra hành động kiểm được, hoặc ghi rõ là chưa tìm ra và cần đo thêm gì.

## Timeout: client 10 s, gateway 8 s, service 5 s, database 3 s. Thiết kế này tốt ở điểm nào?
- [x] Tầng trong bỏ cuộc trước nên lỗi trả về được
- [ ] Mọi tầng đều chờ đủ lâu cho truy vấn chậm
- [ ] Client luôn nhận được kết quả trước 3 giây
- [ ] Gateway không bao giờ phải trả lỗi 504
> Tầng ngoài còn thời gian xử lý lỗi của tầng trong, không để việc mồ côi chạy tiếp.

## Muốn biết gói có rời máy mình không khi `curl` treo. Công cụ?
- [x] `tcpdump` trên card ra, lọc theo đích
- [ ] `dig` hỏi tên miền của máy đích
- [ ] `ip route` xem đường mặc định
- [ ] `ss -ltn` xem các cổng máy mình đang nghe
> Chỉ bắt gói mới cho thấy gói thật sự đi ra và có gì quay về.

## Sửa xong lỗi mạng, việc nào nên làm thêm để lần sau phát hiện sớm?
- [x] Thêm cảnh báo theo đúng triệu chứng đã gặp
- [ ] Ghi nhớ cách sửa để người trực tự làm lại
- [ ] Tăng mọi timeout trong hệ thống lên gấp đôi
- [ ] Khởi động lại các dịch vụ liên quan mỗi đêm
> Cảnh báo giúp biết trước người dùng. Tăng timeout che triệu chứng.

## Lỗi chỉ với request lớn hơn vài KB, qua đường hầm VPN. Giả thuyết hàng đầu?
- [x] MTU đường đi nhỏ và ICMP bị chặn
- [ ] Chứng chỉ của VPN sắp hết hiệu lực
- [ ] Bản ghi DNS trả về hai địa chỉ
- [ ] Load balancer dùng round robin
> Gói lớn không được chia và thông báo cần chia bị lọc mất.

## Server log không có dòng nào cho request khách báo lỗi 502. Kết luận đúng mức?
- [x] Request có thể chưa tới được ứng dụng
- [ ] Ứng dụng đã xử lý xong request đó và trả về 200 cho proxy
- [ ] Lỗi chắc chắn nằm ở máy của khách
- [ ] Database đã từ chối request đó rồi
> Xem log proxy trước để biết nó dừng ở đâu.

## Đọc `tcpdump` ở server thấy SYN tới, SYN-ACK đi, SYN lại tới mãi. Nghĩa là?
- [x] SYN-ACK không về được tới client
- [ ] Server không có tiến trình nghe cổng
- [ ] Client gửi sai tên miền trong SNI
- [ ] Ứng dụng xử lý request quá chậm
> Không ai nghe thì thấy RST. Client gửi lại SYN nghĩa là chưa nhận trả lời.

## Báo cáo sự cố nên ghi gì để người sau dùng được?
- [x] Dấu hiệu, lệnh xác nhận, cách chữa và phòng
- [ ] Tên người gây ra lỗi cùng hình thức xử lý đã áp dụng
- [ ] Toàn bộ file pcap kèm dữ liệu người dùng
- [ ] Một câu "đã sửa" kèm giờ đóng sự cố
> Mục tiêu là nhận ra và xử lý nhanh hơn, không quy lỗi cá nhân.

## Dấu hiệu nào phân biệt quá tải thật với một máy hỏng trong cụm?
- [x] Lỗi tăng theo tải hay giữ tỉ lệ cố định
- [ ] Mã lỗi là 500 hay là 502 ở client
- [ ] Thời điểm là ban ngày hay ban đêm
- [ ] Client dùng trình duyệt hay app riêng
> Một máy hỏng cho tỉ lệ gần 1/N bất kể tải.

## Trước khi chạy lệnh đổi tường lửa từ xa, nên chuẩn bị gì?
- [x] Đường hoàn tác tự động nếu mất kết nối
- [ ] Một bản chụp màn hình các luật đang có
- [ ] Tắt ghi log để lệnh chạy nhanh hơn
- [ ] Mở thêm nhiều cổng quản trị ra ngoài
> Ví dụ hẹn lệnh khôi phục sau vài phút rồi hủy khi đã xác nhận còn vào được.

## `curl` treo ở bước TLS nhưng `nc -vz host 443` thành công. Lệnh nào soi tiếp?
- [x] `openssl s_client` kèm `-servername`
- [ ] `ping` với gói kích thước mặc định
- [ ] `arp -a` để tìm địa chỉ MAC đích
- [ ] `dig` loại MX của tên miền đó
> TCP đã thông, cần xem bắt tay TLS dừng ở đâu.

## Sau khi sửa, làm gì để chắc lỗi đã hết chứ không chỉ tạm ẩn?
- [x] Tái hiện lại điều kiện lỗi và đo cùng chỉ số
- [ ] Khởi động lại mọi máy liên quan một lượt
- [ ] Đợi người dùng báo nếu còn gặp lại lỗi
- [ ] Tăng mọi timeout lên gấp đôi cho an toàn
> Không đo lại đúng điều kiện thì không biết thay đổi có tác dụng.
