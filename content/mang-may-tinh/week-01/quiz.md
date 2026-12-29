---
title: Test tuần 1: Nền tảng: từ khung Ethernet tới gói IP
---

## Gói tin đi qua một router thông thường, không NAT. Trường nào thay đổi?
- [x] MAC nguồn, MAC đích và TTL
- [ ] IP nguồn, IP đích và TTL
- [ ] Chỉ TTL, còn MAC và IP giữ nguyên
- [ ] Cổng nguồn, cổng đích và MAC
> MAC chỉ có ý nghĩa trong một chặng, TTL giảm 1 ở mỗi router.

## Máy muốn gửi tới một IP khác mạng thì ARP hỏi MAC của ai?
- [x] Gateway
- [ ] Máy đích
- [ ] DNS resolver
- [ ] Switch
> Khung chỉ cần tới được thiết bị kế tiếp là router.

## Subnet /26 có bao nhiêu địa chỉ?
- [x] 64
- [ ] 62
- [ ] 32
- [ ] 128
> 2^(32 − 26) = 64.

## Địa chỉ mạng của 10.20.77.130/20 là gì?
- [x] 10.20.64.0
- [ ] 10.20.77.0
- [ ] 10.20.0.0
- [ ] 10.20.76.0
> Bước nhảy của byte thứ ba là 16, 77 nằm giữa mốc 64 và 80.

## Ứng dụng trong container nghe ở 127.0.0.1 thì điều gì xảy ra?
- [x] Bên ngoài container không gọi vào được dù đã mở cổng
- [ ] Docker tự chuyển lưu lượng ngoài vào loopback
- [ ] Chỉ máy chủ gọi được qua cổng đã mở
- [ ] Ứng dụng không khởi động được vì thiếu IP
> Loopback của container là riêng của nó, cần nghe 0.0.0.0.

## Bảng định tuyến có /0, /16 và /24 cùng khớp với đích. Chọn dòng nào?
- [x] /24
- [ ] /16
- [ ] /0
- [ ] Dòng được thêm vào bảng trước
> Luôn chọn tiền tố dài nhất, tức cụ thể nhất.

## Bắt tay và request nhỏ thì được, dữ liệu lớn thì treo. Nghi ngờ gì đầu tiên?
- [x] Lỗi MTU và ICMP báo quá cỡ bị chặn
- [ ] Lỗi DNS phân giải chậm
- [ ] Tường lửa chặn cổng đích
- [ ] Bảng ARP sai MAC của gateway
> Gói lớn bị vứt mà phía gửi không được báo.

## Vì sao kết nối im lặng lâu qua NAT hay bị đứt ngầm?
- [x] Mục trong bảng NAT hết hạn và bị xóa
- [ ] NAT đổi IP công khai sau mỗi phút
- [ ] TTL của gói giảm về 0 khi im lặng
- [ ] DNS hết hạn làm mất kết nối
> Dùng keepalive ngắn hơn thời hạn của NAT.

## Máy hỏi DNS xong, IP đích khác mạng. Bước tiếp theo?
- [x] ARP tìm MAC của gateway
- [ ] Gửi khung thẳng tới MAC của đích
- [ ] Bắt tay TCP trước khi cần MAC nào
- [ ] Hỏi DHCP đường đi tới đích

> Khung chỉ đi tới thiết bị kế bên.

## Tầng nào trả lời "chương trình nào trong máy nhận dữ liệu"?
- [x] Giao vận
- [ ] Mạng
- [ ] Liên kết
- [ ] Phiên

> Bằng số cổng.

## Kẻ xấu cùng Wi-Fi trả lời ARP "gateway là tôi". Lớp nào vẫn bảo vệ nội dung?
- [x] TLS
- [ ] NAT
- [ ] VLAN
- [ ] STP

> Kẻ đứng giữa chuyển được gói nhưng không đọc được. Lưu lượng đã bị dẫn qua kẻ xấu, chỉ mã hóa đầu cuối giữ được nội dung.

## Trên AWS, subnet /28 còn dùng được bao nhiêu địa chỉ?
- [x] 11
- [ ] 14
- [ ] 16
- [ ] 13

> AWS giữ 5 địa chỉ mỗi subnet.

## Máy không nhận được cấu hình từ DHCP thường có địa chỉ nào?
- [x] Dải `169.254.0.0/16`
- [ ] Dải `192.168.1.0/24`
- [ ] Địa chỉ `0.0.0.0/32` cố định
- [ ] Dải `127.0.0.0/8`

> Link-local tự gán.

## Vì sao `10.1.0.0/16` và `10.1.5.0/24` không nên cấp cho hai mạng cần nối nhau?
- [x] Dải sau nằm trọn trong dải trước
- [ ] Hai dải khác độ dài tiền tố nên router từ chối
- [ ] Dải trước không phải địa chỉ riêng
- [ ] `/24` quá nhỏ để quảng bá giữa hai mạng

> Trùng dải thì định tuyến không phân biệt được.

## Thêm route từ A sang B rồi mà vẫn không nhận được phản hồi. Kiểm?
- [x] B có đường về mạng của A không
- [ ] A đã mở cổng chiều ra cho giao thức đó chưa
- [ ] A có bản ghi DNS của B chưa
- [ ] B có cùng mặt nạ mạng với A không

> Đường về quan trọng như đường đi.

## Bảng có `default`, `10.0.0.0/8 via R1`, `10.2.0.0/16 via R2`. Gói tới `10.2.9.9` đi đâu?
- [x] R2
- [ ] R1
- [ ] `default`
- [ ] Chia đều qua R1 và R2

> Khớp dài nhất.

## TTL dùng để làm gì?
- [x] Để gói đi lạc không chạy mãi
- [ ] Để giới hạn thời gian giữ kết nối TCP
- [ ] Để đo độ trễ tới đích
- [ ] Để đặt thời hạn cache DNS

> Mỗi router trừ 1, về 0 thì vứt.

## Server ở nhà sau router muốn người ngoài gọi vào được. Cần?
- [x] Mở cổng (DNAT) trên router
- [ ] Luật SNAT cho chiều ra
- [ ] Địa chỉ MAC cố định cho server
- [ ] DHCP cấp dải khác cho server

> Sau NAT, bên ngoài không tự gọi vào được.

## Một máy chỉ cấu hình tường lửa cho IPv4. Lỗ hổng dễ quên?
- [x] Dịch vụ vẫn hở qua IPv6
- [ ] Tường lửa IPv4 chặn nhầm gói IPv6
- [ ] Máy không lấy được địa chỉ IPv4
- [ ] Bảng ARP bị đầu độc qua IPv6

> Phải có luật cho cả hai.

## Nối hai switch bằng hai dây khi không có STP gây ra gì?
- [x] Broadcast nhân lên làm tê liệt mạng
- [ ] Băng thông giữa hai switch tăng gấp đôi
- [ ] Một dây được tự động giữ làm dự phòng
- [ ] Bảng MAC đầy rồi ngừng chuyển khung

> Broadcast storm.
