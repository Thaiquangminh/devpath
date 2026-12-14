---
title: Test tuần 11: Security và bảo vệ API
---

## Authorization trả lời câu hỏi gì?
- [x] Bạn được làm gì
- [ ] Bạn là ai
- [ ] Mật khẩu có mạnh không
- [ ] Kết nối có mã hóa không
> Authentication xác định danh tính.

## Lỗi IDOR/BOLA là gì?
- [x] Đổi id trong URL đọc được dữ liệu người khác
- [ ] Sai CSS
- [ ] Hết RAM
- [ ] Lỗi index
> Phải kiểm tra quyền sở hữu ở server.

## Cách chống SQL injection đúng?
- [x] Câu lệnh tham số hóa
- [ ] Ghép chuỗi rồi lọc dấu nháy
- [ ] Ẩn lỗi
- [ ] Đổi tên bảng
> Tham số tách dữ liệu khỏi câu lệnh.

## Secret nên để ở đâu trên production?
- [x] Secret manager
- [ ] Trong git
- [ ] Trong image Docker
- [ ] Trong JavaScript frontend
> Có phân quyền và xoay vòng được.

## Mật khẩu nên lưu thế nào?
- [x] Hash chậm có salt (Argon2, bcrypt, PBKDF2)
- [ ] MD5
- [ ] Mã hóa hai chiều
- [ ] Dạng rõ
> Hash chậm làm dò mật khẩu tốn kém.

## CORS thực chất là gì?
- [x] Cơ chế để trình duyệt cho phép gọi khác origin
- [ ] Tường lửa cho mọi client
- [ ] Cách xác thực người dùng
- [ ] Chống SQL injection
> curl không bị CORS chặn.

## CSRF nguy hiểm khi nào?
- [x] Xác thực bằng cookie tự gửi kèm
- [ ] Dùng token trong header tự gắn
- [ ] API chỉ đọc file tĩnh
- [ ] Không có đăng nhập
> Chống bằng SameSite và anti-forgery token.

## Audit log nên ghi gì?
- [x] Ai làm gì, lúc nào, trên đối tượng nào
- [ ] Mật khẩu người dùng
- [ ] Toàn bộ số thẻ
- [ ] Chỉ lỗi biên dịch
> Không ghi dữ liệu nhạy cảm.
