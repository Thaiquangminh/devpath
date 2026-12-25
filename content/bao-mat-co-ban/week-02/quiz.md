---
title: Test tuần 2: Danh tính: đăng nhập và phiên
---

## Thuộc tính cookie nào ngăn JavaScript đọc mã phiên?
- [x] HttpOnly
- [ ] Secure
- [ ] SameSite
- [ ] Path
> Nó giảm thiệt hại khi trang bị XSS.

## Sinh mã phiên mới khi đăng nhập để chống gì?
- [x] Cố định phiên
- [ ] SQL injection
- [ ] Tấn công từ chối dịch vụ
- [ ] Lộ mật khẩu
> Mã kẻ xấu biết trước sẽ không còn dùng được.

## Phát biểu nào đúng về JWT thông thường?
- [x] Ai cũng đọc được nội dung, chữ ký chỉ chống sửa
- [ ] Nội dung được mã hóa
- [ ] Tự thu hồi khi đăng xuất
- [ ] Không cần kiểm tra aud
> Payload chỉ là Base64URL.

## Phòng lỗi alg none và nhầm thuật toán bằng cách nào?
- [x] Server cố định thuật toán và khóa, không tin header của token
- [ ] Dùng token dài hơn
- [ ] Đổi tên trường alg
- [ ] Lưu token trong localStorage
> Không để dữ liệu do bên ngoài gửi quyết định cách kiểm tra.

## Tham số state trong OAuth chống điều gì?
- [x] CSRF ở bước quay về
- [ ] Dò mật khẩu
- [ ] Hết hạn token
- [ ] Lộ khóa công khai
> Nó gắn phản hồi với đúng phiên đã bắt đầu.

## Token nào cho client biết người dùng là ai trong OIDC?
- [x] id_token
- [ ] access_token
- [ ] refresh_token
- [ ] authorization code
> access_token dành cho API.

## Yếu tố nào chống được lừa đảo?
- [x] Passkey
- [ ] SMS
- [ ] TOTP
- [ ] Câu hỏi bí mật
> Chữ ký gắn với tên miền thật nên trang giả không dùng được.

## Nhồi mật khẩu (credential stuffing) là gì?
- [x] Thử các cặp email và mật khẩu đã lộ từ nơi khác
- [ ] Thử mọi mật khẩu cho một tài khoản
- [ ] Gửi email giả mạo
- [ ] Chèn mã vào ô mật khẩu
> Khóa tài khoản sau vài lần sai không chặn được kiểu này.
