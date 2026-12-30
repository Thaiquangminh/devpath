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
