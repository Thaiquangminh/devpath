---
title: Test tuần 3: DNS, TLS và HTTP
---

## "DNS cần 48 giờ để lan truyền" thực chất là gì?
- [x] Các bản cache cũ hết hạn dần theo TTL
- [ ] Dữ liệu được đẩy đi khắp thế giới
- [ ] Nhà cung cấp duyệt thay đổi bằng tay
- [ ] Tên miền bị khóa tạm thời
> Hạ TTL trước khi đổi để rút ngắn thời gian này.

## CNAME không đặt được ở đâu?
- [x] Ở tên gốc của vùng, ví dụ cathub.vn
- [ ] Ở tên miền con
- [ ] Ở tên có dấu gạch ngang
- [ ] Ở tên miền .vn
> Tên gốc phải có SOA và NS, mà CNAME không đi cùng bản ghi khác.

## Trình duyệt vào được nhưng curl báo unable to get local issuer certificate. Nghi gì?
- [x] Server không gửi chứng chỉ trung gian
- [ ] DNS sai
- [ ] Cổng 443 bị chặn
- [ ] HTTP/2 chưa bật
> Trình duyệt có thể tự tìm mắt xích thiếu, curl thì không.

## Forward secrecy đảm bảo điều gì?
- [x] Lộ khóa riêng sau này không giải mã được lưu lượng cũ
- [ ] Chứng chỉ không bao giờ hết hạn
- [ ] Không cần CA
- [ ] Server nhanh hơn
> Khóa trao đổi được tạo mới cho mỗi phiên và bị xóa.

## Thời gian chờ rảnh của ứng dụng so với load balancer nên thế nào?
- [x] Ứng dụng dài hơn load balancer
- [ ] Ứng dụng ngắn hơn load balancer
- [ ] Bằng nhau tuyệt đối
- [ ] Không liên quan
> Nếu ứng dụng đóng trước sẽ sinh 502 rải rác.

## 504 từ proxy nghĩa là gì?
- [x] Upstream không trả lời kịp thời gian
- [ ] Upstream trả lời sai định dạng
- [ ] Client gửi sai request
- [ ] Không tìm thấy trang
> Tìm chỗ chậm; 502 mới là cắt kết nối hoặc trả lời sai.

## gRPC qua load balancer L4 dễ gặp vấn đề gì?
- [x] Mọi request dồn vào một server vì dùng một kết nối dài
- [ ] Không mã hóa được
- [ ] Không gửi được số nguyên
- [ ] Bị giới hạn 6 kết nối
> Cần chia tải ở tầng 7 hoặc ở client.

## Đẩy tiến độ một chiều từ server cho trình duyệt, lựa chọn gọn nhất?
- [x] SSE
- [ ] WebSocket
- [ ] UDP
- [ ] FTP
> SSE là HTTP thường và tự nối lại.
