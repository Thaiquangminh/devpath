---
title: Test tuần 2: ASP.NET Core và EF Core
---

## Vì sao UseExceptionHandler đặt ở đầu pipeline?
- [x] Để bắt được lỗi của mọi middleware đứng sau
- [ ] Vì nó chạy nhanh nhất
- [ ] Vì nó cần kết quả của xác thực
- [ ] Vì trình biên dịch yêu cầu
> Middleware chỉ bao được những gì nằm sau nó trong chuỗi.

## Người dùng đã đăng nhập nhưng không đủ quyền thì trả mã nào?
- [x] 403
- [ ] 401
- [ ] 404
- [ ] 400
> 401 là chưa xác thực; 403 là đã biết ai nhưng không cho phép.

## DbContext thường đăng ký với vòng đời nào?
- [x] Scoped
- [ ] Singleton
- [ ] Transient cho mỗi truy vấn
- [ ] Static
> Mỗi request một context, vì nó không an toàn đa luồng.

## Singleton nhận một service scoped qua constructor gọi là lỗi gì?
- [x] Captive dependency
- [ ] Phụ thuộc vòng
- [ ] N+1
- [ ] Deadlock
> Service sống ngắn bị giữ suốt đời ứng dụng. Sửa bằng IServiceScopeFactory.

## Dấu hiệu rõ nhất của N+1 trong log SQL là gì?
- [x] Cùng một câu truy vấn lặp lại nhiều lần với tham số khác nhau
- [ ] Một truy vấn trả về nhiều cột
- [ ] Truy vấn có ORDER BY
- [ ] Có nhiều câu INSERT
> Một truy vấn lấy danh sách, sau đó mỗi dòng thêm một truy vấn.

## AsSplitQuery giải quyết vấn đề gì?
- [x] Tích Descartes khi Include nhiều danh sách
- [ ] Tranh chấp khi ghi
- [ ] SQL injection
- [ ] Thiếu index
> Nó tách thành nhiều truy vấn thay cho một JOIN lớn.

## Phát biểu nào đúng về payload của JWT đã ký?
- [x] Ai có token cũng đọc được, chỉ không sửa được
- [ ] Được mã hóa nên an toàn để chứa mật khẩu
- [ ] Chỉ server giải mã được
- [ ] Tự động bị thu hồi khi đăng xuất
> Phần payload chỉ là base64url; chữ ký chống sửa chứ không giấu nội dung.

## Cách chuẩn để chống thanh toán hai lần khi client gửi lại yêu cầu?
- [x] Idempotency key lưu với ràng buộc duy nhất
- [ ] Vô hiệu hóa nút bằng JavaScript là đủ
- [ ] Đổi POST thành GET
- [ ] Tăng thời gian chờ
> Mạng có thể tự gửi lại nên phải chặn ở server.
