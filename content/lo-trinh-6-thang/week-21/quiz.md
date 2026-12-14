---
title: Test tuần 21: Security, privacy và data lifecycle
---

## Phân loại dữ liệu để làm gì?
- [x] Áp mức bảo vệ phù hợp
- [ ] Tăng tốc index
- [ ] Đặt tên đẹp
- [ ] Giảm số API
> Dữ liệu cá nhân cần kiểm soát chặt hơn.

## Mã hóa in transit dùng gì?
- [x] TLS
- [ ] Base64
- [ ] MD5
- [ ] Gzip
> Base64 không phải mã hóa.

## Xoay vòng secret an toàn cần?
- [x] Cho phép cũ và mới cùng hiệu lực một lúc
- [ ] Đổi rồi tắt hệ thống
- [ ] Gửi qua chat
- [ ] Không bao giờ đổi
> Tránh gián đoạn.

## Data retention là?
- [x] Quy định giữ bao lâu và xóa thế nào
- [ ] Giữ mãi mọi thứ
- [ ] Chỉ là backup
- [ ] Nén log
> Giữ ít thì rủi ro ít.

## Thư viện có lỗ hổng phát hiện bằng?
- [x] Quét dependency (dotnet list package --vulnerable)
- [ ] Đoán
- [ ] Đọc tên package
- [ ] Chạy load test
> Đưa vào CI.

## Chống dò mật khẩu cần?
- [x] Rate limit và khóa tạm, có MFA
- [ ] Báo rõ email nào tồn tại
- [ ] Bỏ log
- [ ] Mật khẩu tối đa 6 ký tự
> Đừng tiết lộ tài khoản tồn tại.

## Log có được chứa token không?
- [x] Không, phải che hoặc bỏ
- [ ] Có để debug
- [ ] Chỉ ở production
- [ ] Chỉ token admin
> Log thường nhiều người đọc.

## Yêu cầu xóa dữ liệu người dùng cần tính cả?
- [x] Bản sao, cache, file và backup theo chính sách
- [ ] Chỉ bảng users
- [ ] Chỉ UI
- [ ] Không cần
> Dữ liệu thường nằm nhiều nơi.
