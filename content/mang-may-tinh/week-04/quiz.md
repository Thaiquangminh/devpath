---
title: Test tuần 4: Mạng trong hệ thống thật
---

## Load balancer least connections gặp vấn đề gì với máy lỗi nhanh?
- [x] Máy đó luôn rảnh nên hút nhiều request và trả lỗi hàng loạt
- [ ] Nó không bao giờ nhận request
- [ ] Load balancer bị treo
- [ ] Các máy khác bị tắt
> Cần tự loại máy có tỉ lệ lỗi cao.

## Thêm một máy vào cụm 4 máy dùng hash % N thì khoảng bao nhiêu khóa đổi chỗ?
- [x] 80%
- [ ] 20%
- [ ] 5%
- [ ] 0%
> Consistent hashing chỉ đổi khoảng 20%.

## NACL khác security group ở điểm nào?
- [x] Không nhớ trạng thái nên phải mở cả chiều về
- [ ] Chỉ dùng cho IPv6
- [ ] Tự cho phép chiều về
- [ ] Chỉ chặn chiều ra
> Quên dải cổng tạm ở chiều ra là lỗi kinh điển.

## Vì sao nên giới hạn cả chiều ra của máy chủ?
- [x] Máy bị chiếm khó tải mã độc và gửi dữ liệu ra ngoài
- [ ] Để tăng tốc database
- [ ] Vì AWS bắt buộc
- [ ] Để giảm số cổng nguồn
> Nó cũng hạn chế tác hại của SSRF.

## Trong container, localhost trỏ tới đâu?
- [x] Chính container đó
- [ ] Máy chủ chạy Docker
- [ ] Container kế bên
- [ ] Gateway của mạng
> Gọi container khác bằng tên service và cổng bên trong.

## Service Kubernetes không có endpoint nào. Nghi gì trước?
- [x] Selector không khớp nhãn hoặc pod chưa Ready
- [ ] Cụm hết địa chỉ IPv6
- [ ] Chứng chỉ hết hạn
- [ ] DNS của trình duyệt cũ
> Chỉ pod khớp nhãn và sẵn sàng mới được đưa vào.

## Trang có 50 truy vấn tuần tự, ứng dụng và database cách nhau 40 ms. Riêng mạng mất bao lâu?
- [x] 2 giây
- [ ] 40 ms
- [ ] 50 ms
- [ ] 200 ms
> 50 × 40 ms; đặt cùng AZ hoặc gộp truy vấn.

## Nâng băng thông từ 100 Mbps lên 1 Gbps giúp gì cho request 2 KB tới server cách 200 ms?
- [x] Gần như không giúp gì
- [ ] Nhanh gấp 10
- [ ] Giảm RTT còn 20 ms
- [ ] Bỏ được bắt tay TCP
> Request nhỏ bị quyết định bởi độ trễ, không phải băng thông.
