---
title: Test tuần 2: TCP, UDP và lập trình socket
---

## Một kết nối TCP được nhận diện bằng gì?
- [x] IP nguồn, cổng nguồn, IP đích, cổng đích
- [ ] Chỉ cổng đích
- [ ] Địa chỉ MAC hai đầu
- [ ] Tên miền và URL
> Vì vậy một cổng 443 phục vụ được rất nhiều kết nối.

## CLOSE_WAIT tăng mãi trên server cho biết điều gì?
- [x] Ứng dụng quên đóng socket sau khi bên kia đã đóng
- [ ] Mạng bị mất gói
- [ ] Tham số kernel quá thấp
- [ ] Client chưa bắt tay xong
> Chỉ sửa được trong mã, ví dụ thêm using.

## Connection refused khác timed out ở điểm nào?
- [x] Refused có phản hồi từ máy đích, timed out thì không ai trả lời
- [ ] Refused do DNS sai
- [ ] Timed out nghĩa là ứng dụng từ chối
- [ ] Hai lỗi giống nhau
> Timeout thường do tường lửa vứt gói hoặc thiếu đường đi.

## Phản hồi nhỏ tới người dùng ở xa chậm chủ yếu do gì?
- [x] Số vòng đi về
- [ ] Băng thông của server
- [ ] Kích thước header IP
- [ ] Số cổng còn trống
> Bắt tay và slow start đều tính theo RTT.

## Cửa sổ 64 KB, RTT 100 ms thì thông lượng tối đa khoảng bao nhiêu?
- [x] 5 Mbps
- [ ] 64 Mbps
- [ ] 1 Gbps
- [ ] 500 Mbps
> 65.536 × 8 / 0,1 ≈ 5,2 triệu bit mỗi giây.

## QUIC khắc phục hạn chế nào của HTTP/2 trên TCP?
- [x] Mất một gói làm mọi luồng phải chờ
- [ ] Không nén được header
- [ ] Không mã hóa được
- [ ] Không gửi được ảnh
> Mỗi luồng QUIC có thứ tự riêng.

## stream.ReadAsync trả về 0 nghĩa là gì?
- [x] Bên kia đã đóng chiều gửi
- [ ] Chưa có dữ liệu, hãy thử lại
- [ ] Lỗi mã hóa
- [ ] Bộ đệm đầy
> Không kiểm tra sẽ tạo vòng lặp vô hạn.

## Vì sao phải giới hạn độ dài khung đọc từ mạng?
- [x] Để kẻ xấu không khiến server cấp phát bộ nhớ khổng lồ
- [ ] Để TCP gửi nhanh hơn
- [ ] Vì TCP chỉ gửi được 1 MB
- [ ] Để tránh TIME_WAIT
> Đừng bao giờ tin một con số do bên ngoài gửi tới.
