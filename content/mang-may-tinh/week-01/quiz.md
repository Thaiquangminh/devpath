---
title: Test tuần 1: Nền tảng: từ khung Ethernet tới gói IP
---

## Gói tin đi qua một router thông thường, không NAT. Trường nào thay đổi?
- [x] MAC nguồn, MAC đích và TTL
- [ ] IP nguồn và IP đích
- [ ] Cổng nguồn
- [ ] Nội dung HTTP
> MAC chỉ có ý nghĩa trong một chặng, TTL giảm 1 ở mỗi router.

## Máy muốn gửi tới một IP khác mạng thì ARP hỏi MAC của ai?
- [x] Gateway
- [ ] Máy đích ở xa
- [ ] Máy chủ DNS
- [ ] Switch gần nhất
> Khung chỉ cần tới được thiết bị kế tiếp là router.

## Subnet /26 có bao nhiêu địa chỉ?
- [x] 64
- [ ] 26
- [ ] 128
- [ ] 32
> 2^(32 − 26) = 64.

## Địa chỉ mạng của 10.20.77.130/20 là gì?
- [x] 10.20.64.0
- [ ] 10.20.77.0
- [ ] 10.20.80.0
- [ ] 10.20.0.0
> Bước nhảy của byte thứ ba là 16, 77 nằm giữa mốc 64 và 80.

## Ứng dụng trong container nghe ở 127.0.0.1 thì điều gì xảy ra?
- [x] Bên ngoài container không gọi vào được dù đã mở cổng
- [ ] Mọi máy trong mạng gọi được
- [ ] Docker tự chuyển sang 0.0.0.0
- [ ] Ứng dụng không khởi động
> Loopback của container là riêng của nó, cần nghe 0.0.0.0.

## Bảng định tuyến có /0, /16 và /24 cùng khớp với đích. Chọn dòng nào?
- [x] /24
- [ ] /0
- [ ] /16
- [ ] Dòng đầu tiên trong bảng
> Luôn chọn tiền tố dài nhất, tức cụ thể nhất.

## Bắt tay và request nhỏ thì được, dữ liệu lớn thì treo. Nghi ngờ gì đầu tiên?
- [x] Lỗi MTU và ICMP báo quá cỡ bị chặn
- [ ] Sai tên miền
- [ ] Trùng địa chỉ MAC
- [ ] Hết hạn chứng chỉ
> Gói lớn bị vứt mà phía gửi không được báo.

## Vì sao kết nối im lặng lâu qua NAT hay bị đứt ngầm?
- [x] Mục trong bảng NAT hết hạn và bị xóa
- [ ] IP công khai đổi mỗi phút
- [ ] TTL của gói giảm về 0
- [ ] MAC của máy bị đổi
> Dùng keepalive ngắn hơn thời hạn của NAT.
