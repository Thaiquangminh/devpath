---
title: Test tuần 2: Mạng trên AWS
---

## Điều gì làm cho một subnet trở thành "public"?
- [x] Route table có route 0.0.0.0/0 trỏ tới Internet Gateway
- [ ] Tên subnet có chữ public
- [ ] Subnet nằm ở AZ đầu tiên
- [ ] Subnet có CIDR /24
> Public hay private do route table quyết định, không do tên.

## Một subnet nằm trong phạm vi nào?
- [x] Đúng một Availability Zone
- [ ] Nhiều Region
- [ ] Toàn bộ Region
- [ ] Nhiều tài khoản
> Subnet gắn với một AZ; muốn chịu lỗi cần subnet ở nhiều AZ.

## Security group khác NACL ở điểm nào?
- [x] Security group là stateful, NACL là stateless
- [ ] Security group có Deny, NACL không có
- [ ] NACL gắn vào instance, security group gắn vào subnet
- [ ] Cả hai đều stateless
> SG nhớ trạng thái kết nối nên phản hồi tự về; NACL phải mở cả hai chiều.

## Muốn máy ở subnet private tải gói từ Internet nhưng Internet không đi vào được, dùng gì?
- [x] NAT Gateway đặt ở subnet public
- [ ] Gắn Internet Gateway vào subnet private
- [ ] Mở cổng 22 trên security group
- [ ] Peering với default VPC
> NAT cho phép chiều ra từ private; không cho kết nối khởi tạo từ ngoài vào.

## Cách rẻ và riêng tư để máy private truy cập S3 là gì?
- [x] Gateway Endpoint cho S3
- [ ] Đặt EC2 vào subnet public
- [ ] NAT Gateway ở mọi AZ
- [ ] Direct Connect
> Gateway Endpoint miễn phí và giữ lưu lượng trong mạng AWS, giảm phí NAT.

## VPC Peering có tính chất nào sau đây?
- [x] Không bắc cầu: A-B và B-C không có nghĩa A tới được C
- [ ] Cho phép CIDR trùng nhau
- [ ] Tự động nối mọi VPC trong tài khoản
- [ ] Chỉ dùng trong cùng một AZ
> Peering là 1-1, không transitive, và CIDR hai VPC không được chồng lấn.

## Loại load balancer nào định tuyến theo đường dẫn URL?
- [x] Application Load Balancer
- [ ] Network Load Balancer
- [ ] Gateway Load Balancer
- [ ] Classic bắt buộc
> ALB làm việc ở tầng 7 nên định tuyến theo host, path, header.

## Khi trỏ tên miền gốc (ví dụ example.com) tới ALB trong Route 53, nên dùng bản ghi nào?
- [x] Alias
- [ ] CNAME
- [ ] MX
- [ ] TXT
> CNAME không được đặt ở gốc tên miền; Alias thì được và truy vấn miễn phí.
