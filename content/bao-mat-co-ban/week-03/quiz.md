---
title: Test tuần 3: Lỗ hổng web
---

## Cách chữa gốc của SQL injection là gì?
- [x] Truy vấn có tham số
- [ ] Lọc dấu nháy đơn
- [ ] Ẩn thông báo lỗi
- [ ] Dùng WAF
> Tách lệnh khỏi dữ liệu; các cách khác chỉ là lớp phụ.

## Tên cột để sắp xếp do người dùng chọn thì xử lý thế nào?
- [x] Đối chiếu với danh sách cho phép
- [ ] Truyền làm tham số $1
- [ ] Ghép thẳng vào chuỗi
- [ ] Mã hóa Base64
> Tên cột không phải là giá trị nên không tham số hóa được.

## HttpOnly bảo vệ được gì khi trang bị XSS?
- [x] Script không lấy được cookie, nhưng vẫn gọi API thay người dùng được
- [ ] Chặn hoàn toàn XSS
- [ ] Chặn mọi request của script
- [ ] Mã hóa nội dung trang
> Trình duyệt tự gửi cookie kèm request của script.

## Nên bật CSP lần đầu theo cách nào?
- [x] Chế độ chỉ báo cáo, đọc báo cáo, sửa rồi mới bật thật
- [ ] Bật thật ngay với default-src none
- [ ] Dùng unsafe-inline cho an toàn
- [ ] Chỉ bật trên trang chủ
> Tránh làm vỡ trang của người dùng.

## Phát biểu nào đúng về CORS?
- [x] Nó cho phép nguồn khác đọc phản hồi, không phải cơ chế phân quyền
- [ ] Nó chống CSRF
- [ ] Nó chặn được curl
- [ ] Nó mã hóa dữ liệu
> Quyền vẫn phải do server kiểm tra.

## Vì sao GET không được có tác dụng phụ?
- [x] SameSite=Lax vẫn gửi cookie khi bấm link
- [ ] GET không gửi được cookie
- [ ] GET luôn bị cache vĩnh viễn
- [ ] Trình duyệt chặn GET khác nguồn
> Một đường link là đủ để thực hiện hành động thay người dùng.

## Đổi số trong /api/orders/1001 xem được đơn của người khác là lỗi gì?
- [x] Phân quyền sai ở mức đối tượng (IDOR)
- [ ] XSS lưu trữ
- [ ] SSRF
- [ ] Cố định phiên
> Đưa điều kiện sở hữu vào truy vấn.

## Vì sao phải kết nối tới đúng IP đã kiểm tra khi chống SSRF?
- [x] DNS có thể trả IP khác ở lần hỏi sau
- [ ] Để kết nối nhanh hơn
- [ ] Vì HTTPS yêu cầu
- [ ] Để tránh hết cổng
> Đó là tấn công DNS rebinding.
