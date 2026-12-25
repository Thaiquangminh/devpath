---
title: Test tuần 1: Tư duy bảo mật và nền tảng mật mã
---

## Kẻ xấu đổi giá đơn hàng thành 1 đồng là vi phạm điều gì?
- [x] Toàn vẹn
- [ ] Bí mật
- [ ] Sẵn sàng
- [ ] Ẩn danh
> Dữ liệu bị sửa trái phép.

## Chữ E trong STRIDE là gì?
- [x] Leo thang quyền
- [ ] Mã hóa dữ liệu
- [ ] Lỗi hệ thống
- [ ] Xuất dữ liệu
> Người dùng thường làm được việc của quản trị viên.

## Xác minh webhook cần dùng gì?
- [x] HMAC trên thân gốc, so trong thời gian cố định và kiểm tra thời gian
- [ ] MD5 của thân request
- [ ] Kiểm tra địa chỉ IP là đủ
- [ ] Base64 của khóa bí mật
> Thiếu kiểm tra thời gian thì request cũ bị phát lại được.

## Vì sao hash số điện thoại không ẩn danh được?
- [x] Số khả năng ít nên dò hết rất nhanh
- [ ] SHA-256 đã bị phá
- [ ] Số điện thoại quá dài
- [ ] Hash có thể giải ngược bằng khóa công khai
> Đầu vào dễ đoán thì hash không giấu được gì.

## Dùng lại nonce với cùng khóa trong AES-GCM thì sao?
- [x] Lộ thông tin về bản rõ và có thể làm giả dữ liệu
- [ ] Chỉ chậm hơn
- [ ] Không ảnh hưởng gì
- [ ] Tự động đổi khóa
> Nonce phải là duy nhất với mỗi khóa.

## Mã hóa ổ đĩa của database chống được gì?
- [x] Mất ổ cứng hoặc lộ bản sao lưu
- [ ] SQL injection
- [ ] Ứng dụng bị chiếm
- [ ] Mật khẩu yếu
> Database tự giải mã cho mọi truy vấn hợp lệ.

## Lựa chọn nào phù hợp để lưu mật khẩu?
- [x] Argon2id với muối riêng cho mỗi người
- [ ] SHA-256 với muối chung
- [ ] AES-256 với khóa trong mã nguồn
- [ ] MD5 lặp hai lần
> Cần hàm cố ý chậm và tốn bộ nhớ.

## Muốn nâng số vòng băm cho người dùng cũ thì làm khi nào?
- [x] Khi họ đăng nhập thành công
- [ ] Chạy một script băm lại mọi mật khẩu gốc
- [ ] Bắt mọi người đổi mật khẩu ngay
- [ ] Không thể nâng cấp
> Đó là lúc hệ thống có mật khẩu gốc trong tay.
