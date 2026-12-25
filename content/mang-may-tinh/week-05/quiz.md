---
title: Test tuần 5: Chẩn đoán sự cố mạng
---

## nc tới cổng 443 thành công cho phép kết luận gì?
- [x] Đường đi và cổng ổn, tìm tiếp ở TLS và ứng dụng
- [ ] Chứng chỉ hợp lệ
- [ ] Ứng dụng không có lỗi
- [ ] DNS của mọi khách đều đúng
> Một lệnh loại bỏ nửa số khả năng.

## Vì sao dig đúng mà ứng dụng vẫn đi sai IP?
- [x] dig không đọc /etc/hosts và không dùng cache của ứng dụng
- [ ] dig chỉ dùng cho IPv6
- [ ] Ứng dụng không dùng IP
- [ ] dig luôn trả dữ liệu cũ
> Dùng getent hosts để thấy đúng thứ hệ thống thấy.

## Gói tin cho thấy GET được ACK ngay, 3 giây sau mới có dữ liệu. Kết luận?
- [x] Mạng ổn, ứng dụng ở server chậm
- [ ] Mất gói nặng
- [ ] Tường lửa chặn
- [ ] Client đọc chậm
> Hệ điều hành đã nhận và xác nhận, ứng dụng chưa trả lời.

## Thấy nhiều SYN lặp lại mà không có SYN-ACK nghĩa là gì?
- [x] Gói bị vứt ở đâu đó, ví dụ tường lửa hoặc định tuyến
- [ ] Cổng không ai nghe
- [ ] Chứng chỉ sai
- [ ] Server trả lỗi 500
> Cổng không ai nghe thì có RST trả về ngay.

## Lỗi đều đặn khoảng 25% số request, hệ thống 4 máy. Nghi gì?
- [x] Một máy trong cụm hỏng
- [ ] Chứng chỉ hết hạn
- [ ] DNS sập hoàn toàn
- [ ] Băng thông thiếu
> Gọi thẳng từng máy để xác nhận.

## Mọi client cùng hỏng đúng một thời điểm, không ai phát hành gì. Nghi gì trước?
- [x] Chứng chỉ hoặc tên miền hết hạn
- [ ] Mất gói ngẫu nhiên
- [ ] Một máy hỏng
- [ ] Người dùng nhập sai
> Đặt cảnh báo độc lập trước hạn 21 ngày.

## Quy tắc đặt timeout qua nhiều tầng?
- [x] Tầng ngoài dài hơn tầng trong
- [ ] Tầng trong dài hơn tầng ngoài
- [ ] Mọi tầng bằng nhau
- [ ] Càng dài càng tốt
> Tầng trong báo lỗi trước để tầng ngoài còn kịp xử lý.

## File pcap cần xử lý thế nào?
- [x] Như dữ liệu mật, xóa khi dùng xong
- [ ] Đăng lên kho mã công khai để tiện chia sẻ
- [ ] Gửi qua chat nhóm
- [ ] Giữ vĩnh viễn trên server
> Nó có thể chứa cookie, dữ liệu cá nhân và mật khẩu.
